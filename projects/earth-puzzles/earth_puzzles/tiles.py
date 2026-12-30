"""Equal square tiles joined by recessed, printable butterfly keys."""

from math import ceil

import numpy as np
from scipy import ndimage


def butterfly(pitch):
    """Two tapered lobes form a single key across a butt seam."""
    half = ceil(7 / pitch)
    height = ceil(4 / pitch)
    y, x = np.indices((height * 2, half * 2))
    x = abs(x + 0.5 - half) * pitch
    y = abs(y + 0.5 - height) * pitch
    return y <= 2 + 2 * x / (half * pitch)


def add_keys(top, bottom, tiles, pitch, layer, minimum):
    if tiles == 1:
        return None, []
    if len(top) % tiles:
        raise ValueError("The number of grid cells must be divisible by the tile count")
    width = len(top) // tiles
    key = butterfly(pitch)
    cut = ndimage.binary_dilation(key, iterations=1)
    h, w = np.array(key.shape) // 2
    depth = ceil(1.6 / layer - 1e-8) * layer
    if width < 4 * w:
        raise ValueError("Base tiles are too small for interlocking keys")
    positions = []
    for horizontal in (False, True):
        ceiling = top.T if horizontal else top
        back = bottom.T if horizontal else bottom
        for line in range(width, len(top), width):
            for start in range(0, len(top), width):
                for fraction in (0.25, 0.75):
                    target = start + int(fraction * width)
                    candidates = range(start + w, start + width - w)
                    for centre in sorted(candidates, key=lambda n: abs(n - target)):
                        region = (slice(centre - h, centre + h), slice(line - w, line + w))
                        if not np.all(back[region] == 0) or not np.all(ceiling[region] >= minimum + depth):
                            continue
                        back[region][cut] = depth
                        x, y = (centre, line) if horizontal else (line, centre)
                        positions.append({"x_mm": round(x * pitch, 3), "y_mm": round(y * pitch, 3),
                                          "rotation_deg": 90 if horizontal else 0})
                        break
                    else:
                        raise ValueError("No solid area for a seam key")
    return np.where(key, depth, np.nan), positions


def side_joints(cells, tiles, pitch, depth_mm):
    """Split the base into interlocking footprints with two tabs per shared edge.

    The first tab belongs to the lower-index tile and the second to its
    neighbor. The two halves are machined from the same registered grid.
    """
    if cells % tiles:
        raise ValueError("The grid must divide evenly into tiles")
    width = cells // tiles
    depth = int(np.ceil(depth_mm / pitch - 1e-8))
    if depth < 4 or 8 * depth > width:
        raise ValueError("The lateral tabs need at least four cells of depth and room for both lobes")
    axis = np.arange(cells) // width
    owner = axis[:, None] * tiles + axis[None, :]
    # An undercut neck and a round head lock in the plane of the map.
    y, x = np.indices((2 * depth, depth)) + 0.5
    head = (x - 0.55 * depth)**2 + (y - depth)**2 <= (0.45 * depth)**2
    neck = (x <= 0.55 * depth) & (abs(y - depth) <= 0.24 * depth)
    tab = head | neck
    joints = []
    for horizontal in (False, True):
        labels = owner.T if horizontal else owner
        for line in range(width, cells, width):
            for start in range(0, cells, width):
                for direction, fraction in ((1, 1 / 3), (-1, 2 / 3)):
                    centre = start + round(fraction * width)
                    if direction == 1:
                        tab_area = labels[centre - depth:centre + depth, line:line + depth]
                        source = labels[centre, line - 1]
                    else:
                        tab_area = labels[centre - depth:centre + depth, line - depth:line][:, ::-1]
                        source = labels[centre, line]
                    tab_area[tab] = source
                    x, y = (centre, line) if horizontal else (line, centre)
                    joints.append({"x_mm": round(x * pitch, 3), "y_mm": round(y * pitch, 3),
                                   "axis": "y" if horizontal else "x", "direction": direction,
                                   "tab_tile": int(source) + 1})
    # Remove a single strip on just one side of each interface. The square
    # neighborhood also opens the corners of the sockets for vertical insertion.
    gap_cells = int(ceil(0.35 / pitch - 1e-8))
    gap = owner > ndimage.minimum_filter(owner, size=2 * gap_cells + 1, mode="nearest")
    owner[gap] = -1
    return owner, joints


def joint_keepout(owner, pitch):
    """Exclude the whole interlock, its kerf and the hardware margin."""
    if owner is None:
        return None
    return ndimage.distance_transform_edt(owner >= 0) * pitch < 3.2
