/*
 * Dog Bone Dispenser
 *
 * Main project configuration and assembly.
 * All dimensions are in millimeters.
 */

use <../../core/geometry.scad>
use <parts/body.scad>
use <parts/cap.scad>
use <parts/carabiner.scad>


/* [Part Selection] */

// Component to display or export.
part = "print"; // [print,body,cap,carabiner,assembled,exploded]


/* [Bag Roll] */

// Actual bag roll dimensions.
roll_diameter = 33;
roll_length = 61;

// Extra space around the roll.
roll_radial_clearance = 0.8;
roll_axial_clearance = 3;

// Dispenser wall thickness.
wall = 3.2;


/* [Bone Ends] */

// Size of the two lateral spheres.
lobe_radius = 17;

// Distance from the center to each lateral sphere.
lobe_offset = 16;

// Axial position of the lateral spheres.
lobe_z = 16.5;

// Internal cavity extension into each bone end.
body_cavity_extension = 7;
cap_cavity_extension = 7;

// Amount removed from the spherical tips for printing.
print_flattening = 0.8;


/* [Bayonet Lock] */

// Rotation required to open or close the cap.
lock_turn = 38;

// Clearance between the male and female components.
lock_clearance = 0.35;

// Male connector dimensions.
plug_depth = 9;
plug_wall = 1.5;

// Locking lug dimensions and position.
lug_depth = 1.3;
lug_position = 5.7;
lug_height = 2.5;
lug_angle = 12;

// Locking channel dimensions.
channel_height = 3.35;
channel_angle = 19;


/* [Dispensing Slot] */

// Bag outlet dimensions.
slot_length = 35;
slot_width = 7;
slot_end = 11;


/* [Attachment Eyelet] */

// Attachment hole diameter.
eyelet_hole = 9;

// Eyelet wall and extrusion thickness.
eyelet_wall = 3;
eyelet_thickness = 6;

// Distance from the body surface to the hole center.
eyelet_offset = 6.5;


/* [Carabiner] */

// Horizontal and vertical radii.
clip_rx = 12;
clip_ry = 21;

// Extrusion thickness.
clip_thickness = 5;

// Outer frame and flexible gate widths.
clip_frame = 3.8;
clip_gate = 2.5;

// Opening clearance and inward hook overlap.
clip_gap = 1.8;
clip_overlap = 2;


/* [Print Layout] */

// Distance between printable components.
spacing = 10;


/* [Hidden] */


// ============================================================
// RENDER SETTINGS
// ============================================================

$fn = 72;
eps = 0.04;


// ============================================================
// DERIVED DIMENSIONS
// ============================================================

// Internal dimensions, including the hollow connector.
roll_radius  = roll_diameter / 2 + roll_radial_clearance;
inner_radius = roll_radius + plug_wall + lock_clearance;
outer_radius = inner_radius + wall;

// Shaft length, excluding the cavity extensions.
body_length = roll_length
            + roll_axial_clearance
            - body_cavity_extension
            - cap_cavity_extension;

// Maximum bone end dimensions.
end_height     = max(outer_radius, lobe_z + lobe_radius);
end_half_width = max(outer_radius, lobe_offset + lobe_radius);

// Eyelet position.
eyelet_x = -outer_radius - eyelet_offset;
eyelet_z = body_length / 2;

// Maximum body width, including the eyelet.
body_half_width = max(
    end_half_width,
    -eyelet_x + eyelet_hole / 2 + eyelet_wall
);


// ============================================================
// COMPONENTS
// ============================================================

// Dispenser body.
module body() {

    dispenser_body(

        // Main dimensions.
        body_length,
        inner_radius,
        outer_radius,

        // Bone geometry.
        lobe_radius,
        lobe_offset,
        lobe_z,
        body_cavity_extension,

        // Dispensing slot.
        slot_length,
        slot_width,
        slot_end,

        // Attachment eyelet.
        eyelet_hole,
        eyelet_wall,
        eyelet_thickness,
        eyelet_offset,

        // Female bayonet lock.
        lug_depth,
        lock_clearance,
        lug_position,
        channel_height,
        channel_angle,
        lock_turn
    );
}


