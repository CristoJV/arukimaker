// Parametric acoustic core for an Aztec-style skull whistle. Dimensions are in mm.
// In the assembled views the bell opens at Z = 0. The join plane is Y = 0.

/* [Output] */

// Export the air volume itself or the whistle body with that volume subtracted.
model = "inverse"; // [solid_core,inverse]

// Print the solid core cut-side down, or export the whole air volume.
solid_core_layout = "split_pair"; // [split_pair,half_a,half_b,assembled]

// Placement of the inverse body.
inverse_layout = "split_pair"; // [split_pair,half_a,half_b,assembled]

/* [A - Blowing duct] */

// Straight length along the inclined inlet axis.
inlet_length = 64; // [12:0.5:90]
inlet_diameter = 6.5; // [5:0.1:10]

// Downward angle relative to the horizontal axis of chamber B.
inlet_angle = 45; // [25:1:55]
taper_length = 3; // [1:0.1:8]
jet_diameter = 2.4; // [1.4:0.1:3.5]

// The throat extends as needed to span the angled cut.
minimum_jet_length = 2.2; // [1:0.1:6]

/* [B - Counterpressure chamber] */

// Internal diameter at the broad end of the dome.
counterpressure_diameter = 14; // [10:0.5:22]

// Internal depth along X. Half the diameter produces a hemisphere.
counterpressure_depth = 8.5; // [3:0.5:15]
counterpressure_mouth_diameter = 4.5; // [3.6:0.1:8]
counterpressure_lip_thickness = 1.2; // [0.8:0.1:3]

/* [C - Collision chamber] */

// Axial distance between the jet exit and the mouth of chamber B.
collision_gap = 1.6; // [0.6:0.1:3.5]

// Vertical offset of the jet at the mouth of chamber B.
jet_aim_offset = 0.3; // [-1:0.05:1]

// The cavity grows as needed to clear both mouths.
minimum_collision_diameter = 8; // [5:0.5:16]

/* [D - Outlet bell] */

// Width across Y where the bell joins C, limited by the available opening.
bell_throat_width = 5.6; // [3:0.1:12]

// Vertical drop from the junction with C to the base, with clearance for the dome.
minimum_bell_length = 7.6; // [4:0.1:20]

// Outlet dimensions in X and Y at the flat base.
bell_exit_length = 9; // [5:0.5:18]
bell_exit_width = 12; // [8:0.5:18]

/* [Outlet shaping] */

// Select the forward outlet with two waists or one of the return-flow profiles.
outlet_profile = "rounded_pharynx"; // [rounded_pharynx,pharynx,plain]

// Center of the forward outlet measured from the jet exit plane along X.
forward_exit_x = 14; // [8:0.5:22]

// Diameter of the short constriction before the final flare.
pharynx_neck_diameter = 5.4; // [3:0.1:12]

// Centerline length from the primary throat to the forward outlet.
// The return-flow profiles use this as a vertical length.
pharynx_flare_length = 29; // [12:0.5:45]

// Depth of the rounded bulge on the forward wall of the flared passage.
secondary_waist_depth = 0.75; // [0:0.05:1.2]

/* [Body] */

// Minimum straight-line distance between the inlet and outlet centers.
minimum_port_spacing = 100; // [50:1:160]
wall_thickness = 2.6; // [2:0.2:5]

/* [Hidden] */

$fn = 72;
eps = 0.02;
mouthpiece_corner_radius = 1.5;
inlet_rim_radius = 0.4;
jet_rim_radius = 0.16;
chamber_lip_radius = min(0.25, counterpressure_lip_thickness / 4);
dome_rim_radius = min(0.4, counterpressure_depth / 4, counterpressure_diameter / 8);
collision_rim_radius = min(0.24, collision_gap / 4);
outlet_rim_radius = min(0.65, 0.08 * bell_exit_length, 0.08 * bell_exit_width);
forward_outlet = outlet_profile == "rounded_pharynx";

jet_radius = jet_diameter / 2;
jet_length = max(minimum_jet_length, jet_radius * tan(inlet_angle) + eps);
total_inlet_length = inlet_length + taper_length + jet_length;
jet_height = collision_gap * tan(inlet_angle) + jet_aim_offset;
mouthpiece_radius = inlet_diameter / 2 + wall_thickness;
inlet_center_x = -total_inlet_length * cos(inlet_angle);
inlet_center_z = jet_height + total_inlet_length * sin(inlet_angle);

