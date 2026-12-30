# Spain map guide

Run the commands from `projects/earth-puzzles` with uv and Python 3.11 or
newer installed. The first run downloads three public GeoJSON files from
[Eurostat GISCO](https://gisco-services.ec.europa.eu/distribution/v2/nuts/geojson/)
and caches them in `.cache/gisco/`. Later runs reuse the same 2024 release.

## Generate a map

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
uv run --locked python -m spain.map --size-mm 440 --bed-mm 220
```

Both arguments are square side lengths in millimetres and default to 220.
The example gives four 220 mm base tiles. A 300 mm map on the same bed
gives four 150 mm tiles. Dashed lines show planned seams. Use the actual
usable bed width if the printer needs extra room around the edges.

## Inspect the geometry

Each run replaces `map.svg` and `map.json` in `spain/output/`. The JSON uses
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
