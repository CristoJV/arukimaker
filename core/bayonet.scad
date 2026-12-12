use <geometry.scad>

// Female channels cut into a cylindrical socket opening at Z=0.
// The male plug is inserted at turn degrees, then rotated to zero.
module bayonet_channels(bore_radius, lug_depth=1.3, clearance=0.35,
                        position=5.7, channel_height=3.35,
                        channel_angle=19, turn=38, count=2) {
    z=-position-channel_height/2;
    for(i=[0:count-1]) {
        a=i*360/count;
        annular_sector(bore_radius-0.03,bore_radius+lug_depth+clearance,
            z,channel_height,a-channel_angle/2,turn+channel_angle);
        annular_sector(bore_radius-0.03,bore_radius+lug_depth+clearance,
            z,-z+0.05,a+turn-channel_angle/2,channel_angle);
    }
}

// Male plug, extending downwards from the mating face at Z=0.
// The caller may subtract a passage through the mating component.
module bayonet_plug(bore_radius, depth=9, wall=1.5, clearance=0.35,
                    lug_depth=1.3, lug_height=2.5, lug_angle=12,
                    position=5.7, count=2, chamfer=0.7, join=0.6) {
    r=bore_radius-clearance;
    outer_lug=bore_radius+lug_depth;
    assert(depth>position+lug_height/2 && r>wall+chamfer);
    difference() {
        union() {
            translate([0,0,-depth+chamfer]) cylinder(r=r,h=depth-chamfer+join);
            translate([0,0,-depth]) cylinder(r1=r-chamfer,r2=r,h=chamfer+0.02);
            for(i=[0:count-1]) rotate([0,0,i*360/count-lug_angle/2])
                rotate_extrude(angle=lug_angle,convexity=6)
                    polygon([[r-0.4,-position-lug_height/2],
                        [outer_lug-0.6,-position-lug_height/2],
                        [outer_lug,-position-lug_height/2+0.6],
                        [outer_lug,-position+lug_height/2],
                        [r-0.4,-position+lug_height/2]]);
        }
        translate([0,0,-depth-0.03]) cylinder(r=r-wall,h=depth+join+0.06);
    }
}
