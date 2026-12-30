"""Sample a shared print grid and convert signed elevations to whole layers."""

from dataclasses import dataclass
from decimal import Decimal
from math import ceil, isfinite

import numpy as np
from shapely import Polygon, box, contains_xy, union_all

from .geometry import geographic
from .terrain import seabed, terrain


@dataclass(frozen=True)
class Scale:
    layer_height_mm: float = 0.2
    vertical_resolution_m: float = 100
    layers_per_stratum: int | None = 3
    base_mm: float = 3
    depth_resolution_m: float | None = None
    depth_layers_per_stratum: int | None = None

    def __post_init__(self):
        for value in vars(self).values():
            if value is not None and (not isfinite(value) or value <= 0):
                raise ValueError("All relief parameters must be finite and positive")

    def layers(self, metres, mm_per_metre=None, *, land=None):
        if not np.isfinite(metres).all():
            raise ValueError("Non-finite terrain data")
        depth_step = self.depth_resolution_m or self.vertical_resolution_m
        depth_layers = self.depth_layers_per_stratum or self.layers_per_stratum
        above = np.floor(np.maximum(metres, 0) / self.vertical_resolution_m)
        below = np.floor(np.maximum(-metres, 0) / depth_step)
        if self.layers_per_stratum is None:
            if mm_per_metre is None:
                raise ValueError("Proportional relief requires the projected map scale")
            # Quantize the cumulative height, never the individual increment.
            above = np.floor(above * self.vertical_resolution_m * mm_per_metre
                             / self.layer_height_mm + 0.5)
            if depth_layers is None:
                below = np.floor(below * depth_step * mm_per_metre / self.layer_height_mm + 0.5)
        else:
            above = above * self.layers_per_stratum
        if depth_layers is not None:
            below = below * depth_layers
        signed = above - below
        if land is not None:
            # The geographic coast decides which side owns level zero.
            # Shallow water must remain below it even when the seabed
            # sample rounds to zero or falls on a mixed coastal pixel.
            if land.shape != metres.shape:
                raise ValueError("The land mask must match the terrain grid")
            signed = np.where(land, np.maximum(signed, 0), np.minimum(signed, -1))
        if signed.max() - signed.min() + self.base_layers > np.iinfo(np.int32).max:
            raise ValueError("Too many layers for the relief grid")
        return signed.astype(np.int32)

    @property
    def base_layers(self):
        return ceil(Decimal(str(self.base_mm)) / Decimal(str(self.layer_height_mm)))

    def mm(self, layers):
        return float(Decimal(int(layers)) * Decimal(str(self.layer_height_mm)))


def grid(size, pitch, pieces):
    """Use one grid for all pieces. Zero is the sea outside any carrier."""
    if not isfinite(pitch) or pitch <= 0:
        raise ValueError("Grid pitch must be finite and positive")
    count = max(2, ceil(size / pitch - 1e-9))
    axis = (np.arange(count) + 0.5) * size / count
    ids = np.zeros((count, count), dtype=np.uint16)
    land = np.zeros_like(ids, dtype=bool)
    for index, piece in enumerate(pieces, start=1):
        polygons = [Polygon(part[0], part[1:]) for part in piece.land + piece.context]
        shape = union_all(polygons)
        footprint = shape
        if piece.carrier:
            b = piece.carrier
            footprint = box(b.left, b.top, b.right, b.bottom)
        left, top, right, bottom = footprint.bounds
        cols = slice(*axis.searchsorted([left, right]))
        rows = slice(*axis.searchsorted([top, bottom]))
        x, y = axis[cols], axis[rows, None]
        land_mask = contains_xy(shape, x, y)
        land[rows, cols] |= land_mask
        mask = contains_xy(footprint, x, y) if piece.carrier else land_mask
        ids[rows, cols][mask] = index
    return axis, ids, land


def sample(axis, land, placement, meridian, selection, values):
    """Fill the selected frame using its own geographic transform."""
    spacing = axis[1] - axis[0]
    pitch_m = spacing / placement.scale
    factor = next((f for f in (8, 4, 2) if 30 * f <= pitch_m / 2), 1)
    # The cell centre assigns the coastline. Keep the highest land or deepest
    # seabed sample inside that footprint to retain narrow peaks and trenches.
    offsets = np.array([-1, 0, 1]) * spacing / 3
    dx, dy = np.meshgrid(offsets, offsets)
    for is_land in (True, False):
        rows, cols = np.nonzero(selection & (land == is_land))
        # Bound the temporary coordinate arrays on large maps.
        for start in range(0, len(rows), 250_000):
            batch = slice(start, start + 250_000)
            x = axis[cols[batch], None] + dx.ravel()
            y = axis[rows[batch], None] + dy.ravel()
            lon, lat = geographic(placement, x.ravel(), y.ravel(), meridian)
            if is_land:
                samples = np.maximum(terrain(lon, lat, factor), 0)
                extrema = samples.reshape(-1, 9).max(axis=1)
            else:
                samples = np.minimum(seabed(lon, lat), 0)
                extrema = samples.reshape(-1, 9).min(axis=1)
            values[rows[batch], cols[batch]] = extrema
    return factor


def preview(path, metres, land, ids, layers):
    """Render a shaded proof of the stepped surface with visible piece borders."""
    from rasterio.io import MemoryFile
    from rasterio.transform import from_origin

    colors = np.array([
        [12, 42, 87], [22, 105, 154], [88, 174, 193],
        [115, 156, 100], [192, 183, 115], [163, 119, 87], [244, 241, 231],
    ])
    levels = [-6000, -1800, 0, 0, 700, 1600, 3400]
    rgb = np.empty((*metres.shape, 3), dtype=np.float32)
    for channel, palette in enumerate(colors.T):
        rgb[:, :, channel] = np.interp(metres, levels, palette)
    rgb[land & (metres == 0)] = colors[3]
    rgb[~land & (metres == 0)] = colors[2]
    dy, dx = np.gradient(layers.astype(np.float32))
    light = (1 + 0.3 * (dx + dy)) / np.sqrt(1 + 0.18 * (dx**2 + dy**2))
    rgb *= np.clip(0.65 + 0.35 * light, 0.48, 1.15)[..., None]
    edges = np.zeros_like(land)
    edges[1:, :] |= ids[1:, :] != ids[:-1, :]
    edges[:, 1:] |= ids[:, 1:] != ids[:, :-1]
    rgb[edges] *= 0.65
    pixels = np.clip(rgb, 0, 255).astype(np.uint8)
    with MemoryFile() as memory:
        with memory.open(driver="PNG", width=ids.shape[1], height=ids.shape[0],
                         transform=from_origin(0, ids.shape[0], 1, 1),
                         count=3, dtype="uint8") as image:
            image.write(pixels.transpose(2, 0, 1))
        path.write_bytes(memory.read())
