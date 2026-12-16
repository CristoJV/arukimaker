/* [Pivot] */

pivot_diameter = 5;
pivot_projection = 10;
pivot_engagement = 7;
pivot_clearance = 0.35; // [0:0.05:0.8]

/* [Pusher] */

wire_diameter = 1.5;
pusher_pin_diameter = 5;
pusher_pin_length = 30;
pusher_socket_clearance = 0.25; // [0:0.05:0.8]
bending_clearance = 0.20; // [0:0.05:0.6]
pusher_tip_clearance = 0.25; // [0.1:0.05:0.6]

/* [M4 cap screw and nut] */

retaining_screw_length = 12;
m4_access_diameter = 4.5;
nut_across_flats = 7;
nut_thickness = 3.2;
nut_clearance = 0.25; // [0:0.05:0.8]

/* [Handle] */

handle_length = 120;
grip_width = 30;

/* [Preview] */

view = "Lever"; // [Lever,Hardware]

/* [Hidden] */

$fn = 48;
epsilon = 0.02;
head_height = 16;
neck_height = 17;
pivot_socket_radius = (pivot_diameter+pivot_clearance)/2;
pusher_socket_radius = (pusher_pin_diameter+pusher_socket_clearance)/2;
pusher_offset = (pivot_diameter+pusher_pin_diameter)/2 + wire_diameter + bending_clearance;
lever_standoff = pivot_projection - pivot_engagement;
pusher_projection = lever_standoff - pusher_tip_clearance;
pusher_engagement = pusher_pin_length - pusher_projection;
// Long pins pass through the head. Shorter pins can seat against a blind socket.
pusher_socket_depth = pusher_engagement <= head_height-2 ? pusher_engagement : neck_height+epsilon;
m4_axis_height = 8;
m4_head_diameter = 7;
m4_head_height = 4;
nut_slot_width = nut_across_flats + nut_clearance;
nut_slot_depth = nut_thickness + nut_clearance;
nut_center_y = pusher_socket_radius + 3 + nut_slot_depth/2;
retaining_screw_tip_y = pusher_pin_diameter/2;
head_recess_start = retaining_screw_tip_y + retaining_screw_length - pusher_socket_clearance/2 - 0.75;
head_radius = max(7.5, pivot_socket_radius+4, pusher_socket_radius+4);
nut_boss_radius = max(7, nut_slot_width/2+3.3, nut_slot_depth/2+3.3);
screw_access_end = max(nut_center_y+nut_boss_radius+2, head_recess_start+epsilon);
neck_radius = 8;
palm_radius = grip_width/2;
end_radius = 0.85*palm_radius;

// Each station has a circular footprint and a rounded top edge.
module station(point, radius, height, roundover) {
    translate(point)
        rotate_extrude()
            polygon(concat(
                [[0, 0], [radius-0.65, 0], [radius, 0.65]],
                [for (a = [0:15:90])
                    [radius-roundover+roundover*cos(a), height-roundover+roundover*sin(a)]],
                [[0, height]]
            ));
}

module head() {
    hull() {
        station([0, 0], head_radius, head_height, 2);
        station([pusher_offset, 0], head_radius, head_height, 2);
        station([pusher_offset, nut_center_y+1], nut_boss_radius, head_height, 2);
        station([pusher_offset+15, 0], neck_radius, neck_height, 2.5);
    }
}

module handle() {
    stations = [
        [pusher_offset+14, 0, neck_radius, neck_height, 2.5],
        [handle_length*0.39, 0, 0.80*palm_radius, 19, 3.5],
        [handle_length*0.65, 0, palm_radius, 22, 4],
        [handle_length-end_radius, 0, end_radius, 19, 4]
    ];

    for (i = [0:len(stations)-2])
        hull()
            for (p = [stations[i], stations[i+1]])
                station([p[0], p[1]], p[2], p[3], p[4]);
}

module pin_socket(x, radius, depth) {
    translate([x, 0, -epsilon]) {
        cylinder(r=radius, h=depth+epsilon);
        cylinder(r1=radius+0.3, r2=radius, h=0.3+epsilon);
    }
}

