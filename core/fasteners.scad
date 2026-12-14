// Printable right-hand trapezoidal threads and hex fasteners. Dimensions in mm.
// Both parts take the same nominal (male crest) diameter.
function trapezoidal_thread_outer_diameter(diameter, radial_clearance=0) =
    diameter + 2 * radial_clearance;

// One turn has an 18% crest, an 18% root and two 32% flanks.
function _thread_tooth(angle) =
    let(t = (angle % 360) / 360)
    t < 0.09 || t > 0.91 ? 1 :
    t < 0.41 ? (0.41 - t) / 0.32 :
    t <= 0.59 ? 0 : (t - 0.59) / 0.32;

module _trapezoidal_thread(diameter, pitch, depth, length,
                          segments, steps_per_turn, tip_length=0, profile=undef, diameter_drop=0) {
    assert(diameter_drop >= 0 && diameter - diameter_drop > 2 * depth
        && depth > 0 && pitch > 0 && length > 0,
        "Invalid trapezoidal thread dimensions.");
    assert(segments >= 6 && segments == floor(segments) && steps_per_turn >= 4
        && steps_per_turn == floor(steps_per_turn), "Invalid thread resolution.");
    assert(tip_length >= 0, "Invalid thread tip length.");

    root_radius = diameter / 2 - depth;
    rings = ceil(length / pitch * steps_per_turn);
    points = [
        for (ring = [0 : rings], i = [0 : segments - 1])
            let(
                z = length * ring / rings,
                profile_angle = 360 * i / segments,
                angle = profile_angle + 360 * z / pitch,
                fade = tip_length > 0 ? min(1, (length - z) / tip_length) : 1,
                tooth = is_undef(profile)
                    ? _thread_tooth(profile_angle)
                    : lookup(profile_angle / 360, profile),
                radius = root_radius - diameter_drop * ring / (2 * rings) + depth * tooth * fade
            )
            [radius * cos(angle), radius * sin(angle), z]
    ];
    faces = concat(
        [[for (i = [0 : segments - 1]) i]],
        [
            for (ring = [0 : rings - 1], i = [0 : segments - 1])
                let(
                    bottom = ring * segments,
                    top = bottom + segments,
                    next = (i + 1) % segments
                )
                each [[bottom + i, top + i, top + next],
                      [bottom + i, top + next, bottom + next]]
        ],
        [[for (i = [segments - 1 : -1 : 0]) rings * segments + i]]
    );
    polyhedron(points=points, faces=faces, convexity=20);
}

// Cutter for a through thread from Z=0 to Z=length. Its helix starts
// at Z=-overlap. Subtract it from a nut or directly from a larger part.
module trapezoidal_thread_hole(diameter, pitch, depth, length,
                               radial_clearance=0.35, segments=80,
                               steps_per_turn=32, overlap=0.03) {
    assert(length > 0 && radial_clearance >= 0 && overlap > 0,
        "Invalid threaded hole dimensions.");
    female_diameter = trapezoidal_thread_outer_diameter(diameter, radial_clearance);
    crest_radius = female_diameter / 2;
    root_radius = crest_radius - depth;
    chamfer_height = min(1.5, length / 2);
    chamfer_radius = crest_radius + 0.9;

    translate([0, 0, -overlap]) {
        _trapezoidal_thread(female_diameter, pitch, depth, length + 2 * overlap,
            segments, steps_per_turn);
        cylinder(h=chamfer_height + overlap, r1=chamfer_radius, r2=root_radius,
            $fn=segments);
    }
    translate([0, 0, length - chamfer_height])
        cylinder(h=chamfer_height + overlap, r1=root_radius, r2=chamfer_radius,
            $fn=segments);
}

// Male thread from Z=0 to Z=length. The last tip_length mm taper to the root.
// Optional profile points give the fraction of a turn and the fraction of depth.
// diameter_drop reduces the crest and root diameters equally over the shaft length.
module trapezoidal_screw_shaft(diameter, pitch, depth, length,
                              tip_length=1.8, segments=80, steps_per_turn=32,
                              profile=undef, diameter_drop=0) {
    _trapezoidal_thread(diameter, pitch, depth, length, segments, steps_per_turn,
        tip_length, profile, diameter_drop);
}

// The head rests at Z=0. Length measures the exposed shaft above the head.
// head_width is measured across the flats. The helix starts at head_height-overlap.
module hex_screw(diameter, pitch, depth, length, head_width, head_height,
                 tip_length=1.8, segments=80, steps_per_turn=32, overlap=0.03) {
    assert(head_width > 0 && head_height > overlap && overlap > 0 && length > 0,
        "Invalid hex screw dimensions.");
    union() {
        cylinder(d=head_width / cos(30), h=head_height, $fn=6);
        translate([0, 0, head_height - overlap])
            trapezoidal_screw_shaft(diameter, pitch, depth, length + overlap,
                tip_length, segments, steps_per_turn);
    }
}

// width is the nut's outside dimension across the flats.
module hex_nut(diameter, pitch, depth, height, width, radial_clearance=0.35,
               segments=80, steps_per_turn=32, overlap=0.03) {
    assert(width > trapezoidal_thread_outer_diameter(diameter, radial_clearance) + 1.8,
        "Hex nut width must leave material around the thread entrances.");
    difference() {
        cylinder(d=width / cos(30), h=height, $fn=6);
        trapezoidal_thread_hole(diameter, pitch, depth, height,
            radial_clearance, segments, steps_per_turn, overlap);
    }
}
