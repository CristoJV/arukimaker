"""Build and validate print meshes from an existing relief grid."""

from math import ceil

import numpy as np
from scipy import ndimage

from .engraving import place_label
from .fasteners import press_pin
from .mesh import Solid, height_solid, write_stl
from .tiles import add_keys, side_joints, joint_keepout
from .parts import (Fit, plan_part, MAGNET_DIAMETER, MAGNET_THICKNESS,
                    LABEL_CLEARANCE_MM, pocket_radius, BORE_RADIUS, CLEARANCE, stepped)


def export(path, top, bottom, pitch, shoreline=None):
    """Check the closed solid, remove redundant coplanar faces and write STL."""
    mesh = height_solid(top[::-1], bottom[::-1], pitch, shoreline=shoreline)
    solid = mesh.checked()
    del mesh
    if len(solid.decompose()) != 1:
        raise ValueError(f"{path.name} contains disconnected shells")
    simplified = solid.simplify(0.0)
    if abs(simplified.volume() - solid.volume()) > solid.volume() * 0.0001:
        raise ValueError(f"Unexpected volume change in {path.name}")
    del solid
    result = simplified.to_mesh()
    output = Solid(result.vert_properties.copy(), result.tri_verts.copy())
    output.vertices[:, :2] -= output.vertices[:, :2].min(axis=0)
    temporary = path.with_suffix(".stl.tmp")
    write_stl(temporary, output)
    temporary.replace(path)
    return {
        "file": path.name,
        "triangles": len(output.faces),
        "size_mm": np.ptp(output.vertices, axis=0).astype(float).round(3).tolist(),
        "volume_cm3": round(simplified.volume() / 1000, 3),
    }


def position(part, point, pitch):
    """Coordinates measured from the front upper-left corner of the map."""
    y, x = point
    y += part.region[0].start
    x += part.region[1].start
    return [round((x + 0.5) * pitch, 3), round((y + 0.5) * pitch, 3)]


def plan(pieces, ids, heights, pitch, fit, minimum, removable, sea_level, keepout=None):
    layer = fit.layer
    regions = ndimage.find_objects(ids)
    base = heights.copy()
    mainland_ids = [i for i, piece in enumerate(pieces, 1)
                    if piece["code"] in removable and not piece["carrier"]]
    mainland = np.isin(ids, mainland_ids)
    # The base owns the entire mainland footprint, including fragments omitted
    # from the printable outline and raster gaps enclosed by provincial borders.
    inland_gaps = ndimage.binary_fill_holes(mainland) & (ids == 0)
    mainland |= inland_gaps
    base[mainland] = sea_level - fit.depth
    parts = []
    border = ceil(0.6 / pitch)
    edges = np.zeros_like(ids, dtype=bool)
    edges[:border] = edges[-border:] = True
    edges[:, :border] = edges[:, -border:] = True
    for i, info in enumerate(pieces, 1):
        if info["code"] not in removable:
            continue
        if i > len(regions) or regions[i - 1] is None:
            raise ValueError(f"Missing {info['name']} at this grid spacing")
        region = regions[i - 1]
        source = ids[region] == i
        datum = heights[region][source].min() if info["carrier"] else sea_level
        frame = edges[region] & source if info["carrier"] and fit.rim else np.zeros_like(source)
        blocked = keepout[region] if keepout is not None else None
        part = plan_part(info, region, source, heights[region], base[region], pitch, fit, datum, frame, blocked)
        if fit.rim:
            base[region][frame] = part.seat + fit.rim
            # Only exposed sea cells can receive an added coastal lip.
            # Neighboring Spanish footprints always share an open seam.
            area = tuple(slice(max(0, s.start - border), s.stop + border) for s in region)
            offset = tuple(slice(s.start - a.start, s.stop - a.start) for s, a in zip(region, area))
            outside = np.zeros_like(ids[area], dtype=bool)
            outside[offset] = source
            rim = (ndimage.binary_dilation(outside, iterations=border)
                   & (ids[area] == 0) & ~inland_gaps[area])
            base[area][rim] = np.maximum(base[area][rim], part.seat + fit.rim)
        parts.append(part)
    # Keep the requested solid thickness below the deepest magnet pocket.
    extra = max(0, ceil((minimum - np.nanmin(base)) / layer - 1e-8)) * layer
    base += extra
    bottom = np.where(np.isfinite(base), 0.0, np.nan)
    available = np.isfinite(base) & (base >= minimum + 0.4)
    if keepout is not None:
        available &= ~keepout
    for part in parts:
        # The bevel at a corner may reach into a diagonally adjacent cell.
        # Check the whole one-cell neighborhood at the mating face.
        floor = np.nan_to_num(base[part.region], nan=-1)
        raised = floor > part.seat + extra + 1e-6
        if np.any(raised & part.mask & (part.bottom < fit.guide_socket)):
            raise ValueError(f"Guide interference at {part.name}")
        floor[part.mask] = part.seat + extra
        adjacent = ndimage.maximum_filter(floor, size=3)
        if np.any(adjacent[part.mask] > part.seat + extra + 1e-6):
            raise ValueError(f"Seat interference at {part.name}")
        if part.label_side != "base":
            continue
        centre = np.array([s.start for s in part.region]) + part.guide
        label = place_label(available, part.name, pitch, centre)
        if not label:
            raise ValueError(f"No space to engrave {part.name}")
        region, bitmap, part.label_angle = label
        bottom[region][bitmap] = stepped(0.4, layer)
        available[region] = False
        part.back_label = region
    # Only the recess and hollow guide may interrupt the mainland seat.
    hardware = np.zeros_like(mainland)
    for part in parts:
        hardware[part.region] |= part.bottom > 0.4 + 1e-8
    if not np.allclose(base[mainland & ~hardware], sea_level - fit.depth + extra, atol=1e-6):
        raise ValueError("Non-flat mainland seat")
    return parts, base, bottom, extra


