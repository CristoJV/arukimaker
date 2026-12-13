use <geometry.scad>

// A circular mating face with three spherical lobes above it.
module three_sphere_end(center_radius, side_radius, side_offset, side_z) {
    reach=max(center_radius, side_offset+side_radius, side_z+side_radius);
    assert(side_offset < side_radius, "Side spheres must overlap.");
    assert(sqrt(side_offset*side_offset+side_z*side_z)<center_radius+side_radius,
        "Side spheres must overlap the center sphere.");
    assert(side_z >= side_radius || side_offset+sqrt(max(0,side_radius*side_radius-side_z*side_z)) <= center_radius,
        "Side lobes must not protrude beyond the circular mating face.");
    slice_z(0,reach+0.05,2*reach+2) union() {
        sphere(r=center_radius);
        sphere_pair(side_radius,side_offset,side_z);
    }
}

// Slot with enlarged circular ends. Length includes both ends.
module dogbone_slot(length,width,end_diameter) {
    assert(length>=end_diameter && end_diameter>=width);
    union() {
        square([width,length-end_diameter],center=true);
        for(s=[-1,1]) translate([0,s*(length-end_diameter)/2]) circle(d=end_diameter);
    }
}

// Round opening with tangent sides rising to a self-supporting point.
module teardrop(diameter, slope = 1.2) {
    radius = diameter / 2;
    hull() {
        circle(r = radius);
        polygon([
            [-radius / 2, 0],
            [radius / 2, 0],
            [0, radius * sqrt(1 + slope * slope)]
        ]);
    }
}
