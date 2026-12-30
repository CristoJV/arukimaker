"""Printable alternatives to the two disc magnets."""

import manifold3d as md
import numpy as np

from .mesh import Solid


def press_pin(fit, pitch):
    """Split, tapered press end below a narrower slip-fit locating end."""
    # The raster bore has a slight draft. Its usable diameter is smaller
    # than the nominal diameter at the bottom of the recess.
    diameter = 3.32 if pitch <= 0.25 else 3.62
    radius = diameter / 2
    head = 1.35
    shoulder = fit.base_pocket
    length = shoulder + fit.piece_pocket - fit.layer
    section = np.array([
        [0, 0], [radius - 0.25, 0], [radius, 0.55],
        [radius, shoulder - 0.2], [head, shoulder],
        [head, length - 0.4], [head - 0.2, length], [0, length],
    ])
    solid = md.CrossSection([section]).revolve(64)
    slot = md.Manifold.cube((diameter + 1, 0.6, shoulder - 0.2), center=True)
    solid -= slot.translate((0, 0, (shoulder - 0.2) / 2 - 0.1))
    mesh = solid.to_mesh()
    pin = Solid(mesh.vert_properties.copy(), mesh.tri_verts.copy())
    pin.vertices[:, :2] -= pin.vertices[:, :2].min(axis=0)
    return pin