def sample_seat(path, part, top, pitch, extra, fit):
    """Keep the original centre spacing in a narrow strip with two round pads."""
    start = np.array([s.start for s in part.region])
    anchor = start + part.magnet
    guide = start + part.guide
    radius = ceil(3.8 / pitch)
    lower = np.maximum(0, np.minimum(anchor, guide) - radius)
    upper = np.maximum(anchor, guide) + radius + 1
    area = tuple(slice(a, b) for a, b in zip(lower, upper))
    grid = top[area] - part.seat - extra
    y, x = np.indices(grid.shape)
    points = np.stack((y + lower[0], x + lower[1]), axis=-1)
    vector = guide - anchor
    t = np.clip((points - anchor) @ vector / (vector @ vector), 0, 1)
    distance = np.linalg.norm(points - anchor - t[..., None] * vector, axis=-1) * pitch
    a = np.linalg.norm(points - anchor, axis=-1) * pitch
    b = np.linalg.norm(points - guide, axis=-1) * pitch
    strip = (distance <= 2) | (a <= 3.8) | (b <= 3.8)
    # Copy only the functional catch and locator, leaving the rest flush.
    features = (a <= pocket_radius(pitch)) | (b <= part.guide_radius)
    height = np.where(features, grid, 0) + fit.base_pocket + stepped(1.6, fit.layer)
    upper = np.where(strip, height, np.nan)
    bottom = np.where(np.isfinite(upper), 0.0, np.nan)
    return export(path, upper, bottom, pitch)


def joint_samples(output, owner, joint, pitch, depth, layer):
    """Trim the actual first joint to a pair of small test coupons."""
    row = round(joint["y_mm"] / pitch)
    col = round(joint["x_mm"] / pitch)
    half = ceil((depth + 4) / pitch)
    area = owner[row - half:row + half, col - half:col + half]
    samples = []
    for index, name in ((joint["tab_tile"] - 1, "male"), (joint["tab_tile"], "female")):
        upper = np.where(area == index, stepped(4, layer), np.nan)
        bottom = np.where(np.isfinite(upper), 0.0, np.nan)
        samples.append(export(output / f"test-joint-{name}.stl", upper, bottom, pitch))
    return samples