chamber_mouth_x = collision_gap;
chamber_center_x = chamber_mouth_x + counterpressure_lip_thickness;
chamber_radius = counterpressure_diameter / 2;
collision_radius = max(
    minimum_collision_diameter / 2,
    counterpressure_mouth_diameter / 2 + eps
        + (forward_outlet ? chamber_lip_radius + collision_rim_radius : 0),
    abs(jet_height) + jet_radius / cos(inlet_angle) + 0.35,
    forward_outlet ? abs(jet_height) + (jet_radius + jet_rim_radius) / cos(inlet_angle)
        + collision_rim_radius + 0.05 : 0
);

bell_start_z = -collision_radius / 2;
bell_center_x = forward_outlet ? forward_exit_x : chamber_mouth_x - bell_exit_length / 2;
bell_left_x = bell_center_x - bell_exit_length / 2;
port_offset_x = inlet_center_x - bell_center_x;
neck_length = 3;
neck_approach_length = 4;
neck_diameter = min(pharynx_neck_diameter, 0.64 * bell_exit_length, 0.64 * bell_exit_width);
throat_width = min(bell_throat_width, 1.4 * collision_radius, bell_exit_width);

takeoff_x = collision_gap / 2;
drop_x = min(takeoff_x, chamber_center_x - wall_thickness - collision_gap / 2);
dome_clearance_z = min(-chamber_radius - wall_thickness, bell_start_z - 2);
neck_blend_drop = 1.8;
forward_neck_z = dome_clearance_z - neck_blend_drop;
forward_run = forward_exit_x - drop_x;
outlet_steps = 56;
outlet_sides = 32;
bend_start = 0.12;
bend_span = 0.72;
secondary_waist_distance = 11;
secondary_waist_half_length = 3.25;

function unit(t) = min(1, max(0, t));
function ease(t) = let(u = unit(t)) u * u * u * (10 - 15 * u + 6 * u * u);
function blend(a, b, t) = a + (b - a) * t;
function rim(depth, radius) =
    let(run = max(0, radius - depth))
    radius - sqrt(max(0, radius * radius - run * run));
function bend_fraction(t) = ease((t - bend_start) / bend_span);
function bend_slope(t, drop) =
    let(u = unit((t - bend_start) / bend_span))
    30 * u * u * (1 - u) * (1 - u) * forward_run / (bend_span * drop);

function flare_path_length(drop, end = 1, i = 1) =
    i > outlet_steps ? 0 :
    let(step = end / outlet_steps,
        dx = forward_run * (bend_fraction(i * step) - bend_fraction((i - 1) * step)))
    norm([dx, drop * step]) + flare_path_length(drop, end, i + 1);

function drop_for_flare_length(low, high, steps = 14) =
    steps == 0 ? high :
    let(mid = (low + high) / 2)
    flare_path_length(mid) < pharynx_flare_length
        ? drop_for_flare_length(mid, high, steps - 1)
        : drop_for_flare_length(low, mid, steps - 1);

half_width = max(chamber_radius, inlet_diameter / 2, collision_radius, bell_exit_width / 2)
    + wall_thickness;
body_top_z = max(chamber_radius, inlet_diameter / 2, collision_radius) + wall_thickness;
port_spacing_z = inlet_center_z
    - sqrt(max(0, minimum_port_spacing * minimum_port_spacing - port_offset_x * port_offset_x));
required_base_z = forward_outlet
    ? forward_neck_z - max(8, drop_for_flare_length(0, pharynx_flare_length))
    : bell_start_z - pharynx_flare_length - neck_length - neck_approach_length - 2;
base_z = min(-body_top_z, bell_start_z - minimum_bell_length, port_spacing_z, required_base_z);
neck_z = base_z + pharynx_flare_length;
flare_drop = forward_neck_z - base_z;

// Each outlet section gives its center X, height Z, two half-widths and box blend.
function drop_section(t) =
    let(z = blend(bell_start_z + eps, forward_neck_z, t),
        // Complete the setback inside C's opening to clear the dome below it.
        setback = ease((bell_start_z - z) / (3 * collision_radius / 8)),
        clearance_blend = ease((dome_clearance_z - z) / neck_blend_drop),
        wide_y = max(throat_width / 2, 0.44 * bell_exit_width),
        drop_y = blend(throat_width / 2, wide_y, ease(t)))
    [blend(takeoff_x, drop_x, setback), z,
        blend(collision_gap / 2, neck_diameter / 2, clearance_blend),
        blend(drop_y, neck_diameter / 2, clearance_blend), 1 - clearance_blend];

