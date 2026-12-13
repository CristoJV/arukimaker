use <../../../core/geometry.scad>

// The tangent loops lie flat on the bed, including the rounded tips.
module dispenser_clip(rx, ry, width, thickness, tip, upper_angle, lower_angle) {
    for (loop = [0, 1]) {
        angle = loop == 0 ? upper_angle : lower_angle;
        rotate([0, 0, 180 * loop])
            translate([0, ry, 0]) {
                linear_extrude(height = thickness)
                    elliptical_arc(rx, ry, -90, angle, width, steps = 48);
                slice_z(0, thickness / 2 + tip / 2 + 0.04)
                    translate([rx * cos(angle), ry * sin(angle), thickness / 2])
                        sphere(d = tip, $fn = 48);
            }
    }
}
