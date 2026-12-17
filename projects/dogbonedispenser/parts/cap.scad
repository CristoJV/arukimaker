use <../../../core/fasteners.scad>

module cap_eyelet(center, hole, diameter, base_width, thickness, roof, overlap) {
    translate([0, 0, center])
        rotate([90, 0, 0])
            linear_extrude(height = thickness, center = true)
                difference() {
                    hull() {
                        circle(d = diameter);
                        translate([-base_width / 2, roof - center - overlap])
                            square([base_width, overlap]);
                    }
                    circle(d = hole);
                }
}

// The open rim is at Z=0, sharing the phase of the thread on the neck.
module dispenser_cap(outer, height, cavity, thread_diameter, pitch,
                     thread_depth, clearance, segments, steps, overlap,
                     eyelet_center, eyelet_hole, eyelet_diameter, eyelet_base_width, eyelet_thickness) {
    female_diameter = trapezoidal_thread_outer_diameter(thread_diameter, clearance);
    crest = female_diameter / 2;
    lip_bevel = 0.3;
    top_bevel = 0.5;
    grip_radius = 1.4;
    grip_depth = 0.35;

    union() {
        difference() {
            rotate_extrude()
                polygon([[0, 0], [outer - lip_bevel, 0], [outer, lip_bevel],
                    [outer, height - top_bevel], [outer - top_bevel, height], [0, height]]);

            translate([0, 0, -overlap]) {
                trapezoidal_screw_shaft(female_diameter, pitch, thread_depth,
                    cavity + overlap, tip_length = 0, segments = segments, steps_per_turn = steps);
                cylinder(r1 = crest + 0.4, r2 = crest - thread_depth, h = 1.15);
            }

            // Shallow flutes leave the cap flush with the body.
            for (angle = [0 : 30 : 330])
                rotate([0, 0, angle])
                    translate([outer + grip_radius - grip_depth, 0, 1.2])
                        cylinder(r = grip_radius, h = height, $fn = 24);
        }
        cap_eyelet(eyelet_center, eyelet_hole, eyelet_diameter, eyelet_base_width,
            eyelet_thickness, height, overlap);
    }
}
