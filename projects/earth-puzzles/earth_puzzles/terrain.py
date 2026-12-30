"""Remote elevation sources and local caches for geographic sample points."""

from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from pathlib import Path
from tempfile import NamedTemporaryFile
from time import sleep
from urllib.request import Request, urlopen

import numpy as np
from rasterio.errors import RasterioIOError
from rasterio.io import MemoryFile

CACHE = Path(".cache/terrain")
COPERNICUS = "https://copernicus-dem-30m.s3.amazonaws.com"
GEBCO = ("https://dap.ceda.ac.uk/bodc/gebco/global/gebco_2026/"
         "ice_surface_elevation/netcdf/GEBCO_2026.nc")
# The 2026 NetCDF stores a contiguous, little-endian int16 elevation array,
# ordered south to north. Check the header before using these byte offsets.
GEBCO_HEADER = "153b0d1b940fdbdb7c6118f20c3987f5ef2e15ac7ab5fc9906057497a0e9eb5a"
GEBCO_OFFSET = 1058396
CELLS_PER_DEGREE = 240
ROW_BYTES = 86400 * 2


def download(url, start=None, length=None):
    headers = {}
    if start is not None:
        headers["Range"] = f"bytes={start}-{start + length - 1}"
    for attempt in range(3):
        try:
            with urlopen(Request(url, headers=headers), timeout=45) as response:
                if start is None:
                    return response.read()
                expected = f"bytes {start}-{start + length - 1}/"
                content_range = response.headers.get("Content-Range", "")
                if response.status != 206 or not content_range.startswith(expected):
                    raise ValueError(f"Unexpected byte range from {url}")
                data = response.read()
                if len(data) != length:
                    raise OSError(f"Incomplete download from {url}")
                return data
        except OSError:
            if attempt == 2:
                raise
            sleep(1 + attempt)


def save_array(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(dir=path.parent, delete=False) as output:
        np.save(output, data)
    Path(output.name).replace(path)


def cached_band(latitude, west, east):
    directory = CACHE / "gebco-2026"
    for path in directory.glob(f"{latitude}_*.npy"):
        _, left, right = map(int, path.stem.split("_"))
        if left <= west and east <= right:
            return path, left
    return None, west


def gebco_band(latitude, west, east):
    """Keep only the requested longitudes from one degree of global rows."""
    path, left = cached_band(latitude, west, east)
    if path is None:
        path = CACHE / "gebco-2026" / f"{latitude}_{west}_{east}.npy"
        start = GEBCO_OFFSET + (latitude + 90) * CELLS_PER_DEGREE * ROW_BYTES
        raw = download(GEBCO, start, CELLS_PER_DEGREE * ROW_BYTES)
        rows = np.frombuffer(raw, dtype="<i2").reshape(CELLS_PER_DEGREE, -1)
        start_col = (west + 180) * CELLS_PER_DEGREE
        end_col = (east + 180) * CELLS_PER_DEGREE
        save_array(path, rows[:, start_col:end_col])
    start_col = (west - left) * CELLS_PER_DEGREE
    end_col = start_col + (east - west) * CELLS_PER_DEGREE
    return np.load(path, mmap_mode="r")[:, start_col:end_col]


def seabed(longitude, latitude):
    """Sample the GEBCO pixel containing each point, in metres above sea level."""
    result = np.empty(longitude.shape, dtype=np.float32)
    bands = np.floor(latitude).astype(int)
    windows = {}
    for band in np.unique(bands):
        indices = np.flatnonzero(bands == band)
        west = int(np.floor(longitude[indices].min()))
        east = int(np.floor(longitude[indices].max())) + 1
        windows[band] = (indices, west, east)

    if any(cached_band(band, west, east)[0] is None
           for band, (_, west, east) in windows.items()):
        if sha256(download(GEBCO, 0, 4096)).hexdigest() != GEBCO_HEADER:
            raise ValueError("Unexpected GEBCO 2026 NetCDF layout")

    def sample(band):
        indices, west, east = windows[band]
        data = gebco_band(band, west, east)
        rows = ((latitude[indices] - band) * CELLS_PER_DEGREE).astype(int)
        cols = ((longitude[indices] - west) * CELLS_PER_DEGREE).astype(int)
        result[indices] = data[rows, cols]

    with ThreadPoolExecutor(max_workers=3) as pool:
        list(pool.map(sample, windows))
    return result


def tile_name(lat, lon):
    north = "N" if lat >= 0 else "S"
    east = "E" if lon >= 0 else "W"
    return f"Copernicus_DSM_COG_10_{north}{abs(lat):02}_00_{east}{abs(lon):03}_00_DEM"


def land_tile(name, factor):
    """Read a COG overview from its leading bytes, extending the range if needed."""
    path = CACHE / "glo-30" / f"{name}_{factor}.npy"
    if not path.exists():
        url = f"{COPERNICUS}/{name}/{name}.tif"
        length = {8: 524288, 4: 2097152, 2: 8388608, 1: None}[factor]
        while True:
            try:
                raw = download(url, 0 if length else None, length)
                with MemoryFile(raw) as memory, memory.open() as dataset:
                    shape = (dataset.height // factor, dataset.width // factor)
                    data = dataset.read(1, out_shape=shape)
                break
            except (RasterioIOError, ValueError):
                if length is None:
                    raise
                length = length * 2 if length < 8388608 else None
        save_array(path, data)
    return np.load(path, mmap_mode="r")


def terrain(longitude, latitude, factor):
    """Sample Copernicus GLO-30, using its one-degree tiles and overviews."""
    result = np.empty(longitude.shape, dtype=np.float32)
    lat = np.floor(latitude).astype(int)
    lon = np.floor(longitude).astype(int)
    tile_ids = (lat + 90) * 360 + lon + 180
    order = np.argsort(tile_ids)
    groups = np.split(order, np.flatnonzero(np.diff(tile_ids[order])) + 1)

    def sample(indices):
        y, x = lat[indices[0]], lon[indices[0]]
        tile = land_tile(tile_name(y, x), factor)
        rows = ((1 - (latitude[indices] - y)) * tile.shape[0]).astype(int)
        cols = ((longitude[indices] - x) * tile.shape[1]).astype(int)
        result[indices] = tile[np.minimum(rows, tile.shape[0] - 1), cols]

    with ThreadPoolExecutor(max_workers=6) as pool:
        list(pool.map(sample, groups))
    return result
