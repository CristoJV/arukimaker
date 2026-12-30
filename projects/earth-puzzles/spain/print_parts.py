"""Export Spain puzzle STLs from the generated map and relief."""

import argparse
import json

import numpy as np

from earth_puzzles.assembly import build_meshes
from earth_puzzles.parts import Fit
from spain.map import OUTPUT
from spain.placement import write_placement


def add_fit_options(parser):
    parser.add_argument("--preset", choices=["four-175", "four-350"], help="Four plates for the 350 mm or 680 mm map")
    parser.add_argument("--joint-mm", type=float, help="Lateral tab depth in mm, zero for rear keys")
    parser.add_argument("--seat-depth-mm", type=float, default=2.4,
                        help="Seat depth below sea level or the lowest point of a carrier")
    parser.add_argument("--rim-height-mm", type=float, default=1.2,
                        help="Minimum lip above the seat at coasts and outer edges")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    add_fit_options(parser)
    export_parts(parser, parser.parse_args())


def export_parts(parser, args):
    output = OUTPUT / args.preset if args.preset else OUTPUT
    try:
        data = json.loads((output / "map.json").read_text())
        settings = json.loads((output / "relief.json").read_text())
        fit = Fit(settings["settings"]["layer_height_mm"], args.seat_depth_mm, args.rim_height_mm)
        joint = args.joint_mm if args.joint_mm is not None else settings.get("joint_mm", 0)
        if not np.isfinite(joint) or joint < 0:
            raise ValueError("Joint depth must be finite and non-negative")
        with np.load(output / "relief.npz") as relief:
            if not np.isclose(settings["pitch_mm"] * relief["height_layers"].shape[0], data["size_mm"]):
                raise ValueError("Map and relief sizes differ. Run python -m spain.generate first.")
            removable = {p["code"] for p in data["pieces"] if p["code"].startswith("ES")}
            result = build_meshes(output / "stl", data["pieces"], relief, settings,
                                  data["tiles_per_side"], data.get("bed_mm", 220),
                                  removable, {"ES630", "ES38"}, fit, joint)
    except (OSError, ValueError) as error:
        parser.error(str(error))
    (output / "assembly.json").write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
    write_placement(output, result)
    width = max(max(tile["size_mm"][:2]) for tile in result["base"])
    print(f"Height  {result['total_height_mm']:g} mm assembled  |  {width:g} mm max plate span")
    plates = len(result["base"])
    print(f"Parts   {len(result['pieces'])} pieces  |  {plates} {'plate' if plates == 1 else 'plates'}  |  "
          f"{len(result['joints'])} joints  |  {result['magnets']} magnets + {result['steel_plates']} steel discs")
    print(f"Output  {output / 'stl'}")


if __name__ == "__main__":
    main()
