"""Generate the Spain boundary proof in millimetres."""

import argparse
import json
from dataclasses import asdict, dataclass, field
from pathlib import Path
from xml.etree.ElementTree import Element, SubElement, ElementTree

from earth_puzzles.geometry import Box, Placement, Polygon, bounds, clip, tile_count
from earth_puzzles.gisco import countries, regions

BALEARICS = "ES53"
WEST = "ES38"
EAST = "ES35"
CANARIES = {
    WEST: ("Santa Cruz de Tenerife", {"ES703", "ES706", "ES707", "ES709"}),
    EAST: ("Las Palmas", {"ES704", "ES705", "ES708"}),
}
NEIGHBORS = {"PT", "FR", "AD", "GI", "MA", "DZ"}
MERIDIAN = -3
CITIES = {"ES630", "ES640"}
CREDIT = "Source: Eurostat/GISCO, NUTS and countries 2024. © EuroGeographics for the administrative boundaries"
OUTPUT = Path(__file__).parent / "output"


@dataclass
class Piece:
    code: str
    name: str
    land: list[Polygon]
    carrier: Box | None = None
    context: list[Polygon] = field(default_factory=list)


def load_pieces():
    regions_by_code = {code: Piece(code, name, land)
                       for code, name, land in regions("ES", 3, MERIDIAN)}
    pieces = [piece for code, piece in regions_by_code.items()
              if not code.startswith((BALEARICS, "ES70"))]
    pieces.extend(Piece(*region) for region in regions("ES", 2, MERIDIAN)
                  if region[0] == BALEARICS)
    for code, (name, islands) in CANARIES.items():
        land = [part for island in sorted(islands) for part in regions_by_code[island].land]
        pieces.append(Piece(code, name, land))

    codes = {piece.code for piece in pieces}
    required = CITIES | {BALEARICS} | set(CANARIES)
    if len(pieces) != 52 or len(codes) != 52 or not required.issubset(codes):
        raise ValueError("Expected 50 provinces and two autonomous cities")
    return sorted(pieces, key=lambda piece: piece.code)


def canary_inset(west, east, size, scale):
    # Translate the archipelago to the lower right at the mainland scale.
    extent = bounds(west.land + east.land)
    padding = size * 0.012
    width = max(extent.width * scale + 2 * padding,
                (extent.height * scale + 2 * padding) * 16 / 9)
    inset = Box(size - width, size - width * 9 / 16, size, size)
    placement = Placement(
        scale,
        (inset.left + inset.right - scale * (extent.left + extent.right)) / 2,
        (inset.top + inset.bottom + scale * (extent.top + extent.bottom)) / 2,
    )
    west = Piece(west.code, west.name, placement.apply(west.land))
    east = Piece(east.code, east.name, placement.apply(east.land))
    gap_start = bounds(west.land).right
    gap_end = bounds(east.land).left
    if gap_start >= gap_end:
        raise ValueError("The Canary provinces need a clear channel between them")
    seam = (gap_start + gap_end) / 2
    west.carrier = Box(inset.left, inset.top, seam, inset.bottom)
    east.carrier = Box(seam, inset.top, inset.right, inset.bottom)
    return [west, east], placement


def city_carrier(code, land, size):
    extent = bounds(land)
    half = max(size * 0.015, max(extent.width, extent.height) * 0.625)
    x = (extent.left + extent.right) / 2
    y = (extent.top + extent.bottom) / 2
    if code == "ES630":
        # Leave room for the Strait of Gibraltar between Ceuta and Cádiz.
        y += size * 0.007
    return Box(x - half, y - half, x + half, y + half)


