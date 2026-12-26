"""Write one QR bit string per JSON file for manual use in OpenSCAD."""

import argparse
import getpass
import json
import subprocess
import sys
import warnings
from itertools import count
from pathlib import Path
from urllib.parse import urlsplit


OUTPUT = Path(__file__).resolve().parents[1] / "output"
FINDER = (
    "1111111",
    "1000001",
    "1011101",
    "1011101",
    "1011101",
    "1000001",
    "1111111",
)


def connected_ssid(interface):
    """Read the current link only, without scanning or reading saved profiles."""
    try:
        result = subprocess.run(
            ["iw", "dev", interface, "link"], capture_output=True, text=True, check=True
        )
    except (OSError, subprocess.CalledProcessError) as error:
        raise ValueError(f"Could not query the Wi-Fi adapter {interface} with iw.") from error
    for line in result.stdout.splitlines():
        if line.lstrip().startswith("SSID: "):
            return line.lstrip().removeprefix("SSID: ")
    raise ValueError("The adapter is not connected to a network. Use --ssid.")


def wifi_payload(args):
    from segno.helpers import make_wifi_data

    ssid = args.ssid if args.interface is None else connected_ssid(args.interface)
    if not ssid or len(ssid.encode("utf-8")) > 32:
        raise ValueError("The SSID must be 1 to 32 bytes in UTF-8.")
    security = {"wpa2": "WPA", "wpa3": "SAE", "open": "nopass"}.get(
        args.security, args.security
    )
    password = None
    if security == "nopass":
        if args.password_stdin:
            raise ValueError("An open network does not require a password.")
    else:
        if args.password_stdin:
            password = sys.stdin.readline().rstrip("\r\n")
        else:
            with warnings.catch_warnings():
                warnings.simplefilter("error", getpass.GetPassWarning)
                password = getpass.getpass("Wi-Fi password: ")
        if not password:
            raise ValueError("This network requires a password.")
    # Segno escapes the other WIFI delimiters. Some readers also require commas escaped.
    return make_wifi_data(ssid, password, security, args.hidden).replace(",", r"\,")


def url_payload(value):
    url = urlsplit(value)
    if (
        url.scheme not in ("http", "https")
        or not url.hostname
        or any(c.isspace() or ord(c) < 32 for c in value)
    ):
        raise ValueError("Enter a full HTTP or HTTPS URL without spaces.")
    if url.port == 0:
        raise ValueError("The port must be between 1 and 65535.")
    return value


def encode(args):
    import segno

    if args.command == "wifi":
        content = wifi_payload(args)
    elif args.command == "url":
        content = url_payload(args.url)
    elif args.command == "text":
        content = args.file.read_text(encoding="utf-8") if args.file else args.text
    else:
        with args.file.open("rb") as source:
            # A version 40-L QR holds at most 2953 bytes in byte mode.
            content = source.read(2954)
        if len(content) > 2953:
            raise ValueError("The file exceeds the QR capacity of 2953 bytes.")
    if not content:
        raise ValueError("The input cannot be empty.")
    binary = args.command == "binary"
    version = (args.modules - 17) // 4 if args.modules else args.version
    try:
        qr = segno.make_qr(
            content,
            error=args.error,
            version=version,
            boost_error=False,
            mode="byte" if binary else None,
            encoding=None if binary else "utf-8",
        )
    except segno.DataOverflowError as error:
        raise ValueError(
            "The data does not fit in the QR code. Shorten the input, lower the "
            "error correction level, or increase --modules or --version."
        ) from error
    return ["".join(map(str, row)) for row in qr.matrix]


def from_image(path, threshold):
    from PIL import Image

    with Image.open(path) as source:
        image = Image.new("RGBA", source.size, "white")
        image.alpha_composite(source.convert("RGBA"))
        dark = image.convert("L").point(lambda value: 255 if value < threshold else 0)

    bounds = dark.getbbox()
    if not bounds:
        raise ValueError("The image is blank.")
    symbol = dark.crop(bounds)
    width, height = symbol.size
    pixels = symbol.load()
    # The first black run spans the seven modules of the upper-left finder.
    run = next((x for x in range(width) if not pixels[x, 0]), width)
    version = round((7 * width / run - 17) / 4) if run else 0
    size = 17 + 4 * version
    if not 1 <= version <= 40 or min(width, height) < size:
        raise ValueError("Use an upright, standard QR code with no surrounding graphics.")

    rows = []
    for y in range(size):
        cy = int((y + 0.5) * height / size)
        row = ""
        for x in range(size):
            cx = int((x + 0.5) * width / size)
            row += "1" if pixels[cx, cy] else "0"
        rows.append(row)

    for x, y in ((0, 0), (size - 7, 0), (0, size - 7)):
        if any(rows[y + i][x : x + 7] != line for i, line in enumerate(FINDER)):
            raise ValueError("Could not identify all three QR finder patterns.")
    return rows


