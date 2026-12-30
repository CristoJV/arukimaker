# Earth Puzzles

Earth Puzzles turns geographic boundaries into a relief puzzle for 3D printing.
The first map covers Spain in Equal Earth projection. Each mainland province
has its own outline. The Balearic Islands share one blue carrier. The Canary
Islands form two provincial pieces in a 16:9 inset at the lower right.
Ceuta and Melilla have square carriers with their borders marked. Five
surrounding pieces cover mainland Portugal, southern France, Andorra,
Gibraltar and the visible part of North Africa.

**Phase 2 is complete.** The generator produces a full-size SVG, a shaded
relief preview and a print-layer grid covering the land and seabed. The
[Spain roadmap](spain/docs/plan.md) covers retention and printable meshes
in phase 3.

## Quick start

From this directory, with Python 3.11 or newer and uv installed, run

```sh
uv run --locked python -m spain.generate
```

Open [the relief preview](spain/output/relief.png) and
[the boundary map](spain/output/map.svg) after generation. The default
220 × 220 mm map uses 0.2 mm layers, three layers per 100 m of elevation
or depth, and a 3 mm minimum solid base. The [short guide](spain/docs/guide.md)
covers the controls, downloads and output files.

## Project layout

- `earth_puzzles/` contains the shared Equal Earth projection, layout math
  GISCO reader, terrain downloads and print-layer conversion.
- `spain/` defines the pieces, island placement and map preview.
- `pyproject.toml` and `uv.lock` manage the common Python environment.
  Shapely handles boundaries, Rasterio reads Copernicus tiles and NumPy
  processes the terrain grids.

## Boundary data

Source: Eurostat/GISCO, NUTS and country boundaries, 2024, 1:1,000,000. © EuroGeographics for the
administrative boundaries. Check the [GISCO terms of use](https://ec.europa.eu/eurostat/web/gisco/geodata/administrative-units/statistical-units)
before distributing a map. The generalized outlines are appropriate for a
small-scale proof. They can omit or simplify fine coastal details.
