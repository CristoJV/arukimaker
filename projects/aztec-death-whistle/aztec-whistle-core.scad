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
inlet_length = 30; // [12:0.5:60]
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
counterpressure_depth = 7; // [3:0.5:15]
counterpressure_mouth_diameter = 4.5; // [3.6:0.1:8]
counterpressure_lip_thickness = 1.2; // [0.8:0.1:3]

/* [C - Collision chamber] */

// Axial distance between the jet exit and the mouth of chamber B.
collision_gap = 1.2; // [0.6:0.1:3.5]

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

/* [Body] */

wall_thickness = 2.6; // [2:0.2:5]

/* [Hidden] */

$fn = 72;
eps = 0.02;
mouthpiece_corner_radius = 1.5;

jet_radius = jet_diameter / 2;
jet_length = max(minimum_jet_length, jet_radius * tan(inlet_angle) + eps);
total_inlet_length = inlet_length + taper_length + jet_length;
jet_height = collision_gap * tan(inlet_angle);
mouthpiece_radius = inlet_diameter / 2 + wall_thickness;

chamber_mouth_x = collision_gap;
chamber_center_x = chamber_mouth_x + counterpressure_lip_thickness;
chamber_radius = counterpressure_diameter / 2;
collision_radius = max(
    minimum_collision_diameter / 2,
    counterpressure_mouth_diameter / 2 + eps,
    jet_height + jet_radius / cos(inlet_angle) + 0.35
);

bell_start_z = -collision_radius / 2;
bell_left_x = chamber_mouth_x - bell_exit_length;
throat_width = min(bell_throat_width, 1.4 * collision_radius, bell_exit_width);

half_width = max(chamber_radius, inlet_diameter / 2, collision_radius, bell_exit_width / 2)
    + wall_thickness;
body_top_z = max(chamber_radius, inlet_diameter / 2, collision_radius) + wall_thickness;
base_z = min(-body_top_z, bell_start_z - minimum_bell_length);
block_left_x = min(bell_left_x, -mouthpiece_radius * sin(inlet_angle)) - wall_thickness;
block_right_x = chamber_center_x + counterpressure_depth + wall_thickness;

min_x = min(block_left_x, -total_inlet_length * cos(inlet_angle) - mouthpiece_radius * sin(inlet_angle));
max_x = max(block_right_x, mouthpiece_radius * sin(inlet_angle));
max_z = max(body_top_z, jet_height + total_inlet_length * sin(inlet_angle)
    + mouthpiece_radius * cos(inlet_angle));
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

module blowing_duct() {
    // Trim the tilted throat at the collision face to keep the specified X gap.
    cut_extension = (jet_radius * sin(inlet_angle) + 2 * eps) / cos(inlet_angle);
    intersection() {
        inlet_axis()
            union() {
                translate([0, 0, -total_inlet_length - eps])
                    cylinder(h = inlet_length + 2 * eps, d = inlet_diameter);
                translate([0, 0, -jet_length - taper_length])
                    cylinder(h = taper_length, d1 = inlet_diameter, d2 = jet_diameter);
                translate([0, 0, -jet_length - eps])
                    cylinder(h = jet_length + cut_extension + eps, d = jet_diameter);
            }
        translate([min_x - eps, -half_width - eps, base_z - eps])
            cube([-min_x + 2 * eps, 2 * half_width + 2 * eps, height + 2 * eps]);
    }
}

module counterpressure_chamber() {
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

module collision_chamber() {
    cylinder_x(0, collision_gap, 2 * collision_radius);
}

module outlet_bell() {
    // The outlet widens toward the inlet side and leaves the lip of B intact.
    hull() {
        translate([0, -throat_width / 2, bell_start_z])
            cube([collision_gap, throat_width, eps]);
        translate([bell_left_x, -bell_exit_width / 2, base_z - eps])
            cube([bell_exit_length, bell_exit_width, eps]);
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
assert(inlet_angle > 0 && inlet_angle < 90, "The inlet must descend at an acute angle.");
assert(jet_diameter > 0 && jet_diameter < min(inlet_diameter, counterpressure_mouth_diameter),
    "The jet must be narrower than the inlet and the counterpressure mouth.");
assert(counterpressure_mouth_diameter < counterpressure_diameter && counterpressure_depth > 0
    && counterpressure_lip_thickness > eps, "The counterpressure chamber needs a dome and a lip.");
assert(collision_gap > eps && bell_exit_length >= collision_gap,
    "The collision gap must be positive and fit within the outlet length.");
assert(throat_width > 0 && minimum_bell_length > 0, "The outlet needs a positive width and length.");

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
