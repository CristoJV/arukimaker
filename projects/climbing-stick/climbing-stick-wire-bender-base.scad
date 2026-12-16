use <main.scad>

/* [Wire fit] */

wire_diameter = 1.5;
// Extra space between the straight legs and the opposing grip pads.
mount_clearance = 0;

/* [Hidden] */

mount = long_jaw_wire_mount(wire_diameter);
wire_channel_width = mount[0];
wire_leg_inside_width = mount[1] + mount_clearance;

include <../wire-bender/wire-profile.scad>

/* [Base pins] */

pin_length = 30;
socket_depth = 20;
diametral_clearance = 0.30; // [0:0.05:0.8]
entry_chamfer = 0.45;
floor_thickness = 5;
edge_margin = 7;

/* [Wire clamp] */

clamp_screw_length = 12;
clamp_head_diameter = 12;
clamp_distance = 16;
nut_across_flats = 7;
nut_thickness = 3.2;
nut_clearance = 0.35;

/* [Bench clamp tab] */

tab_extension = 22;
tab_width = 28;
tab_thickness = 12;

/* [Preview] */

view = "Base"; // [Base,Setup,Wire,On head]

/* [Hidden] */

$fn = 48;
epsilon = 0.02;
plate_thickness = socket_depth + floor_thickness;
hole_radius = (pin_diameter + diametral_clearance)/2;
entry_radius = hole_radius + entry_chamfer;
pin_projection = pin_length - socket_depth;

m4_clearance_diameter = 4.5;
clamp_washer_thickness = 1;
guide_width = 0.85;
guide_length = 8;
guide_height = 0.60;
clamp_center = outer_tip_pin + clamp_distance*direction(lead_angle);
clamp_pad_radius = max(clamp_head_diameter/2+2, bend_radius+wire_diameter/2+guide_width+1);
nut_slot_width = nut_across_flats + nut_clearance;
nut_slot_height = nut_thickness + nut_clearance;
nut_roof = 4.5;
nut_slot_z = plate_thickness - nut_roof - nut_slot_height;
screw_hole_bottom = plate_thickness - clamp_screw_length - 1;

half_width = max([for (p = pin_centers) abs(p.x)]) + edge_margin;
rear_edge = -edge_margin;
front_edge = outer_tip_pin.y + edge_margin;
tab_center_y = (corner_pin.y + outer_tip_pin.y)/2;
corner_radius = 3;

module rounded_rectangle(low, high) {
    hull()
        for (x = [low.x+corner_radius, high.x-corner_radius],
             y = [low.y+corner_radius, high.y-corner_radius])
            translate([x, y]) circle(r=corner_radius);
}

module pin_socket() {
    entry_profile = entry_chamfer > 0
        ? [[hole_radius, socket_depth-entry_chamfer],
           [entry_radius+epsilon, socket_depth+epsilon]]
        : [[hole_radius, socket_depth+epsilon]];

    rotate_extrude()
        polygon(concat([[0, 0], [hole_radius, 0]], entry_profile,
            [[0, socket_depth+epsilon]]));
}

module at_clamp() {
    translate(clamp_center)
        rotate([0, 0, lead_angle]) children();
}

module clamp_pad() {
    at_clamp() {
        linear_extrude(plate_thickness)
            rounded_rectangle([-clamp_distance, -clamp_pad_radius], [clamp_pad_radius, clamp_pad_radius]);
        translate([-guide_length/2, -bend_radius-wire_diameter/2-0.20-guide_width, plate_thickness-epsilon])
            cube([guide_length, guide_width, guide_height+epsilon]);
    }
}

module clamp_cutouts() {
    half_slot = nut_slot_width/2;
    shoulder = half_slot/sqrt(3);

    at_clamp() {
        // Slide the nut in from the outer end of the angled pad.
        translate([0, 0, nut_slot_z])
            linear_extrude(nut_slot_height)
                polygon([[clamp_pad_radius+epsilon, -half_slot], [clamp_pad_radius+epsilon, half_slot],
                    [-shoulder, half_slot], [-2*shoulder, 0], [-shoulder, -half_slot]]);

        translate([0, 0, screw_hole_bottom])
            cylinder(d=m4_clearance_diameter, h=plate_thickness-screw_hole_bottom+epsilon);
    }
}

