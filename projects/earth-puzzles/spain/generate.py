"""Generate the Spain map and its layered land and sea relief."""

import argparse
import json
from dataclasses import asdict
from math import ceil, isfinite

import numpy as np

from earth_puzzles.relief import Scale, grid, preview, sample
from spain.print_parts import add_fit_options, export_parts
from spain.map import CANARIES, MERIDIAN, OUTPUT, add_map_options, generate_map


def build(size, bed, pitch):
    pieces, main, inset = generate_map(size, bed)
    if not isfinite(pitch) or pitch <= 0:
        raise ValueError("Grid pitch must be finite and positive")
    tiles = ceil(size / bed)
    cells = tiles * ceil(size / (tiles * pitch))
    axis, ids, land = grid(size, size / cells, pieces)
    island_ids = [i for i, p in enumerate(pieces, 1) if p.code in CANARIES]
    islands = np.isin(ids, island_ids)
    values = np.empty(land.shape, dtype=np.float32)
    print("Sampling mainland and surrounding waters...", flush=True)
    main_factor = sample(axis, land, main, MERIDIAN, ~islands, values)
    print("Sampling Canary Islands and surrounding waters...", flush=True)
    inset_factor = sample(axis, land, inset, MERIDIAN, islands, values)
    return values, ids, land, [main_factor, inset_factor]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.ArgumentDefaultsHelpFormatter)
    add_map_options(parser)
    parser.add_argument("--pitch-mm", type=float, default=0.2, help="Horizontal grid spacing")
    parser.add_argument("--layer-height-mm", type=float, default=0.2, help="Layer thickness in mm")
    parser.add_argument("--vertical-resolution-m", type=float, default=100, help="Metres per stratum")
    parser.add_argument("--layers-per-stratum", type=int, default=3, help="Layers per complete stratum")
    parser.add_argument("--base-mm", type=float, default=3, help="Minimum solid base thickness")
    parser.add_argument("--depth-resolution-m", type=float, help="Defaults to the land resolution")
    parser.add_argument("--depth-layers-per-stratum", type=int, help="Defaults to the land layer count")
    parser.add_argument("--stl", action="store_true", help="Export printable parts and base")
    add_fit_options(parser)
    args = parser.parse_args()
    try:
        scale = Scale(args.layer_height_mm, args.vertical_resolution_m,
                      args.layers_per_stratum, args.base_mm,
                      args.depth_resolution_m, args.depth_layers_per_stratum)
        values, ids, land, factors = build(args.size_mm, args.bed_mm, args.pitch_mm)
        layers = scale.layers(values)
    except (ValueError, OSError) as error:
        parser.error(str(error))

    sea_level = scale.base_layers - int(layers.min())
    height = layers + sea_level
    summary = {
        "sources": {
            "land": "Copernicus DEM GLO-30, EGM2008",
            "sea": "GEBCO_2026 Grid, mean sea level, doi:10.5285/4f68d5c7-45eb-f999-e063-7086abc036fa",
        },
        "settings": asdict(scale),
        "pitch_mm": args.size_mm / values.shape[0],
        "copernicus_overview_factors": factors,
        "max_elevation_m": round(float(values.max()), 2),
        "max_depth_m": float(-values.min()),
        "base_mm": scale.mm(scale.base_layers),
        "elevation_mm": scale.mm(layers.max()),
        "depth_mm": scale.mm(-layers.min()),
        "sea_level_mm": scale.mm(sea_level),
        "total_height_mm": scale.mm(height.max()),
    }
    np.savez_compressed(OUTPUT / "relief.npz", metres=values, land=land, piece_ids=ids,
                        layers=layers, height_layers=height)
    (OUTPUT / "relief.json").write_text(json.dumps(summary, indent=2) + "\n")
    preview(OUTPUT / "relief.png", values, land, ids, layers)
    print(f"Maximum elevation {values.max():.1f} m ({summary['elevation_mm']:g} mm)")
    print(f"Maximum depth {-values.min():.1f} m ({summary['depth_mm']:g} mm)")
    print(f"Solid base {summary['base_mm']:g} mm")
    print(f"Sea level {summary['sea_level_mm']:g} mm above the bottom")
    print(f"Total relief height {summary['total_height_mm']:g} mm")
    if args.stl:
        export_parts(parser, args)


if __name__ == "__main__":
    main()
