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
