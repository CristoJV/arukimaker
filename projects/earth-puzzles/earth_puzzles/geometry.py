"""Equal Earth coordinates and square print layouts."""

from dataclasses import dataclass
from math import asin, ceil, cos, isfinite, radians, sin, sqrt

Point = tuple[float, float]
Ring = list[Point]
Polygon = list[Ring]


def equal_earth(longitude: float, latitude: float, meridian: float = 0) -> Point:
    """Return east and north in metres on the WGS84 authalic sphere."""
    a1, a2, a3, a4 = 1.340264, -0.081106, 0.000893, 0.003796
    radius = 6371007.1809
    theta = asin(sqrt(3) / 2 * sin(radians(latitude)))
    t2 = theta**2
    t6 = t2**3
    denominator = a1 + 3 * a2 * t2 + 7 * a3 * t6 + 9 * a4 * t6 * t2
    x = 2 * sqrt(3) * radians(longitude - meridian) * cos(theta) / (3 * denominator)
    y = theta * (a1 + a2 * t2 + a3 * t6 + a4 * t6 * t2)
    return radius * x, radius * y


@dataclass(frozen=True)
class Box:
    left: float
    top: float
    right: float
    bottom: float

    @property
    def width(self):
        return self.right - self.left

    @property
    def height(self):
        return self.bottom - self.top

    def pad(self, margin):
        return Box(self.left - margin, self.top - margin,
                   self.right + margin, self.bottom + margin)

    def overlaps(self, other):
        return (self.left < other.right and self.right > other.left
                and self.top < other.bottom and self.bottom > other.top)


def bounds(polygons: list[Polygon]) -> Box:
    points = [point for polygon in polygons for point in polygon[0]]
    xs, ys = zip(*points)
    return Box(min(xs), min(ys), max(xs), max(ys))


@dataclass(frozen=True)
class Placement:
    """Map projected metres to millimetres measured from the top left."""
    scale: float
    offset_x: float
    offset_y: float

    @classmethod
    def fit(cls, source: Box, target: Box):
        scale = min(target.width / source.width, target.height / source.height)
        return cls(scale,
                   (target.left + target.right - scale * (source.left + source.right)) / 2,
                   (target.top + target.bottom + scale * (source.top + source.bottom)) / 2)

    def apply(self, polygons: list[Polygon]) -> list[Polygon]:
        return [[[(self.offset_x + x * self.scale, self.offset_y - y * self.scale)
                  for x, y in ring] for ring in polygon] for polygon in polygons]


def tile_count(size_mm: float, bed_mm: float) -> int:
    if any(not isfinite(value) or value <= 0 for value in (size_mm, bed_mm)):
        raise ValueError("Map and bed dimensions must be finite and positive")
    return ceil(size_mm / bed_mm)


def clip(polygons: list[Polygon], frame: Box, exclude: list[Box] | None = None) -> list[Polygon]:
    """Clip land to a rectangular frame, optionally cutting out carrier footprints."""
    from shapely import Polygon as Shape, box, get_parts, union_all

    window = box(frame.left, frame.top, frame.right, frame.bottom)
    for cut in exclude or []:
        window = window.difference(box(cut.left, cut.top, cut.right, cut.bottom))
    land = union_all([Shape(polygon[0], polygon[1:]) for polygon in polygons])
    return [[list(ring.coords) for ring in (part.exterior, *part.interiors)]
            for part in get_parts(land.intersection(window)) if part.area > 0]


def geographic(placement: Placement, x, y, meridian: float):
    """Invert Equal Earth at arrays of map coordinates in millimetres."""
    import numpy as np

    radius = 6371007.1809
    east = (x - placement.offset_x) / (radius * placement.scale)
    north = (placement.offset_y - y) / (radius * placement.scale)
    theta = north / 1.340264
    for _ in range(5):
        t2 = theta**2
        t6 = t2**3
        value = theta * (1.340264 - 0.081106 * t2 + 0.000893 * t6 + 0.003796 * t6 * t2)
        derivative = 1.340264 - 3 * 0.081106 * t2 + 7 * 0.000893 * t6 + 9 * 0.003796 * t6 * t2
        theta -= (value - north) / derivative
    lon = meridian + np.degrees(east * 3 * derivative / (2 * sqrt(3) * np.cos(theta)))
    lat = np.degrees(np.arcsin(2 * np.sin(theta) / sqrt(3)))
    return lon, lat
