"""Calculate the relief scale or the required canvas without sampling terrain."""

import argparse
from math import isfinite

from earth_puzzles.geometry import tile_count
from earth_puzzles.scaling import PrintScale
from spain.map import layout, load_pieces


def size_option(value):
    if value == "auto":
        return value
    size = float(value)
    if not isfinite(size) or size <= 0:
        raise argparse.ArgumentTypeError("Use a positive size in mm or auto")
    return size


def layers_option(value):
    if value == "auto":
        return None
    count = int(value)
    if count <= 0:
        raise argparse.ArgumentTypeError("Use a positive integer or auto")
    return count


def add_scale_options(parser):
    parser.add_argument("--size-mm", "--canvas-mm", type=size_option, default=220,
                        help="Square side in mm (default 220), or auto to solve for size")
    parser.add_argument("--layer-height-mm", type=float, default=0.2, help="Layer thickness in mm")
    parser.add_argument("--vertical-resolution-m", type=float, default=100, help="Metres per stratum")
    parser.add_argument("--layers-per-stratum", type=layers_option, default=None,
                        help="Whole layers per stratum, or auto for proportional relief (default)")


def canvas_size(args):
    if args.size_mm != "auto":
        return args.size_mm
    # The layout scales linearly, including its margins and the Canary inset.
    reference = 220
    _, main, _ = layout(load_pieces(), reference)
    scale = PrintScale(main.scale, args.layer_height_mm, args.vertical_resolution_m)
    return scale.canvas(reference, args.layers_per_stratum)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    add_scale_options(parser)
    parser.add_argument("--bed-mm", type=float, default=220, help="Usable square bed side in mm")
    args = parser.parse_args()
    try:
        size = canvas_size(args)
        tiles = tile_count(size, args.bed_mm)
        _, main, inset = layout(load_pieces(), size)
        print(f"Canvas {size:.3f} x {size:.3f} mm, {tiles} x {tiles} base tiles")
        for label, placement in (("Main map", main), ("Canary inset", inset)):
            scale = PrintScale(placement.scale, args.layer_height_mm, args.vertical_resolution_m)
            print(f"{label} 1:{scale.denominator:,.0f}")
            print(f"  {scale.layers_per_stratum:.6f} layers per {scale.stratum_m:g} m")
            print(f"  One layer per {scale.metres_per_layer:.2f} m")
            if args.layers_per_stratum and args.size_mm != "auto":
                print(f"  Fixed layer exaggeration: {args.layers_per_stratum / scale.layers_per_stratum:.2f}x")
    except (OSError, ValueError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
