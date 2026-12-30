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


def build(size, bed, pitch, printing, output):
    pieces, main, inset = generate_map(size, bed, output)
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
    print("Terrain Sampling land and seabed…", flush=True)
    main_factor = sample(axis, land, main, MERIDIAN, ~islands, values)
    inset_factor = sample(axis, land, inset, MERIDIAN, islands, values)
    return values, ids, land, [main_factor, inset_factor], main, inset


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
    preset = parser.parse_known_args()[0].preset
    if preset == "four-175":
        parser.set_defaults(size_mm=350, bed_mm=190, pitch_mm=0.2, joint_mm=15,
                            layers_per_stratum=1, vertical_resolution_m=100)
    elif preset == "four-350":
        parser.set_defaults(size_mm=680, bed_mm=350, pitch_mm=0.4, joint_mm=10,
                            layers_per_stratum=1, vertical_resolution_m=200)
    args = parser.parse_args()
    output = OUTPUT / args.preset if args.preset else OUTPUT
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
        joint = args.joint_mm or 0
        if not isfinite(joint) or joint < 0:
            raise ValueError("Joint depth must be finite and non-negative")
        tiles = ceil(size / args.bed_mm)
        if args.stl and tiles > 1 and size / tiles + joint > args.bed_mm + 1e-8:
            raise ValueError("Reduce --size-mm to leave space for the lateral tabs")
        values, ids, land, factors, main, inset = build(size, args.bed_mm, pitch, args.stl, output)
        layers = scale.layers(values, main.scale, land=land)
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
        "joint_mm": joint,
        "pitch_mm": size / values.shape[0],
        "scale_mode": "proportional" if proportional else "fixed",
        "coast": {"land_min_layers": 0, "water_max_layers": -1},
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
    np.savez_compressed(output / "relief.npz", metres=values, land=land, piece_ids=ids,
                        layers=layers, height_layers=height)
    (output / "relief.json").write_text(json.dumps(summary, indent=2) + "\n")
    preview(output / "relief.png", values, land, ids, layers)
    mode = "Proportional" if args.layers_per_stratum is None else (
        f"{args.layers_per_stratum} {'layer' if args.layers_per_stratum == 1 else 'layers'}")
    print(f"Relief  {mode} / {scale.vertical_resolution_m:g} m  |  "
          f"{scale.layer_height_mm:g} mm layers  |  {summary['pitch_mm']:.3g} mm grid")
    print(f"Range   +{values.max():,.0f} m → +{summary['elevation_mm']:g} mm  |  "
          f"−{-values.min():,.0f} m → −{summary['depth_mm']:g} mm")
    if not args.stl:
        print(f"Height  {summary['total_height_mm']:g} mm including {summary['base_mm']:g} mm base")
        print(f"Output  {output}")
    if args.stl:
        export_parts(parser, args)


if __name__ == "__main__":
    main()
