"""Generate closed, printable solids from two registered height grids."""

from dataclasses import dataclass
from pathlib import Path
import struct

import manifold3d as md
import numpy as np


@dataclass
class Solid:
    vertices: np.ndarray
    faces: np.ndarray

    def checked(self):
        mesh = md.Mesh(self.vertices, self.faces)
        solid = md.Manifold(mesh)
        if solid.status() != md.Error.NoError or solid.volume() <= 0:
            raise ValueError(f"Invalid mesh: {solid.status()}")
        return solid


def surface(pixels, pitch, reverse=False, shoreline=None):
    """Build flat cells with a narrow transition at changes of height.

    At each grid junction the four adjacent cells share one vertex on
    plateaus. A small bevel separates the corners at a height change,
    including diagonal saddles where vertical walls could touch.
    """
    rows, cols = pixels.shape
    padded = np.pad(pixels, 1, constant_values=np.nan)
    corners = np.stack((padded[:-1, :-1], padded[:-1, 1:],
                        padded[1:, 1:], padded[1:, :-1]), axis=-1)
    valid = np.isfinite(corners)
    low = np.min(corners, axis=-1, where=valid, initial=np.inf)
    high = np.max(corners, axis=-1, where=valid, initial=-np.inf)
    split = (low != high) & valid.any(axis=-1)
    # A boundary junction can have one, two or three cells. Keep the
    # footprint on its original edges instead of rounding its outline.
    split &= valid.all(axis=-1)
    offsets = np.array([[-1, -1], [1, -1], [1, 1], [-1, 1]], dtype=np.float32)
    count = np.where(split, 4, valid.any(axis=-1)).astype(np.uint32)
    start = np.cumsum(count.ravel(), dtype=np.uint32).reshape(count.shape) - count
    ids = start[..., None] + split[..., None] * np.arange(4, dtype=np.uint32)
    vertices = np.empty((int(count.sum()), 3), dtype=np.float32)
    for k in range(4):
        y, x = np.nonzero(valid[..., k])
        v = ids[y, x, k]
        shift = split[y, x] * 0.2
        vertices[v, 0] = (x + offsets[k, 0] * shift) * pitch
        vertices[v, 1] = (y + offsets[k, 1] * shift) * pitch
        vertices[v, 2] = corners[y, x, k]
    # At a boundary junction retain the highest surface for the top,
    # and the lowest for the underside.
    edge_height = low if reverse else high
    if shoreline is not None:
        # Where the shore meets the edge of a carrier, the corner is
        # shared by land and water. Keep the transition on the boundary.
        coastal_edge = (count == 1) & (low < shoreline) & (high > shoreline)
        edge_height[coastal_edge] = shoreline
    vertices[start[(count == 1)], 2] = edge_height[count == 1]
    del padded, corners, valid, low, high
    faces = []

    def quads(a, b, c, d, mask):
        for first, second, third in ((a, b, c), (a, c, d)):
            keep = mask & (first != second) & (second != third) & (third != first)
            faces.append(np.column_stack((first[keep], second[keep], third[keep])))

    nw, ne, se, sw = np.moveaxis(ids, -1, 0)
    quads(se[:-1, :-1], sw[:-1, 1:], nw[1:, 1:], ne[1:, :-1], np.isfinite(pixels))
    quads(sw[:-1, 1:-1], se[:-1, 1:-1], ne[1:, 1:-1], nw[1:, 1:-1],
          split[:-1, 1:-1] | split[1:, 1:-1])
    quads(ne[1:-1, :-1], nw[1:-1, 1:], sw[1:-1, 1:], se[1:-1, :-1],
          split[1:-1, :-1] | split[1:-1, 1:])
    quads(nw, ne, se, sw, split)
    triangles = np.concatenate(faces)
    if reverse:
        triangles = triangles[:, ::-1].copy()
    return vertices, triangles, start.astype(np.uint32)


def height_solid(top, bottom, pitch, shoreline=None):
    """Use NaN to mark cells outside an outline. Rows run from south to north."""
    top, bottom = np.asarray(top, dtype=np.float32), np.asarray(bottom, dtype=np.float32)
    inside = np.isfinite(top)
    if not np.array_equal(inside, np.isfinite(bottom)) or (top[inside] <= bottom[inside]).any():
        raise ValueError("Invalid column thickness or footprint")
    upper, up_faces, up_ids = surface(top, pitch, shoreline=shoreline)
    lower, down_faces, down_ids = surface(bottom, pitch, reverse=True)
    offset = len(upper)
    down_ids += offset
    down_faces += offset
    a = up_ids[:-1, :-1]
    b = up_ids[:-1, 1:]
    c = up_ids[1:, 1:]
    d = up_ids[1:, :-1]
    lower_at = np.zeros(len(upper) + 1, dtype=np.uint32)
    lower_at[up_ids] = down_ids
    sides = []
    for edge, start, end in (
            (inside & ~np.pad(inside[:-1], ((1, 0), (0, 0))), a, b),
            (inside & ~np.pad(inside[:, 1:], ((0, 0), (0, 1))), b, c),
            (inside & ~np.pad(inside[1:], ((0, 1), (0, 0))), c, d),
            (inside & ~np.pad(inside[:, :-1], ((0, 0), (1, 0))), d, a)):
        i, j = start[edge], end[edge]
        u, v = lower_at[i], lower_at[j]
        sides.extend([np.column_stack((u, v, j)), np.column_stack((u, j, i))])
    return Solid(np.concatenate((upper, lower)), np.concatenate((up_faces, down_faces, *sides)))


def write_stl(path: Path, solid: Solid):
    """Write binary STL in batches to keep memory bounded on large maps."""
    with path.open("wb") as file:
        file.write(b"Earth Puzzles - millimetres".ljust(80, b"\0"))
        file.write(struct.pack("<I", len(solid.faces)))
        for start in range(0, len(solid.faces), 100_000):
            triangles = solid.vertices[solid.faces[start:start + 100_000]]
            normals = np.cross(triangles[:, 1] - triangles[:, 0], triangles[:, 2] - triangles[:, 0])
            lengths = np.linalg.norm(normals, axis=1)
            if np.any(lengths == 0):
                raise ValueError(f"Degenerate triangles in {path.name}")
            data = np.zeros(len(triangles), dtype=[("normal", "<f4", 3), ("points", "<f4", (3, 3)),
                                                  ("attribute", "<u2")])
            data["normal"] = normals / lengths[:, None]
            data["points"] = triangles
            file.write(data.tobytes())
