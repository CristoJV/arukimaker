"""Generate the Spain map and its layered land and sea relief."""

import argparse
import json
from dataclasses import asdict
from math import ceil, isfinite

import numpy as np

from earth_puzzles.scaling import PrintScale
from earth_puzzles.relief import Scale, grid, preview, sample
from spain.print_parts import add_fit_options, export_parts
from spain.map import CANARIES, MERIDIAN, OUTPUT, generate_map
from spain.scale import add_scale_options, canvas_size


def build(size, bed, pitch, printing):
    pieces, main, inset = generate_map(size, bed)
    if printing:
        for piece in pieces:
            if piece.carrier and max(piece.carrier.width, piece.carrier.height) > bed:
                raise ValueError(f"Canvas {size:.3f} mm: {piece.name} exceeds the bed. "
                                 "Use spain.scale to plan the size or select a larger bed.")
    tiles = ceil(size / bed)
    cells = tiles * ceil(size / (tiles * pitch) - 1e-9)
    axis, ids, land = grid(size, size / cells, pieces)
    island_ids = [i for i, p in enumerate(pieces, 1) if p.code in CANARIES]
    islands = np.isin(ids, island_ids)
    values = np.empty(land.shape, dtype=np.float32)
    print("Sampling mainland and surrounding waters...", flush=True)
    main_factor = sample(axis, land, main, MERIDIAN, ~islands, values)
    print("Sampling Canary Islands and surrounding waters...", flush=True)
    inset_factor = sample(axis, land, inset, MERIDIAN, islands, values)
    return values, ids, land, [main_factor, inset_factor], main, inset, islands


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.ArgumentDefaultsHelpFormatter)
    add_scale_options(parser)
    parser.add_argument("--bed-mm", type=float, default=220, help="Usable square bed side in mm")
    parser.add_argument("--pitch-mm", type=float, help="Horizontal spacing in mm, normally 0.2")
    parser.add_argument("--base-mm", type=float, default=3, help="Minimum solid base thickness")
    parser.add_argument("--depth-resolution-m", type=float, help="Defaults to the land resolution")
    parser.add_argument("--depth-layers-per-stratum", type=int, help="Override the seabed layer count")
    parser.add_argument("--stl", action="store_true", help="Export printable parts and base")
    add_fit_options(parser)
    args = parser.parse_args()
    try:
        size = canvas_size(args)
        proportional = args.size_mm == "auto" or args.layers_per_stratum is None
        scale = Scale(args.layer_height_mm, args.vertical_resolution_m,
                      None if proportional else args.layers_per_stratum, args.base_mm,
                      args.depth_resolution_m, args.depth_layers_per_stratum)
        pitch = args.pitch_mm
        if pitch is None:
            pitch = max(0.2, size / 2200) if args.size_mm == "auto" else 0.2
        if not isfinite(pitch) or pitch <= 0:
            raise ValueError("Grid pitch must be finite and positive")
        if size / pitch > 5000:
            raise ValueError("Grid exceeds 5000 cells per side. Increase --pitch-mm or use spain.scale.")
        values, ids, land, factors, main, inset, islands = build(size, args.bed_mm, pitch, args.stl)
        projected = np.where(islands, inset.scale, main.scale)
        layers = scale.layers(values, projected)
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
        "size_mm": size,
        "pitch_mm": size / values.shape[0],
        "scale_mode": "proportional" if proportional else "fixed",
        "frames": {
            name: {
                "mm_per_metre": frame.scale,
                "layers_per_stratum": PrintScale(frame.scale, scale.layer_height_mm,
                                                 scale.vertical_resolution_m).layers_per_stratum,
            }
            for name, frame in (("main", main), ("inset", inset))
        },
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
    print(f"Canvas {size:.3f} mm, grid pitch {summary['pitch_mm']:.4f} mm")
    for name, frame in summary["frames"].items():
        print(f"{name}: {frame['layers_per_stratum']:.6f} proportional layers per {scale.vertical_resolution_m:g} m")
    print(f"Maximum elevation {values.max():.1f} m ({summary['elevation_mm']:g} mm)")
    print(f"Maximum depth {-values.min():.1f} m ({summary['depth_mm']:g} mm)")
    print(f"Solid base {summary['base_mm']:g} mm")
    print(f"Sea level {summary['sea_level_mm']:g} mm above the bottom")
    print(f"Total relief height {summary['total_height_mm']:g} mm")
    if args.stl:
        export_parts(parser, args)


if __name__ == "__main__":
    main()