def layout(pieces, size):
    neighbors = {code: Piece(code, name, land)
                 for code, name, land in countries(NEIGHBORS, MERIDIAN)}
    frame = Box(0, 0, size, size)
    by_code = {piece.code: piece for piece in pieces}
    main = [piece for piece in pieces if piece.code not in CANARIES]
    # Fit the largest Portuguese polygon, excluding the Azores and Madeira.
    portugal = max(neighbors["PT"].land, key=lambda part: bounds([part]).height)
    extent = bounds([part for piece in main for part in piece.land] + [portugal])
    placement = Placement.fit(extent, frame.pad(-size * 0.03))
    result = []
    for piece in main:
        land = placement.apply(piece.land)
        carrier = None
        if piece.code == BALEARICS:
            carrier = bounds(land).pad(size * 0.015)
        elif piece.code in CITIES:
            carrier = city_carrier(piece.code, land, size)
        result.append(Piece(piece.code, piece.name, land, carrier))

    islands, inset = canary_inset(by_code[WEST], by_code[EAST], size, placement.scale)
    result.extend(islands)
    carriers = [piece.carrier for piece in result if piece.carrier]
    for piece in result:
        for carrier in carriers:
            if carrier is not piece.carrier and any(
                    carrier.overlaps(bounds([part])) for part in piece.land):
                raise ValueError(f"Carrier overlaps {piece.name}")

    africa = neighbors.pop("MA").land + neighbors.pop("DZ").land
    neighbors["AF"] = Piece("AF", "North Africa", africa)
    for piece in neighbors.values():
        land = placement.apply(piece.land)
        if piece.code == "AF":
            for city in result:
                if city.code in CITIES:
                    city.context = clip(land, city.carrier)
        result.append(Piece(piece.code, piece.name, clip(land, frame, carriers)))
    return result, placement, inset


def outline(polygons):
    paths = []
    for polygon in polygons:
        for ring in polygon:
            coordinates = " ".join(f"{x:.4f},{y:.4f}" for x, y in ring)
            paths.append(f"M{coordinates}Z")
    return " ".join(paths)


def write_svg(pieces, size, tiles, output=OUTPUT):
    root = Element("svg", xmlns="http://www.w3.org/2000/svg",
                   width=f"{size}mm", height=f"{size}mm", viewBox=f"0 0 {size} {size}")
    SubElement(root, "metadata").text = CREDIT
    SubElement(root, "rect", width="100%", height="100%", fill="#176694")
    # Draw neighboring land first so city borders stay visible above the cutouts.
    for piece in sorted(pieces, key=lambda p: p.code in CITIES):
        group = SubElement(root, "g", id=piece.code)
        SubElement(group, "title").text = piece.name
        if piece.carrier:
            box = piece.carrier
            SubElement(group, "rect", x=str(box.left), y=str(box.top),
                       width=str(box.width), height=str(box.height), fill="#328bb6",
                       stroke="#bce3f2", **{"stroke-width": "0.25"})
        if piece.context:
            SubElement(group, "path", d=outline(piece.context), fill="#c6d3bc",
                       **{"fill-rule": "evenodd"})
        fill = "#f3e5bc" if piece.code.startswith("ES") else "#c6d3bc"
        SubElement(group, "path", d=outline(piece.land), fill=fill, stroke="#454a40",
                   **{"stroke-width": "0.16", "fill-rule": "evenodd"})
        if piece.code in CITIES:
            SubElement(group, "rect", x=str(box.left), y=str(box.top),
                       width=str(box.width), height=str(box.height),
                       fill="none", stroke="#0c405d", **{"stroke-width": "0.3"})
    for index in range(1, tiles):
        cut = size * index / tiles
        SubElement(root, "path", d=f"M{cut},0V{size} M0,{cut}H{size}", fill="none",
                   stroke="white", **{"stroke-dasharray": "2 1", "stroke-width": "0.25"})
    ElementTree(root).write(output / "map.svg", encoding="utf-8")


def add_map_options(parser):
    parser.add_argument("--size-mm", type=float, default=220, help="Square map side in mm")
    parser.add_argument("--bed-mm", type=float, default=220, help="Usable square bed side in mm")


def generate_map(size_mm, bed_mm, output=OUTPUT):
    tiles = tile_count(size_mm, bed_mm)
    pieces, main, inset = layout(load_pieces(), size_mm)
    output.mkdir(parents=True, exist_ok=True)
    write_svg(pieces, size_mm, tiles, output)
    data = {"source": CREDIT, "size_mm": size_mm, "bed_mm": bed_mm, "tiles_per_side": tiles,
            "meridian": MERIDIAN, "main": asdict(main), "inset": asdict(inset),
            "pieces": [asdict(piece) for piece in pieces]}
    (output / "map.json").write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
    print(f"Map     {size_mm:g} × {size_mm:g} mm  |  {tiles} × {tiles} tiles  |  1:{1000 / main.scale:,.0f}", flush=True)
    return pieces, main, inset


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    add_map_options(parser)
    args = parser.parse_args()
    try:
        generate_map(args.size_mm, args.bed_mm)
    except ValueError as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
