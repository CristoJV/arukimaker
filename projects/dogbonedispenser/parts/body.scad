use <../../../core/shapes.scad>
use <../../../core/fasteners.scad>

module dispensing_slot(length, width, end_diameter) {
    slope = 1.2;
    lower = -length / 2 + end_diameter / 2;
    upper = length / 2 - end_diameter / 2 * sqrt(1 + slope * slope);

    assert(end_diameter >= width && upper > lower,
        "The outlet needs room for its rounded ends.");
    translate([0, lower]) teardrop(end_diameter, slope);
    translate([0, upper]) teardrop(end_diameter, slope);
    translate([-width / 2, lower]) square([width, upper - lower]);
}

module dispenser_body(length, chamber, outer, base, thread_diameter, pitch,
                      thread_depth, thread_length, segments, steps, overlap,
                      slot_l, slot_w, slot_end) {
    seat = length - thread_length;
    slot_center = (base + seat) / 2;
    bevel = 0.45;

    assert(slot_l < seat - base, "The outlet must fit between the base and the neck.");

    difference() {
        union() {
            rotate_extrude()
                polygon([[0, 0], [outer - bevel, 0], [outer, bevel], [outer, seat], [0, seat]]);
            // Start the thread inside the shoulder so the neck is integral to the body.
            translate([0, 0, seat - overlap])
                trapezoidal_screw_shaft(thread_diameter, pitch, thread_depth,
                    thread_length + overlap, tip_length = 1.4,
                    segments = segments, steps_per_turn = steps);
        }
        translate([0, 0, base])
            cylinder(r = chamber, h = length - base + overlap);
        translate([0, 0, length - bevel])
            cylinder(r1 = chamber, r2 = chamber + bevel + overlap, h = bevel + overlap);
        translate([0, overlap, slot_center])
            rotate([90, 0, 0])
                linear_extrude(height = outer + 2 * overlap)
                    dispensing_slot(slot_l, slot_w, slot_end);
    }
}
