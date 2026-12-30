"""Draw the magnet and release locations on the full-size boundary proof."""

from xml.etree import ElementTree as ET

from rasterio.features import shapes
from rasterio.transform import Affine

from earth_puzzles.tiles import side_joints
from spain.map import outline


def write_placement(output, assembly):
    chart = ET.parse(output / "map.svg")
    root = chart.getroot()
    namespace = "{http://www.w3.org/2000/svg}"
    ET.register_namespace("", namespace[1:-1])
    if assembly["joint_depth_mm"]:
        # Replace the nominal straight seam with the actual printable kerf.
        for path in root.findall(f"{namespace}path"):
            root.remove(path)
        tiles = round(len(assembly["base"])**0.5)
        pitch = assembly["pitch_mm"]
        cells = round(float(root.get("width")[:-2]) / pitch)
        owner, _ = side_joints(cells, tiles, pitch, assembly["joint_depth_mm"])
        gap = owner == -1
        contours = [geometry["coordinates"] for geometry, _ in
                    shapes(gap.astype("uint8"), mask=gap, transform=Affine.scale(pitch))]
        ET.SubElement(root, namespace + "path", d=outline(contours), fill="white",
                      **{"fill-rule": "evenodd"})
    for part in assembly["pieces"]:
        group = root.find(f"{namespace}g[@id='{part['code']}']")
        for x, y in part["magnets_mm"]:
            ET.SubElement(group, namespace + "circle", cx=str(x), cy=str(y), r="1.5",
                          fill="#ad351c", stroke="white", **{"stroke-width": "0.15"})
        x, y = part["release_mm"]
        ET.SubElement(group, namespace + "circle", cx=str(x), cy=str(y), r=str(part["guide_diameter_mm"] / 2),
                      fill="white", stroke="#1b2535", **{"stroke-width": "0.22"})
    chart.write(output / "placement.svg", encoding="utf-8")