function flare_section(t) =
    let(s = flare_path_length(flare_drop, t),
        flare = ease((s - neck_length) / 7),
        opening = ease((t - 0.62) / 0.38),
        bulge_t = abs(s - secondary_waist_distance) / secondary_waist_half_length,
        inset = secondary_waist_depth * (1 - ease(bulge_t)),
        slope = bend_slope(t, flare_drop),
        stretch = sqrt(1 + slope * slope),
        mouth_roll = rim(flare_drop * (1 - t), outlet_rim_radius),
        rx = blend(blend(neck_diameter / 2, 0.41 * bell_exit_length, flare),
            bell_exit_length / 2 - outlet_rim_radius, opening) + mouth_roll,
        ry = blend(blend(neck_diameter / 2, 0.42 * bell_exit_width, flare),
            bell_exit_width / 2 - outlet_rim_radius, opening) + mouth_roll)
    // Stretch the horizontal section to account for the local bend angle.
    [drop_x + forward_run * bend_fraction(t) - inset * stretch / 2,
        blend(forward_neck_z, base_z, t), (rx - inset / 2) * stretch, ry, opening];

forward_sections = concat(
    [for (i = [0:16]) drop_section(i / 16)],
    [for (i = [1:outlet_steps]) flare_section(1 - pow(1 - i / outlet_steps, 1.25))],
    [[forward_exit_x, base_z - eps, bell_exit_length / 2, bell_exit_width / 2, 1]]
);
outlet_left_x = forward_outlet ? min([for (section = forward_sections) section[0] - section[2]]) : bell_left_x;
outlet_right_x = forward_outlet ? max([for (section = forward_sections) section[0] + section[2]])
    : chamber_mouth_x;
block_left_x = min(outlet_left_x, -mouthpiece_radius * sin(inlet_angle)) - wall_thickness;
block_right_x = max(chamber_center_x + counterpressure_depth, outlet_right_x) + wall_thickness;

min_x = min(block_left_x, inlet_center_x - mouthpiece_radius * sin(inlet_angle));
max_x = max(block_right_x, mouthpiece_radius * sin(inlet_angle));
max_z = max(body_top_z, inlet_center_z + mouthpiece_radius * cos(inlet_angle));
height = max_z - base_z;
clip_span = max_x - min_x + height + 2 * half_width;
layout = model == "solid_core" ? solid_core_layout : inverse_layout;

module cylinder_x(x, length, diameter) {
    translate([x, 0, 0])
        rotate([0, 90, 0])
            cylinder(h = length, d = diameter);
}

module inlet_axis() {
    translate([0, 0, jet_height])
        rotate([0, 90 + inlet_angle, 0])
            children();
}

module revolved_x(x, profile) {
    translate([x, 0, 0])
        rotate([0, 90, 0])
            rotate_extrude()
                polygon(profile);
}

module smooth_inlet(cut_extension) {
    start = -total_inlet_length;
    inlet_radius = inlet_diameter / 2;
    rotate_extrude()
        polygon(concat(
            [[0, start - eps], [inlet_radius + inlet_rim_radius, start - eps]],
            [for (i = [0:12])
                let(depth = inlet_rim_radius * i / 12)
                [inlet_radius + rim(depth, inlet_rim_radius), start + depth]],
            [for (i = [0:24])
                [blend(inlet_radius, jet_radius, ease(i / 24)),
                    -jet_length - taper_length * (1 - i / 24)]],
            [[jet_radius, cut_extension], [0, cut_extension]]
        ));
}

module rounded_jet_exit() {
    // The affine transform follows the inclined throat through the X cut plane.
    // Start the roll inside the throat to keep its overlapping facets distinct.
    roll_start_radius = jet_radius - eps / 4;
    multmatrix([
        [0, 0, 1, 0],
        [0, 1, 0, 0],
        [1 / cos(inlet_angle), 0, -tan(inlet_angle), jet_height],
        [0, 0, 0, 1]
    ])
        rotate_extrude()
            polygon(concat(
                [[0, -jet_rim_radius - eps], [roll_start_radius, -jet_rim_radius - eps]],
                [for (i = [0:12])
                    let(depth = jet_rim_radius * (1 - i / 12))
                    [roll_start_radius + rim(depth, jet_rim_radius), -depth]],
                [[roll_start_radius + jet_rim_radius, eps], [0, eps]]
            ));
}

