# Earth Puzzles

Earth Puzzles turns geographic boundaries into a relief puzzle for 3D printing.
The first map covers Spain in Equal Earth projection. Each mainland province
has its own outline. The Balearic Islands share one blue carrier. The Canary
Islands form two provincial pieces in a 16:9 inset at the lower right.
The inset uses the same projected scale as mainland Spain.
Ceuta and Melilla have square carriers with their borders marked. Five
surrounding pieces cover mainland Portugal, southern France, Andorra,
Gibraltar and the visible part of North Africa.

**Phase 3 produces the printable set.** The base carries the seabed and
neighboring land. Spain has 52 removable pieces with two magnets or one
printed pin per piece, engraved names and hollow release guides. See the [print guide](spain/docs/guide.md),
[materials list](spain/docs/bom.md) and [validation results](spain/docs/plan.md).

## Four interlocking plates

From this directory, with Python 3.11 or newer and uv installed, run

```sh
uv run --locked python -m spain.generate --preset four-175 --stl
```

The 350 mm map has four 175 mm cores and 15 mm lateral tabs. The widest
print spans 190 mm. Each 100 m of terrain corresponds to one 0.2 mm layer.
The coastline follows the land mask. Shallow water sits one layer below sea level. The [test set](spain/output/four-175/tests-350mm.zip)
contains Las Palmas, a narrow mounting strip, a press-fit pin and two joint samples.
See the [placement diagram](spain/output/four-175/placement.svg) and
[assembly manifest](spain/output/four-175/assembly.json). The [print guide](spain/docs/guide.md)
covers the alternative 680 mm format and the assembly order.

## Quick start

From this directory, with Python 3.11 or newer and uv installed, run

```sh
uv run --locked python -m spain.generate --stl
```

The generator exports the [STLs](spain/output/stl/), [placement chart](spain/output/placement.svg)
and [assembly manifest](spain/output/assembly.json). Use the Las Palmas mounting strip to check fit before printing the full base.

Open [the relief preview](spain/output/relief.png) and
[the boundary map](spain/output/map.svg) after generation. The default
220 × 220 mm map uses 0.2 mm layers, 100 m strata, proportional elevation
and depth, and a 3 mm minimum solid base. Use `python -m spain.scale` to
calculate the ideal layer count or solve for a canvas size. The [short guide](spain/docs/guide.md)
covers the controls, downloads and output files.

## Project layout

- `earth_puzzles/` contains the shared Equal Earth projection, layout math,
  GISCO reader, terrain downloads, print-layer conversion, engraving,
  magnet placement, tile joints and mesh generation.
- `spain/` defines the pieces, island placement and map preview.
- `pyproject.toml` and `uv.lock` manage the common Python environment.
  Shapely handles boundaries, Rasterio reads Copernicus tiles and NumPy
  processes the terrain grids. SciPy finds printable footprints and
  Manifold3D checks and simplifies the meshes.

## Boundary data

Source: Eurostat/GISCO, NUTS and country boundaries, 2024, 1:1,000,000. © EuroGeographics for the
administrative boundaries. Check the [GISCO terms of use](https://ec.europa.eu/eurostat/web/gisco/geodata/administrative-units/statistical-units)
before distributing a map. The generalized outlines are appropriate for a
small-scale proof. They can omit or simplify fine coastal details.