def build_meshes(output, pieces, relief, settings, tiles, bed_width, removable, test_codes, fit, joint_mm=0):
    pitch = settings["pitch_mm"]
    layer = settings["settings"]["layer_height_mm"]
    minimum = settings["base_mm"]
    heights = relief["height_layers"].astype(np.float64) * layer
    owner = None
    if tiles > 1 and joint_mm:
        owner, joints = side_joints(len(heights), tiles, pitch, joint_mm)
    keepout = joint_keepout(owner, pitch)
    parts, top, bottom, extra = plan(pieces, relief["piece_ids"], heights, pitch, fit,
                                     minimum, removable, settings["sea_level_mm"], keepout)
    for part in parts:
        extent = np.ptp(np.argwhere(part.mask), axis=0) + 1
        if max(extent) * pitch > bed_width + 1e-6:
            raise ValueError(f"{part.name} exceeds the tile width. Use a larger bed.")

    key = None
    if owner is None:
        key, joints = add_keys(top, bottom, tiles, pitch, layer, minimum)
    output.mkdir(parents=True, exist_ok=True)
    records = []
    print(f"Pieces  Building {len(parts)} removable parts…", flush=True)
    for part in parts:
        path = output / f"{part.code}.stl"
        shoreline = settings["sea_level_mm"] - part.seat - layer / 2
        record = export(path, part.top, part.bottom, pitch, shoreline=shoreline)
        record.update({
            "code": part.code,
            "name": part.name,
            "label": part.label_side,
            "label_angle_deg": part.label_angle,
            "label_clearance_mm": round(part.label_margin, 3) if part.label_margin is not None else None,
            "seat_mm": round(part.seat + extra, 4),
            "magnets_mm": [position(part, part.magnet, pitch)],
            "guide_diameter_mm": 2 * part.guide_radius,
            "guide_socket_mm": 2 * (part.guide_radius + CLEARANCE),
            "release_mm": position(part, part.guide, pitch),
            "omitted_fragment_area_mm2": round(part.omitted_area, 3),
        })
        if part.label_side == "base":
            row, col = part.back_label
            record["label_box_mm"] = [round(v * pitch, 3) for v in
                                      (col.start, row.start, col.stop, row.stop)]
        if owner is not None:
            row, col = (s.start + v for s, v in zip(part.region, part.guide))
            record["guide_tile"] = int(owner[row, col]) + 1
            if keepout[row, col]:
                raise ValueError(f"{part.name} guide crosses a tile joint")
        records.append(record)
    count = tiles * tiles
    print(f"Base    Building {count} {'plate' if count == 1 else 'plates'} and test parts…", flush=True)
    base = []
    width = len(top) // tiles
    bounds = ndimage.find_objects(owner + 1) if owner is not None else None
    for row in range(tiles):
        for col in range(tiles):
            area = (slice(row * width, (row + 1) * width), slice(col * width, (col + 1) * width))
            name = "base.stl" if tiles == 1 else f"base-{row + 1}-{col + 1}.stl"
            if owner is None:
                upper, lower = top[area], bottom[area]
            else:
                index = row * tiles + col
                area = bounds[index]
                mask = owner[area] == index
                upper = np.where(mask, top[area], np.nan)
                lower = np.where(mask, bottom[area], np.nan)
            tile = export(output / name, upper, lower, pitch)
            tile["origin_mm"] = [round(s.start * pitch, 3) for s in reversed(area)]
            if max(tile["size_mm"][:2]) > bed_width + 0.001:
                raise ValueError(f"{name} including tabs exceeds the available bed")
            base.append(tile)
    key_info = None
    if key is not None:
        key_info = export(output / "key.stl", key, np.where(np.isfinite(key), 0.0, np.nan), pitch)
    samples = []
    for part in parts:
        if part.code in test_codes:
            sample = sample_seat(output / f"test-seat-{part.code}.stl", part, top, pitch, extra, fit)
            samples.append(sample)
    test_joints = joint_samples(output, owner, joints[0], pitch, joint_mm, layer) if owner is not None else []
    pin = press_pin(fit, pitch)
    pin_solid = pin.checked()
    write_stl(output / "press-pin.stl", pin)
    pin_info = {
        "file": "press-pin.stl",
        "size_mm": np.ptp(pin.vertices, axis=0).astype(float).round(3).tolist(),
        "triangles": len(pin.faces),
        "volume_cm3": round(pin_solid.volume() / 1000, 5),
    }
    return {
        "pieces": records, "base": base, "key": key_info, "joints": joints,
        "test_joints": test_joints, "pin": pin_info,
        "test_seats": samples,
        "pitch_mm": pitch,
        "joint_depth_mm": joint_mm if owner is not None else 0,
        "magnets": 2 * len(parts), "pins": len(parts),
        "coast_step_mm": layer, "min_label_clearance_mm": LABEL_CLEARANCE_MM,
        "seat_depth_mm": round(fit.depth, 3), "rim_height_mm": round(fit.rim, 3),
        "release_diameter_mm": 2 * BORE_RADIUS,
        "guide_height_mm": round(fit.guide_height, 3),
        "guide_socket_depth_mm": round(fit.guide_socket, 3),
        "magnet_diameter_mm": MAGNET_DIAMETER,
        "magnet_thickness_mm": MAGNET_THICKNESS,
        "pocket_diameter_mm": round(2 * pocket_radius(pitch), 3),
        "base_pocket_mm": round(fit.base_pocket, 3),
        "piece_pocket_mm": round(fit.piece_pocket, 3),
        "added_base_mm": round(extra, 3),
        "total_height_mm": round(settings["total_height_mm"] + extra, 3),
    }
