/*
 * Cylindrical dog bag dispenser.
 * All dimensions are in millimeters.
 */

use <parts/body.scad>
use <parts/cap.scad>
use <parts/carabiner.scad>

/* [Part Selection] */

part = "print"; // [print,body,cap,carabiner,assembled,exploded]

/* [Bag Roll] */

roll_diameter = 20;
roll_length = 60;

// Clearance on each side and across both ends of the roll.
roll_radial_clearance = 0.4;
roll_axial_clearance = 1.2;
bottom_thickness = 2.2;

/* [Screw Cap] */

thread_pitch = 3;
thread_length = 7.5;
thread_depth = 0.85;
thread_clearance = 0.35;
neck_wall = 1.6;
cap_wall = 2;
cap_top = 2.6;

/* [Dispensing Slot] */

slot_length = 28;
slot_width = 6;
slot_end = 9;

/* [Attachment Eyelet] */

eyelet_hole = 8;
eyelet_wall = 2.4;
eyelet_thickness = 4.4;

/* [S Hook] */

hook_rx = 8.5;
hook_ry = 9;
hook_width = 3.8;
hook_thickness = 4.2;
hook_tip = 5.8;

// The upper mouth is wider for clipping onto a leash.
hook_upper_angle = 175;
hook_lower_angle = 185;

/* [Print Layout] */

spacing = 10;

/* [Hidden] */

$fn = 72;
eps = 0.04;
thread_segments = 64;
thread_steps = 24;
thread_end_clearance = 0.25;

roll_radius = roll_diameter / 2 + roll_radial_clearance;
thread_diameter = 2 * (roll_radius + neck_wall + thread_depth);
outer_radius = thread_diameter / 2 + thread_clearance + cap_wall;
body_length = bottom_thickness + roll_length + roll_axial_clearance - thread_end_clearance;
cap_seat = body_length - thread_length;
cap_cavity = thread_length + thread_end_clearance;
cap_height = cap_cavity + cap_top;
eyelet_center = cap_height + eyelet_hole / 2 + 0.8;

assert(thread_length >= 2 * thread_pitch, "The neck needs at least two turns of thread.");
assert(thread_depth <= 0.32 * thread_pitch, "Increase the thread pitch for printable flanks.");
assert(thread_clearance > 0 && cap_wall > 0.7,
    "Leave clearance for the thread and material around the cap grip.");
assert(hook_tip < eyelet_hole, "The hook tips must pass through the eyelet.");

module body() {
    dispenser_body(body_length, roll_radius, outer_radius, bottom_thickness,
        thread_diameter, thread_pitch, thread_depth, thread_length,
        thread_segments, thread_steps, eps, slot_length, slot_width, slot_end);
}

module cap() {
    dispenser_cap(outer_radius, cap_height, cap_cavity, thread_diameter,
        thread_pitch, thread_depth, thread_clearance, thread_segments, thread_steps,
        eps, eyelet_center, eyelet_hole, eyelet_wall, eyelet_thickness);
}

module clip() {
    dispenser_clip(hook_rx, hook_ry, hook_width, hook_thickness, hook_tip,
        hook_upper_angle, hook_lower_angle);
}

// The bottle stands on its base. The cap rests on its open rim with support under the roof.
module print_layout() {
    hook_half_width = hook_rx + max(hook_width, hook_tip) / 2;
    body();
    translate([2 * outer_radius + spacing, 0, 0]) cap();
    translate([-outer_radius - hook_half_width - spacing, 0, 0]) clip();
}

module assembled(explosion = 0) {
    color("ivory") body();
    color("gainsboro")
        translate([0, 0, cap_seat + explosion]) cap();
    color("dimgray")
        translate([-hook_thickness / 2, 0, cap_seat + explosion + eyelet_center + 2 * hook_ry])
            rotate([90, 0, 90])
                clip();
}

if (part == "print")
    print_layout();
else if (part == "body")
    body();
else if (part == "cap")
    cap();
else if (part == "carabiner")
    clip();
else if (part == "assembled")
    assembled();
else if (part == "exploded")
    assembled(explosion = 15);
