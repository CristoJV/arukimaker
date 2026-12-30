"""Export Spain puzzle STLs from the generated map and relief."""

import argparse
import json

import numpy as np

from earth_puzzles.assembly import build_meshes
from earth_puzzles.parts import Fit
from spain.map import OUTPUT
from spain.placement import write_placement


def add_fit_options(parser):
    parser.add_argument("--seat-depth-mm", type=float, default=2.4,
                        help="Seat depth below sea level or the lowest point of a carrier")
    parser.add_argument("--rim-height-mm", type=float, default=1.2,
                        help="Minimum lip above the seat at coasts and outer edges")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    add_fit_options(parser)
    export_parts(parser, parser.parse_args())


def export_parts(parser, args):
    try:
        data = json.loads((OUTPUT / "map.json").read_text())
        settings = json.loads((OUTPUT / "relief.json").read_text())
        fit = Fit(settings["settings"]["layer_height_mm"], args.seat_depth_mm, args.rim_height_mm)
        with np.load(OUTPUT / "relief.npz") as relief:
            if not np.isclose(settings["pitch_mm"] * relief["height_layers"].shape[0], data["size_mm"]):
                raise ValueError("Map and relief sizes differ. Run python -m spain.generate first.")
            removable = {p["code"] for p in data["pieces"] if p["code"].startswith("ES")}
            result = build_meshes(OUTPUT / "stl", data["pieces"], relief, settings,
                                  data["tiles_per_side"], data.get("bed_mm", 220),
                                  removable, {"ES630", "ES38"}, fit)
    except (OSError, ValueError) as error:
        parser.error(str(error))
    (OUTPUT / "assembly.json").write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
    write_placement(OUTPUT, result)
    print(f"{len(result['pieces'])} removable pieces, {len(result['base'])} base tiles")
    print(f"Magnets required: {result['magnets']} and steel plates: {result['steel_plates']}")
    print(f"Total assembled height: {result['total_height_mm']:g} mm")
    print(OUTPUT / "stl")


if __name__ == "__main__":
    main()
