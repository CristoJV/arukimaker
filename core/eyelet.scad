// Eyelet in the XY plane. The mounting base extends towards +X.
module reinforced_eyelet(hole_diameter=9, wall=3, thickness=6,
                         base_offset=8, base_half_span=6) {
    linear_extrude(height=thickness,center=true) difference() {
        hull() {
            circle(d=hole_diameter+2*wall);
            for(s=[-1,1]) translate([base_offset,s*base_half_span]) circle(r=wall+1);
        }
        circle(d=hole_diameter);
    }
}
