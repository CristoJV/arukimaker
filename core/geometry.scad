// Generic 2D and 3D geometry. No project-specific settings.
module rounded_path(points, width, facets=32) {
    for (i=[0:len(points)-2]) hull() {
        translate(points[i]) circle(d=width, $fn=facets);
        translate(points[i+1]) circle(d=width, $fn=facets);
    }
}

module elliptical_arc(rx, ry, start_angle, end_angle, width, steps=80) {
    points=[for(i=[0:steps]) let(a=start_angle+(end_angle-start_angle)*i/steps)
        [rx*cos(a), ry*sin(a)]];
    rounded_path(points, width);
}

module annular_sector(r1, r2, z, height, start_angle, sweep_angle) {
    rotate([0,0,start_angle]) rotate_extrude(angle=sweep_angle, convexity=8)
        translate([r1,z]) square([r2-r1,height]);
}

module slice_z(z_min, z_max, extent=200) {
    intersection() {
        children();
        translate([-extent/2,-extent/2,z_min])
            cube([extent,extent,z_max-z_min]);
    }
}

module sphere_pair(radius, offset, z=0) {
    for(s=[-1,1]) translate([s*offset,0,z]) sphere(r=radius);
}