module blowing_duct() {
    // Trim the tilted throat at the collision face to keep the specified X gap.
    cut_extension = (jet_radius * sin(inlet_angle) + 2 * eps) / cos(inlet_angle);
    intersection() {
        inlet_axis() {
            if (forward_outlet) {
                smooth_inlet(cut_extension);
            } else {
                translate([0, 0, -total_inlet_length - eps])
                    cylinder(h = inlet_length + 2 * eps, d = inlet_diameter);
                translate([0, 0, -jet_length - taper_length])
                    cylinder(h = taper_length, d1 = inlet_diameter, d2 = jet_diameter);
                translate([0, 0, -jet_length - eps])
                    cylinder(h = jet_length + cut_extension + eps, d = jet_diameter);
            }
        }
        translate([min_x - eps, -half_width - eps, base_z - eps])
            cube([-min_x + 2 * eps, 2 * half_width + 2 * eps, height + 2 * eps]);
    }
    if (forward_outlet)
        rounded_jet_exit();
}

module rounded_counterpressure_chamber() {
    mouth_radius = counterpressure_mouth_diameter / 2;
    lip = counterpressure_lip_thickness;
    revolved_x(chamber_mouth_x, concat(
        [[0, -eps], [mouth_radius + chamber_lip_radius, -eps]],
        [for (i = [0:32])
            let(x = lip * i / 32)
            [mouth_radius + rim(x, chamber_lip_radius) + rim(lip - x, chamber_lip_radius), x]],
        [[mouth_radius + chamber_lip_radius, lip + eps], [0, lip + eps]]
    ));
    revolved_x(chamber_center_x, concat(
        [[0, 0]],
        [for (i = [0:39])
            let(angle = i * 90 / 40, x = counterpressure_depth * sin(angle))
            [chamber_radius * cos(angle) - rim(x, dome_rim_radius), x]],
        [[0, counterpressure_depth]]
    ));
}

module counterpressure_chamber() {
    if (forward_outlet) {
        rounded_counterpressure_chamber();
    } else {
        cylinder_x(chamber_mouth_x - eps, counterpressure_lip_thickness + 2 * eps,
            counterpressure_mouth_diameter);
        intersection() {
            translate([chamber_center_x, 0, 0])
                scale([counterpressure_depth / chamber_radius, 1, 1])
                    sphere(d = counterpressure_diameter);
            translate([chamber_center_x, -chamber_radius, -chamber_radius])
                cube([counterpressure_depth + eps, counterpressure_diameter, counterpressure_diameter]);
        }
    }
}

module collision_chamber() {
    if (forward_outlet) {
        revolved_x(0, concat(
            [[0, 0]],
            [for (i = [0:24])
                let(x = collision_gap * i / 24)
                [collision_radius - rim(x, collision_rim_radius)
                    - rim(collision_gap - x, collision_rim_radius), x]],
            [[0, collision_gap]]
        ));
    } else {
        cylinder_x(0, collision_gap, 2 * collision_radius);
    }
}

module bell_start() {
    translate([0, -throat_width / 2, bell_start_z])
        cube([collision_gap, throat_width, eps]);
}

module bell_exit() {
    translate([bell_left_x, -bell_exit_width / 2, base_z - eps])
        cube([bell_exit_length, bell_exit_width, eps]);
}

module pharynx_chamber_face() {
    translate([bell_center_x - 0.36 * bell_exit_length, -0.36 * bell_exit_width,
            neck_z + neck_length + neck_approach_length])
        cube([0.72 * bell_exit_length, 0.72 * bell_exit_width, eps]);
}

function outlet_vertex(section, angle) =
    let(x = cos(angle), y = sin(angle),
        exponent = blend(2, 4.6, section[4]),
        profile_scale = pow(pow(abs(x), exponent) + pow(abs(y), exponent), -1 / exponent))
    [section[0] + section[2] * x * profile_scale, section[3] * y * profile_scale, section[1]];

module rounded_outlet() {
    last_ring = len(forward_sections) - 1;
    points = [for (section = forward_sections, j = [0:outlet_sides - 1])
        outlet_vertex(section, 360 * j / outlet_sides)];
    faces = concat(
        [[for (j = [outlet_sides - 1:-1:0]) j]],
        [for (i = [0:last_ring - 1], j = [0:outlet_sides - 1])
            let(a = i * outlet_sides + j,
                b = i * outlet_sides + (j + 1) % outlet_sides,
                c = b + outlet_sides, d = a + outlet_sides)
            each [[a, b, c], [a, c, d]]],
        [[for (j = [0:outlet_sides - 1]) last_ring * outlet_sides + j]]
    );
    polyhedron(points, faces, convexity = 6);
}

