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
dimensions and the total height. The default 220 mm relief is 4.4 mm
thick before the puzzle mounting allowance.

## Match the horizontal and vertical scales

Calculate the ideal layer count for a known canvas without generating terrain.

```sh
uv run --locked python -m spain.scale --size-mm 220 --layer-height-mm 0.2 --vertical-resolution-m 100
```

Equal Earth preserves area. The nominal scale uses the projected metres in
the layout, so the local distance scale can vary with direction and latitude.
For a frame with a scale of S mm per projected metre, a stratum of R metres
spans S × R mm. Divide by the layer height to obtain the ideal layer count.

At 220 mm, 100 m corresponds to 0.087772 layers throughout the map. The generator counts complete strata from
sea level, then rounds the accumulated height or depth to the nearest
whole layer. This keeps the rounding error within half a layer relative
to the completed strata. For example, 600 m first reaches one 0.2 mm
layer on the main map. Shallow terrain can print flat at this scale.

To solve for the canvas instead, supply a whole number of layers and use
`--size-mm auto` or `--canvas-mm auto`.

```sh
uv run --locked python -m spain.scale --size-mm auto --layer-height-mm 0.2 \
  --vertical-resolution-m 100 --layers-per-stratum 3
```

The required canvas is 7,519.474 mm square. Both frames share the same scale. The calculator reports the base tile
count and does not build a raster or print files.

Use the same arguments with `spain.generate` to generate the calculated
canvas. For example, one layer per 500 m gives a 501.298 mm square.

```sh
uv run --locked python -m spain.generate --size-mm auto --vertical-resolution-m 500 --layers-per-stratum 1
```

Automatic canvas mode uses up to roughly 2,200 cells per side by default.
Set `--pitch-mm` to override the spacing. The current generator accepts
up to 5,000 cells per side. For STL export each removable piece must fit
the bed individually, even when the base is tiled.

## Set print dimensions

```sh
uv run --locked python -m spain.generate --layer-height-mm 0.2 \
  --vertical-resolution-m 500 --layers-per-stratum 3 --base-mm 3.1
```

- `--layer-height-mm` sets the printer layer thickness. Default 0.2 mm.
- `--vertical-resolution-m` sets the metres per stratum. Default 100 m.
- `--layers-per-stratum` sets the number of layers per complete stratum.
  The default is `auto`, which uses proportional relief. With a fixed
  canvas, an explicit integer selects the original stepped mode. For
  example, three layers per 100 m produce 0.6 mm of relief per stratum.
- `--depth-resolution-m` and `--depth-layers-per-stratum` override the
  corresponding land settings for the seabed. Both inherit the land
  settings by default.
- `--base-mm` sets the minimum solid thickness below the deepest seabed.
  Default 3 mm. The generator rounds up to a whole layer. For example,
  3.1 mm becomes 3.2 mm with 0.2 mm layers.
- `--pitch-mm` sets horizontal sample spacing. Default 0.2 mm. The actual
  spacing may be slightly smaller to fit a whole number of cells.

The deepest point rests on the solid base. Sea level sits at the base thickness plus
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
geographic placement and the same horizontal and vertical scales as the rest of the map.

## Export the print set

Generate the map, relief and STL files together.

```sh
uv run --locked python -m spain.generate --stl
```

To reuse the current map and relief without downloading or sampling again,
run `uv run --locked python -m spain.print_parts`. Use the files listed in
`spain/output/assembly.json` for the current build. The manifest includes
the part names, dimensions, magnet and release locations, and the final
assembled height. Coordinates refer to the upper left viewed from the front.

- `stl/base.stl` contains the seabed and all neighboring land. The
  entire mainland seat is flat apart from the hardware. Detached fragments
  outside the printable outlines are omitted from the relief. The default
  map omits 75.16 mm² of these fragments.
- `stl/ES*.stl` contains 50 provincial pieces and the two city squares.
  The Canary and Balearic carriers include their surrounding water.
- `placement.svg` shows each magnet in red and each hollow guide in
  white. The [bill of materials](bom.md) lists the hardware.
- `stl/test-seat-ES630.stl` and `stl/test-seat-ES38.stl` are optional
  test blocks. They reproduce the mating surfaces of Ceuta and Santa Cruz
  de Tenerife with shorter walls.

The 220 mm footprint leaves 0.2 mm of clearance per side. The print generator
adds 3.8 mm of backing in proportional mode so that the deepest magnet
pocket retains the full 3 mm minimum base. This gives an assembled height
of 8.2 mm. For an exact 220 mm
bed, check the slicer's usable area and disable external brims on the base.
Use a smaller `--size-mm` if the printer reserves a border.

## Set the fit

Use the existing relief to adjust the seat depth and outer lip.

```sh
uv run --locked python -m spain.print_parts --seat-depth-mm 2.4 --rim-height-mm 1.2
```

Both options also work with `spain.generate --stl`. The seat depth is
measured below sea level for the mainland and below the lowest surface
of each island or city carrier. It sets the thickness of the matching
piece above its seat. The minimum is 2.4 mm to leave material above the
guide socket. Mainland provinces share one open plane with no dividing ribs.