module base() {
    difference() {
        union() {
            linear_extrude(plate_thickness)
                rounded_rectangle([-half_width, rear_edge], [half_width, front_edge]);
            linear_extrude(tab_thickness)
                rounded_rectangle(
                    [-half_width-tab_extension, tab_center_y-tab_width/2],
                    [-half_width+2*corner_radius, tab_center_y+tab_width/2]);
            clamp_pad();
        }

        for (p = pin_centers)
            translate([p.x, p.y, floor_thickness]) pin_socket();

        clamp_cutouts();
    }
}

module setup() {
    starter_end = lead_tangent + (clamp_distance+clamp_head_diameter/2)*direction(lead_angle);
    echo(pin_projection=pin_projection, channel_width=channel_width, grip_width=grip_width,
        pin_centers=pin_centers, clamp_center=clamp_center);
    for (p = pin_centers)
        %translate([p.x, p.y, floor_thickness])
            cylinder(d=pin_diameter, h=pin_length);

    %translate([0, 0, plate_thickness+wire_diameter/2])
        formed_wire(concat([starter_end], wire_path()));

    %at_clamp() {
        bearing_z = plate_thickness+wire_diameter;
        translate([0, 0, bearing_z])
            cylinder(d=clamp_head_diameter, h=clamp_washer_thickness);
        translate([0, 0, bearing_z+clamp_washer_thickness-clamp_screw_length]) {
            cylinder(d=4, h=clamp_screw_length);
            translate([0, 0, clamp_screw_length])
                cylinder(d=7, h=4);
        }
        translate([0, 0, nut_slot_z])
            cylinder(d=2*nut_across_flats/sqrt(3), h=nut_thickness, $fn=6);
    }
}

assert(wire_diameter > guide_height && straight_leg_length > 0 &&
    tip_offset_length > 0 && straight_tip_length > 0);
assert(inner_tip_angle > 0 && inner_tip_angle < 90 &&
    tip_flare_angle > 0 && tip_flare_angle < 90);
assert(pin_diameter > 0 && pin_projection > wire_diameter && socket_depth > entry_chamfer &&
    floor_thickness > 0 && diametral_clearance >= 0 && entry_chamfer >= 0);
assert(edge_margin >= entry_radius+3 && bridge_length >= 2*entry_radius+1.5,
    "Leave room around the sockets and adjust the pin diameter or pad clearance if needed.");
for (i = [0:len(pin_centers)-2], j = [i+1:len(pin_centers)-1])
    assert(norm(pin_centers[i]-pin_centers[j]) >= 2*entry_radius+1.5,
        "Two pin sockets are too close. Adjust the wire profile to leave material between them.");
assert(nut_thickness > 0 && nut_clearance >= 0 && nut_across_flats > m4_clearance_diameter &&
    clamp_head_diameter/2 >= bend_radius + wire_diameter/2 &&
    clamp_distance >= entry_radius + clamp_head_diameter/2 + 2,
    "Keep the clamp clear of the upper pin and use a washer wide enough to grip the wire.");
assert(clamp_screw_length >= nut_roof+nut_slot_height+wire_diameter+clamp_washer_thickness &&
    screw_hole_bottom >= 2,
    "Use a screw that fully engages the captive nut and leaves at least 2 mm of material beneath it.");
assert(tab_extension >= 2*corner_radius && tab_width >= 2*corner_radius &&
    tab_thickness > 0 && tab_thickness < plate_thickness);

module wire_on_head() {
    axis = mount[3];
    if ($preview)
        color("#76a74e") climbing_stick();
    color("#4c555b")
        translate(mount[2])
            multmatrix([
                [0, -axis.y, -axis.x, 0],
                [0,  axis.x, -axis.y, 0],
                [1, 0, 0, 0],
                [0, 0, 0, 1]
            ])
                formed_wire();
}

if (view == "Wire") {
    formed_wire();
} else if (view == "On head") {
    wire_on_head();
} else {
    base();
    if (view == "Setup")
        setup();
}