module outlet_bell() {
    if (forward_outlet) {
        rounded_outlet();
    } else if (outlet_profile == "pharynx") {
        hull() {
            bell_start();
            pharynx_chamber_face();
        }
        hull() {
            pharynx_chamber_face();
            translate([bell_center_x, 0, neck_z + neck_length])
                cylinder(h = eps, d = neck_diameter);
        }
        translate([bell_center_x, 0, neck_z])
            cylinder(h = neck_length + eps, d = neck_diameter);
        hull() {
            translate([bell_center_x, 0, neck_z])
                cylinder(h = eps, d = neck_diameter);
            bell_exit();
        }
    } else {
        hull() {
            bell_start();
            bell_exit();
        }
    }
}

module air_path() {
    blowing_duct();
    counterpressure_chamber();
    collision_chamber();
    outlet_bell();
}

module outer_body() {
    intersection() {
        translate([block_left_x, -half_width, base_z])
            cube([block_right_x - block_left_x, 2 * half_width, body_top_z - base_z]);
        // Keep a short inlet exposed even when a wider outlet pushes the block back.
        inlet_axis()
            translate([-clip_span, -clip_span, -total_inlet_length])
                cube([2 * clip_span, 2 * clip_span, clip_span + total_inlet_length]);
    }
    inlet_axis()
        translate([0, 0, -total_inlet_length])
            linear_extrude(height = total_inlet_length)
                offset(r = mouthpiece_corner_radius)
                    square([2 * (mouthpiece_radius - mouthpiece_corner_radius),
                            2 * (half_width - mouthpiece_corner_radius)], center = true);
}

module inverse_body() {
    difference() {
        outer_body();
        air_path();
    }
}

module selected_model() {
    if (model == "solid_core") {
        intersection() {
            outer_body();
            air_path();
        }
    } else {
        inverse_body();
    }
}

module print_half(side) {
    // The solid core rests on the cut. The inverse opens upward from its outer face.
    rotation_sign = model == "solid_core" ? side : -side;
    bed_offset = model == "solid_core" ? 0 : half_width;
    translate([-min_x, rotation_sign > 0 ? max_z : -base_z, bed_offset])
        rotate([90 * rotation_sign, 0, 0])
            intersection() {
                selected_model();
                translate([min_x - eps, side > 0 ? 0 : -half_width - eps, base_z - eps])
                    cube([max_x - min_x + 2 * eps, half_width + eps, height + 2 * eps]);
            }
}

assert(model == "solid_core" || model == "inverse", "Choose solid_core or inverse.");
assert(forward_outlet || outlet_profile == "pharynx" || outlet_profile == "plain",
    "Choose rounded_pharynx, pharynx or plain.");
assert(inlet_angle > 0 && inlet_angle < 90, "The inlet must descend at an acute angle.");
assert(jet_diameter > 0 && jet_diameter < min(inlet_diameter, counterpressure_mouth_diameter),
    "The jet must be narrower than the inlet and the counterpressure mouth.");
assert(counterpressure_mouth_diameter < counterpressure_diameter && counterpressure_depth > 0
    && counterpressure_lip_thickness > eps, "The counterpressure chamber needs a dome and a lip.");
assert(collision_gap > eps && bell_exit_length >= collision_gap,
    "The collision gap must be positive and fit within the outlet length.");
assert(throat_width > 0 && minimum_bell_length > 0, "The outlet needs a positive width and length.");
assert(minimum_port_spacing > 0 && pharynx_flare_length > eps && neck_diameter > 0,
    "The port spacing, flare length and constriction diameter must be positive.");
assert(!forward_outlet || (forward_run > 0 && secondary_waist_depth >= 0
    && secondary_waist_depth < neck_diameter), "The forward bend and secondary waist must leave the passage open.");

if (layout == "split_pair") {
    print_half(-1);
    translate([0, height + 5, 0])
        print_half(1);
} else if (layout == "half_a") {
    print_half(-1);
} else if (layout == "half_b") {
    print_half(1);
} else {
    assert(layout == "assembled", "Choose a layout from the Customizer.");
    translate([-min_x, 0, -base_z])
        selected_model();
}