def output_name(value):
    name = Path(value)
    if name.parent not in (Path("."), Path("output")) or name.suffix not in ("", ".json"):
        raise argparse.ArgumentTypeError("Use a filename such as guests.json in output/.")
    if not name.stem.strip() or name.stem in (".", ".."):
        raise argparse.ArgumentTypeError("The filename cannot be empty.")
    return name.stem


def save_qr(rows, name):
    OUTPUT.mkdir(exist_ok=True)
    data = json.dumps({"qr_bits": "".join(rows)}) + "\n"
    for number in count(1):
        suffix = "" if number == 1 else f"-{number}"
        target = OUTPUT / f"{name}{suffix}.json"
        try:
            # Exclusive creation also protects simultaneous runs with the same name.
            with target.open("x", encoding="utf-8") as output:
                output.write(data)
            return target
        except FileExistsError:
            continue


def module_count(value):
    count = int(value)
    if not 21 <= count <= 177 or (count - 21) % 4:
        raise argparse.ArgumentTypeError("Use 21, 25, 29, …, 177 modules per side.")
    return count


def build_parser():
    parser = argparse.ArgumentParser(description="Save a QR bit string as a JSON file in output/.")
    commands = parser.add_subparsers(dest="command", required=True)
    common = argparse.ArgumentParser(add_help=False)
    common.add_argument("-o", "--output", type=output_name,
                        help="JSON filename in output/ (defaults to the subcommand name)")

    encoding = argparse.ArgumentParser(add_help=False, parents=[common])
    encoding.add_argument("--error", type=str.upper, choices=("L", "M", "Q", "H"), default="M",
                          help="Error correction level L, M, Q, or H (default: M)")
    size = encoding.add_mutually_exclusive_group()
    size.add_argument("--version", type=int, choices=range(1, 41), metavar="1-40",
                      help="QR version (defaults to the smallest version that fits the data)")
    size.add_argument("--modules", type=module_count, metavar="N",
                      help="Modules per side, excluding the margin (21, 25, 29, …, 177)")

    wifi = commands.add_parser("wifi", parents=[encoding], help="Wi-Fi network access")
    network = wifi.add_mutually_exclusive_group(required=True)
    network.add_argument("--ssid", help="Network name")
    network.add_argument("--interface", "--adapter", help="Connected Linux Wi-Fi adapter (requires iw)")
    wifi.add_argument("--security", type=str.lower, choices=("wpa", "wpa2", "wpa3", "wep", "open"),
                      default="wpa", help="Network security (default: WPA/WPA2)")
    wifi.add_argument("--hidden", action="store_true", help="The network is hidden")
    wifi.add_argument("--password-stdin", action="store_true",
                      help="Read the password from the first line of stdin instead of prompting")

    text = commands.add_parser("text", parents=[encoding], help="UTF-8 text")
    source = text.add_mutually_exclusive_group(required=True)
    source.add_argument("text", nargs="?", help="Literal text")
    source.add_argument("--file", type=Path, help="UTF-8 text file")

    url = commands.add_parser("url", parents=[encoding], help="Web link")
    url.add_argument("url", help="Full HTTP or HTTPS URL")

    binary = commands.add_parser("binary", parents=[encoding], help="Raw file bytes")
    binary.add_argument("file", type=Path, help="Binary file")

    image = commands.add_parser("image", parents=[common], help="Existing QR code in an image")
    image.add_argument("file", type=Path, help="Image of a standard QR code")
    image.add_argument("--threshold", type=int, choices=range(1, 256), default=128,
                       metavar="1-255", help="Brightness threshold (default: 128)")
    return parser


def main():
    parser = build_parser()
    args = parser.parse_args()
    try:
        rows = from_image(args.file, args.threshold) if args.command == "image" else encode(args)
        target = save_qr(rows, args.output or args.command)
        size = len(rows)
        print(f"{target} · {size} × {size} modules · version {(size - 17) // 4}")
    except (EOFError, getpass.GetPassWarning):
        parser.error("No terminal is available for the password prompt. Use --password-stdin.")
    except (OSError, ValueError, ImportError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
