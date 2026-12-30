"""Draw the magnet and release locations on the full-size boundary proof."""

from xml.etree import ElementTree as ET


def write_placement(output, assembly):
    chart = ET.parse(output / "map.svg")
    root = chart.getroot()
    namespace = "{http://www.w3.org/2000/svg}"
    ET.register_namespace("", namespace[1:-1])
    for part in assembly["pieces"]:
        group = root.find(f"{namespace}g[@id='{part['code']}']")
        for x, y in part["magnets_mm"]:
            ET.SubElement(group, namespace + "circle", cx=str(x), cy=str(y), r="1.5",
                          fill="#ad351c", stroke="white", **{"stroke-width": "0.15"})
        x, y = part["release_mm"]
        ET.SubElement(group, namespace + "circle", cx=str(x), cy=str(y), r=str(part["guide_diameter_mm"] / 2),
                      fill="white", stroke="#1b2535", **{"stroke-width": "0.22"})
    chart.write(output / "placement.svg", encoding="utf-8")