// Removable cap.
module cap() {

    dispenser_cap(

        // Main dimensions.
        inner_radius,
        outer_radius,

        // Bone geometry.
        lobe_radius,
        lobe_offset,
        lobe_z,
        cap_cavity_extension,

        // Male connector.
        plug_depth,
        plug_wall,
        lock_clearance,

        // Locking lugs.
        lug_depth,
        lug_height,
        lug_angle,
        lug_position
    );
}


// G-shaped carabiner.
module clip() {

    dispenser_clip(

        // Main dimensions.
        clip_rx,
        clip_ry,
        clip_thickness,

        // Frame and gate.
        clip_frame,
        clip_gate,

        // Retaining hook.
        clip_gap,
        clip_overlap
    );
}


// ============================================================
// PRINT ORIENTATION
// ============================================================

// Flatten the lower spherical tips and place the body at Z = 0.
module print_body() {

    bottom = eps - end_height + print_flattening;

    translate([0, 0, -bottom])
        slice_z(bottom, body_length + eps)
            body();
}


// Flip the cap and flatten its spherical tips.
module print_cap() {

    top = end_height - print_flattening;

    translate([0, 0, top])
        rotate([180, 0, 0])
            slice_z(-plug_depth - eps, top)
                cap();
}


// Arrange all components separately on the print bed.
module print_layout() {

    cap_x = body_half_width
          + end_half_width
          + spacing;

    clip_x = -body_half_width
           - clip_rx
           - clip_frame / 2
           - spacing;

    print_body();

    translate([cap_x, 0, 0])
        print_cap();

    translate([clip_x, 0, 0])
        clip();
}


// ============================================================
// ASSEMBLY
// ============================================================

// Insert the cap at lock_turn degrees, then rotate back to zero.
// No secondary anti-rotation detent is included.
module assembled(explosion = 0, rotation = 0) {

    rotate([0, 90, 0]) {

        // Body.
        color("ivory")
            body();

        // Removable cap.
        color("gainsboro")
            translate([0, 0, body_length + explosion])
                rotate([0, 0, rotation])
                    cap();

        // Attachment clip.
        color("dimgray")
            translate([
                eyelet_x - clip_rx,
                0,
                eyelet_z - clip_thickness / 2
            ])
                rotate([0, 0, 180])
                    clip();
    }
}


// ============================================================
// VALIDATION
// ============================================================

// Check available space for the lock and dispensing slot.
assert(
    body_length > plug_depth + slot_length / 2,
    "Body is too short for the lock and outlet."
);

// Prevent the locking channels from breaking through the wall.
assert(
    lug_depth + lock_clearance < wall,
    "Lock channels would break through the wall."
);

// Ensure sufficient clearance around the locking lugs.
assert(
    channel_height > lug_height &&
    channel_angle > lug_angle,
    "Insufficient lug clearance."
);

// Maintain sufficient wall thickness at the lower cavity end.
assert(
    sqrt(pow(outer_radius, 2) - pow(body_cavity_extension, 2))
    - inner_radius >= 1.5,
    "Insufficient wall at the lower cavity end."
);

// Maintain sufficient wall thickness at the cap cavity end.
assert(
    sqrt(pow(outer_radius, 2) - pow(cap_cavity_extension, 2))
    - roll_radius >= 1.5,
    "Insufficient wall at the cap cavity end."
);


// ============================================================
// MAIN
// ============================================================

if (part == "print")
    print_layout();

else if (part == "body")
    print_body();

else if (part == "cap")
    print_cap();

else if (part == "carabiner")
    clip();

else if (part == "assembled")
    assembled();

else if (part == "exploded")
    assembled(explosion = 20, rotation = lock_turn);