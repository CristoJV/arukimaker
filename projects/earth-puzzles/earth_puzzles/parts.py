"""Plan one magnetic catch and one hollow locator per removable part."""

from dataclasses import dataclass
from math import ceil

import numpy as np
from scipy import ndimage

from .engraving import place_label, label_positions

MAGNET_DIAMETER = 3.0
MAGNET_THICKNESS = 2.0
PLATE_THICKNESS = 0.5
POCKET_RADIUS = 1.7
CLEARANCE = 0.2
BORE_RADIUS = 0.6
WALL = 0.4


def stepped(mm, layer):
    return ceil(mm / layer - 1e-8) * layer


@dataclass(frozen=True)
class Fit:
    layer: float
    seat_depth: float = 2.4
    rim_height: float = 1.2

    def __post_init__(self):
        if not np.isfinite(self.seat_depth) or self.seat_depth < 2.4:
            raise ValueError("Seat depth must be at least 2.4 mm")
        if not np.isfinite(self.rim_height) or not 0 <= self.rim_height <= self.seat_depth:
            raise ValueError("Rim height must be between zero and the seat depth")

    @property
    def base_pocket(self):
        return stepped(1.6, self.layer)

    @property
    def plate_pocket(self):
        return stepped(MAGNET_THICKNESS + PLATE_THICKNESS + 0.3 - self.base_pocket, self.layer)

    @property
    def guide_height(self):
        return stepped(1.2, self.layer)

    @property
    def guide_socket(self):
        return self.guide_height + self.layer

    @property
    def depth(self):
        return stepped(self.seat_depth, self.layer)

    @property
    def rim(self):
        return stepped(self.rim_height, self.layer)


@dataclass
class Part:
    code: str
    name: str
    region: tuple
    mask: np.ndarray
    top: np.ndarray
    bottom: np.ndarray
    seat: float
    magnet: tuple
    guide: tuple
    guide_radius: float
    label_side: str
    omitted_area: float
    label_angle: int = 0
    back_label: tuple | None = None


def footprint(source, pitch):
    """Retain the largest printable component after allowing for the fit."""
    radius = ceil(CLEARANCE / pitch - 1e-8)
    core = ndimage.binary_erosion(source, structure=np.ones((3, 3)), iterations=radius)
    groups, count = ndimage.label(core)
    if not count:
        raise ValueError("No printable area after allowing for clearance")
    largest = np.argmax(np.bincount(groups.ravel())[1:]) + 1
    mask = groups == largest
    # Remove corner-only contacts around small voids.
    for _ in range(2):
        a, b = mask[:-1, :-1], mask[:-1, 1:]
        c, d = mask[1:, :-1], mask[1:, 1:]
        diagonal = (a & d & ~b & ~c) | (b & c & ~a & ~d)
        a[diagonal] = False
        b[diagonal] = False
    groups, count = ndimage.label(mask)
    largest = np.argmax(np.bincount(groups.ravel())[1:]) + 1
    return groups == largest


def pocket_radius(pitch):
    """Allow for the bevel at the bottom of a rasterized circular pocket."""
    return max(POCKET_RADIUS, MAGNET_DIAMETER / 2 + 0.9 * pitch)


def registration(mask, pitch, blocked=None):
    """Keep the catch near the centroid and maximize the guide's lever arm."""
    margin = ndimage.distance_transform_edt(np.pad(mask, 1))[1:-1, 1:-1] * pitch
    if blocked is not None:
        margin = np.minimum(margin, ndimage.distance_transform_edt(~blocked) * pitch)
    catch_radius = pocket_radius(pitch)
    candidates = np.argwhere(margin >= catch_radius + WALL)
    centre = np.argwhere(mask).mean(axis=0)
    order = np.argsort(np.linalg.norm(candidates - centre, axis=1))
    for radius in (1.2, 1.0):
        socket = radius + CLEARANCE
        guides = np.argwhere(margin >= socket + WALL)
        if not len(guides):
            continue
        for anchor in candidates[order]:
            distances = np.linalg.norm(guides - anchor, axis=1) * pitch
            index = distances.argmax()
            if distances[index] >= catch_radius + socket + WALL:
                return tuple(map(int, anchor)), tuple(map(int, guides[index])), radius
    return None


def plan_part(info, region, source, heights, base_top, pitch, fit, datum, frame, keepout=None):
    mask = footprint(source & ~frame, pitch)
    locators = registration(mask, pitch, keepout)
    if locators is None:
        raise ValueError(f"No room for the catch and guide in {info['name']}")
    centre = np.argwhere(mask).mean(axis=0)
    label = None
    # Prefer the nearest open rectangle. When the outline is tight, try
    # individual glyph footprints and allow the hardware to move around them.
    first = place_label(mask, info["name"], pitch, centre)
    options = (first,) if first else label_positions(mask, info["name"], pitch, centre, tight=True)
    for candidate in options:
        blocked = np.zeros_like(mask)
        blocked[candidate[0]] = candidate[1]
        if keepout is not None:
            blocked |= keepout
        alternate = registration(mask, pitch, blocked)
        if alternate:
            locators, label = alternate, candidate
            break
    magnet, guide, radius = locators
    seat = round(datum - fit.depth, 6)
    top = np.where(mask, heights - seat, np.nan)
    bottom = np.where(mask, 0.0, np.nan)
    # The support plane also covers detached fragments on the mainland.
    opening = source & ndimage.binary_dilation(mask, structure=np.ones((3, 3)),
                                              iterations=ceil(CLEARANCE / pitch) + 1)
    base_top[opening] = seat
    rows, cols = np.indices(mask.shape)
    catch = np.hypot(rows - magnet[0], cols - magnet[1]) * pitch <= pocket_radius(pitch)
    distance = np.hypot(rows - guide[0], cols - guide[1]) * pitch
    post = distance <= radius
    # Include the diagonal corners of the printed post in the socket offset.
    offset = ceil(CLEARANCE / pitch - 1e-8)
    socket = ndimage.binary_dilation(post, structure=np.ones((3, 3)), iterations=offset)
    if not np.all(mask[catch | socket]) or np.any(catch & socket):
        raise ValueError(f"Invalid registration in {info['name']}")
    base_top[catch] = seat - fit.base_pocket
    bottom[catch] = fit.plate_pocket
    base_top[post] = seat + fit.guide_height
    base_top[distance <= BORE_RADIUS] = np.nan
    bottom[socket] = fit.guide_socket
    if label is None:
        available = mask & ~(catch | socket)
        label = place_label(available, info["name"], pitch, centre, tight=True)
    side = "base"
    angle = 0
    if label:
        rect, bitmap, angle = label
        bottom[rect][bitmap] = stepped(0.4, fit.layer)
        side = "piece"
    return Part(info["code"], info["name"], region, mask, top, bottom, seat, magnet,
                guide, radius, side, float((source & ~opening & ~frame).sum() * pitch**2), angle)