module nut_slot() {
    half_width = nut_slot_width/2;
    shoulder = half_width/sqrt(3);
    slot_top = head_height+2-m4_axis_height;

    // The nut slides in from the top. Two vertical flats keep it from turning.
    translate([pusher_offset, nut_center_y+nut_slot_depth/2, m4_axis_height])
        rotate([90, 0, 0])
            linear_extrude(nut_slot_depth)
                polygon([[-half_width, slot_top], [-half_width, -shoulder], [0, -2*shoulder],
                    [half_width, -shoulder], [half_width, slot_top]]);
}

module retaining_screw_access() {
    translate([pusher_offset, 0, m4_axis_height])
        rotate([-90, 0, 0])
            cylinder(d=m4_access_diameter, h=screw_access_end);

    translate([pusher_offset, head_recess_start, m4_axis_height])
        rotate([-90, 0, 0])
            cylinder(d=m4_head_diameter+0.6, h=screw_access_end-head_recess_start);
}

module lever() {
    difference() {
        union() {
            head();
            handle();
        }
        pin_socket(0, pivot_socket_radius, pivot_engagement);
        pin_socket(pusher_offset, pusher_socket_radius, pusher_socket_depth);
        nut_slot();
        retaining_screw_access();
    }
}

module hardware() {
    echo(pin_center_distance=pusher_offset, lever_standoff=lever_standoff,
        pusher_projection=pusher_projection, pusher_engagement=pusher_engagement);
    %translate([0, 0, -lever_standoff])
        cylinder(d=pivot_diameter, h=pivot_projection);
    %translate([pusher_offset, 0, -pusher_projection])
        cylinder(d=pusher_pin_diameter, h=pusher_pin_length);
    %translate([pusher_offset, nut_center_y+nut_thickness/2, m4_axis_height])
        rotate([90, 0, 0])
            rotate([0, 0, 30])
                cylinder(d=2*nut_across_flats/sqrt(3), h=nut_thickness, $fn=6);
    %translate([pusher_offset, retaining_screw_tip_y, m4_axis_height])
        rotate([-90, 0, 0])
            union() {
                cylinder(d=4, h=retaining_screw_length);
                translate([0, 0, retaining_screw_length])
                    cylinder(d=m4_head_diameter, h=m4_head_height);
            }
}

assert(pivot_diameter > 0 && pusher_pin_diameter > 0 && wire_diameter > 0);
assert(pivot_clearance >= 0 && pusher_socket_clearance >= 0 && bending_clearance >= 0 &&
    nut_clearance >= 0);
assert(lever_standoff >= wire_diameter+0.5,
    "Leave enough clearance for the lever to pass over the wire.");
assert(pivot_engagement > 1 && pivot_engagement <= head_height-2,
    "The pivot needs adequate engagement and at least 2 mm of material above it.");
assert(pusher_tip_clearance > 0 && pusher_tip_clearance < wire_diameter/2,
    "The pusher pin must reach below the wire centerline and clear the plate.");
assert(m4_access_diameter >= 4 && m4_access_diameter < nut_across_flats &&
    nut_thickness > 0 && m4_axis_height-nut_slot_width/sqrt(3) >= 2 &&
    head_recess_start >= nut_center_y+nut_slot_depth/2+2,
    "Use a cap screw that reaches the pusher pin and leaves 2 mm between the head recess and the nut slot.");
assert(min(pusher_engagement, pusher_socket_depth) >= m4_axis_height+m4_access_diameter/2,
    "Use a pusher pin long enough for the retaining screw to grip.");
assert(pusher_offset-pivot_socket_radius-pusher_socket_radius >= 0.9,
    "Increase the pin center distance or reduce the socket clearances.");
assert(grip_width >= 20 && pusher_offset+15 < handle_length*0.39 &&
    handle_length*0.65 < handle_length-end_radius);

lever();
if (view == "Hardware")
    hardware();
