# Earth Puzzles

Earth Puzzles turns geographic boundaries into a relief puzzle for 3D printing.
The first map covers Spain in Equal Earth projection. Each mainland province
has its own outline. The Balearic Islands share one blue carrier. The Canary
Islands form two provincial pieces in a 16:9 inset at the lower right.
Ceuta and Melilla have square carriers with their borders marked. Five
surrounding pieces cover mainland Portugal, southern France, Andorra,
Gibraltar and the visible part of North Africa.

**Phase 1 is complete.** The tool produces a full-size SVG proof and coordinates
in millimetres. Terrain, seabed relief, retention and printable meshes are
planned in the [Spain roadmap](spain/docs/plan.md).

## Quick start

From this directory, with Python 3.11 or newer and uv installed, run

```sh
uv run --locked python -m spain.map
```

Open [the map](spain/output/map.svg) after generation. The default is a
220 × 220 mm square. The [short guide](spain/docs/guide.md) covers scaling,
downloads and the output files.

## Project layout

- `earth_puzzles/` contains the shared Equal Earth projection, layout math
  and GISCO reader.
- `spain/` defines the pieces, island placement and map preview.
- `pyproject.toml` and `uv.lock` manage the common Python environment.
  Shapely clips neighboring land to the map and the carrier edges.

## Boundary data

Source: Eurostat/GISCO, NUTS and country boundaries, 2024, 1:1,000,000. © EuroGeographics for the
administrative boundaries. Check the [GISCO terms of use](https://ec.europa.eu/eurostat/web/gisco/geodata/administrative-units/statistical-units)
before distributing a map. The generalized outlines are appropriate for a
small-scale proof. They can omit or simplify fine coastal details.
