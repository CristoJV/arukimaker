# Spain map guide

Run the commands from `projects/earth-puzzles` with uv and Python 3.11 or
newer installed. The first run downloads three public GeoJSON files from
[Eurostat GISCO](https://gisco-services.ec.europa.eu/distribution/v2/nuts/geojson/)
and caches them in `.cache/gisco/`. Later runs reuse the same 2024 release.

## Generate the relief

```sh
uv run --locked python -m spain.generate
```

The first run also downloads Copernicus land tiles and GEBCO seabed data.
The default map uses about 155 land tiles and 16 latitude bands. GEBCO
serves complete rows, so each band transfers about 41 MB. The generator
keeps only the longitude ranges needed for the map in `.cache/terrain/`.
Subsequent runs reuse these data. To fetch newer Copernicus tiles, move
the `.cache/terrain/glo-30/` directory aside before running again.

Open `spain/output/relief.png` for a shaded preview. The terminal and
`relief.json` report the sampled maximum elevation and depth, the printed
dimensions and the total height. The default 220 mm map gives 54.6 mm
overall with the checked data.

## Set print dimensions

```sh
uv run --locked python -m spain.generate --layer-height-mm 0.2 \
  --vertical-resolution-m 500 --layers-per-stratum 3 --base-mm 3.1
```

- `--layer-height-mm` sets the printer layer thickness. Default 0.2 mm.
- `--vertical-resolution-m` sets the metres per stratum. Default 100 m.
- `--layers-per-stratum` sets the number of layers per complete stratum.
  Default 3. With the default settings, 100 m produces 0.6 mm of relief.
- `--depth-resolution-m` and `--depth-layers-per-stratum` override the
  corresponding land settings for the seabed. Both inherit the land
  settings by default.
- `--base-mm` sets the minimum solid thickness below the deepest seabed.
  Default 3 mm. The generator rounds up to a whole layer. For example,
  3.1 mm becomes 3.2 mm with 0.2 mm layers.
- `--pitch-mm` sets horizontal sample spacing. Default 0.2 mm. The actual
  spacing may be slightly smaller to fit a whole number of cells.

The generator counts complete strata from sea level. At the default scale,
99 m gives zero layers, 100 m gives three and 200 m gives six. The deepest
point rests on the solid base. Sea level sits at the base thickness plus
the printed depth. The total is sea level plus the highest printed peak.

## Generate the boundary map alone

```sh
uv run --locked python -m spain.map
```

Open `spain/output/map.svg` in a browser. To check the physical size on paper,
print at 100% on a sheet large enough for the square. The lighter blue
rectangles mark the island carriers. The 16:9 Canary inset uses its own scale
and occupies the lower right corner over North Africa. Its seam runs through
the sea between Tenerife and Gran Canaria. The squares around Ceuta and
Melilla include nearby coast, with a dark line around each city.

## Change the size

```sh
uv run --locked python -m spain.generate --size-mm 440 --bed-mm 220
```

Both arguments are square side lengths in millimetres and default to 220.
The example gives four 220 mm base tiles. A 300 mm map on the same bed
gives four 150 mm tiles. Dashed lines show planned seams. Use the actual
usable bed width if the printer needs extra room around the edges.

## Inspect the geometry

Both commands replace `map.svg` and `map.json` in `spain/output/`. The JSON uses
millimetres from the upper left, with x increasing rightward and y downward.
Each piece has a code, name and a list of land polygons. The two Canary
province codes (ES38 and ES35) group the GISCO island regions. AF combines
the visible parts of Morocco and Algeria. The first ring of each polygon
is its exterior and subsequent rings are holes.

For island and city pieces, `carrier` gives the blue rectangle in the same
coordinates. The city entries include neighboring land in `context` so the
coast can continue across the square edge. The 57 entries cover 50 Spanish
provinces, two autonomous cities and five surrounding pieces. Some territories
have detached fragments that will need a physical fit check before printing.

## Relief data

`relief.npz` contains arrays indexed by row and column, starting at the
upper left. Use `numpy.load("spain/output/relief.npz")` to read them.

- `metres` gives signed elevations relative to sea level.
- `land` identifies land cells using the political outlines and coast.
- `piece_ids` uses one-based indices into the `pieces` list in `map.json`.
  Zero means water outside a carrier.
- `layers` gives the signed layer count relative to sea level.
- `height_layers` gives the layer count from the underside of the base.
  Multiply it by the layer height to obtain the surface in millimetres.

The cell centre determines the coast and piece. Nine samples per cell
retain the highest land value or deepest seabed value. The resulting extrema
depend on the grid and the source resolution. The Canary inset uses its own
geographic placement and the same vertical scale as the rest of the map.