The rim height sets the minimum rise above the seat at exposed coasts
and the outside edges of the carriers. Existing higher terrain remains
in place. Where the carrier meets the map edge, a 0.6 mm strip forms
the lip. Choose a value from zero to the seat depth. Zero disables the
added lip. Both heights round up to whole print layers.

## Test and assemble

1. Print the two test blocks and their matching pieces first. Use the supplied
   orientation, with the flat underside on the bed and the relief facing up.
   Start with a 0.4 mm nozzle, 0.2 mm layers, three walls, 1.2 mm top and
   bottom skins and 10–15% infill. Disable supports. The magnet recesses
   bridge about 3.4 mm at 0.2 mm grid spacing. The lettering is two layers deep.
2. Check the fit dry. Look for each name on the underside of the piece.
   The manifest identifies any labels moved to the back of the base for
   smaller maps. Check the lettering and remove any first-layer lip before gluing.
3. Glue one Ø3 × 2 mm magnet into each 1.6 mm deep recess in the base.
   Glue one Ø3 × 0.5 mm magnetic steel disc into the 1.2 mm deep recess
   under the matching piece. The steel can face either pole. Use a thin,
   even adhesive layer and let it cure. Keep the two contact faces clean.
4. The magnet projects about 0.4 mm before adhesive. The combined recess
   depth leaves 0.3 mm for adhesive and the working gap. The hollow guide
   projects 1.2 mm into its 1.4 mm socket. It locates the piece against
   rotation and carries sideways load. The guide is 2.4 mm across, or
   2 mm in Ceuta. The bore is 1.2 mm across.
5. Hold the samples vertically over a padded surface. Check that they remain
   seated and can be pushed out from behind using a rounded 0.8 mm pin
   through the guide. Verify the heaviest carrier before printing and
   mounting the full set. Keep the back accessible and secure loose
   magnets away from children.

## Four 175 mm plates

```sh
uv run --locked python -m spain.generate --preset four-175 --stl
```

The preset writes to `spain/output/four-175/`. The 350 × 350 mm map has
four 175 mm cores with 15 mm tabs and 0.4 mm joint clearance. The largest
plate spans 190 × 190 mm. For a different fit, reuse the relief with
`uv run --locked python -m spain.print_parts --preset four-175`.

The mainland and Canary inset share a nominal scale of 1:3,580,702.
The inset measures about 129.9 × 73.0 mm to preserve this scale. Each 100 m
of height or depth gives one 0.2 mm layer. The vertical exaggeration is
7.16× across both frames. The peak rises 7.2 mm and the deepest water
reaches 10 mm below sea level. The assembled height is 23 mm, including
the 3 mm base and 2.8 mm for the magnet recesses.

Turn the pieces over left to right with north at the top. All 52 names
are engraved on the pieces. Gipuzkoa runs at −15° and the other 51 names
are horizontal. The closest guide centre is 4.5 mm from an internal joint.

## Alternative 680 mm map

```sh
uv run --locked python -m spain.generate --preset four-350 --stl
```

The preset writes to `spain/output/four-350/`. To rebuild only the STL set,
use `uv run --locked python -m spain.print_parts --preset four-350`.

The map spans 680 × 680 mm. Each of the four square cores is 340 mm wide.
A 10 mm projection on each internal axis leaves the largest footprint
at 350 × 350 mm. The bed must accommodate that footprint without an
external brim. The four tiles have eight integral puzzle joints with
0.4 mm clearance. The nominal seam runs through the centre of the map.
The placement diagram shows its actual path around the tabs.

The preset uses 0.4 mm horizontal sampling and one 0.2 mm layer per 200 m.
This gives 1.84× vertical exaggeration across both frames. The highest point rises 3.6 mm above sea level and the
deepest ocean floor lies 5 mm below it. The entire assembly is 15 mm thick.
The 3 mm discs sit in recesses widened for the coarser grid.

Assemble the base flat with north up. The first number in each base filename
is the row, the second is the column. Lower the tiles vertically into place
so the round heads engage the sockets. For vertical display, support the
tiles together on a backing with rear access to the release holes. The
joints constrain movement in the plane of the map.

The label planner prefers horizontal
text, including two lines when needed. It tries diagonal lettering only when
the horizontal layout fails. The manifest records `label_angle_deg` and
the tile containing each guide.

For a 220 mm usable bed, four plates with 10 mm tabs allow a 420 mm map.

```sh
uv run --locked python -m spain.generate --size-mm 420 --bed-mm 220 --joint-mm 10 \
  --pitch-mm 0.4 --vertical-resolution-m 200 --layers-per-stratum 1 --stl
```

## Alternative rear keys

For a 440 mm square on a 220 mm bed, use
`uv run --locked python -m spain.generate --size-mm 440 --bed-mm 220 --pitch-mm 0.4 --stl`.
The four tiles are numbered from the upper left by row and column. Print
one copy of `key.stl` for each entry in `joints` in the manifest. The 2 × 2
layout uses eight keys. Fit them into the matching recesses on the back
while the tiles lie flat, then bond them in place. Check the magnet count
for the new size before ordering hardware.
