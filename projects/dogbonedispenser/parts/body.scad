use <../../../core/geometry.scad>
use <../../../core/shapes.scad>
use <../../../core/eyelet.scad>
use <../../../core/bayonet.scad>

// The project passes its dimensions explicitly; this file has no global configuration.
module dispenser_body(length, bore, outer, lobe_r, lobe_x, lobe_z,
                      cavity_extension, slot_l, slot_w, slot_end,
                      eyelet_hole, eyelet_wall, eyelet_t, eyelet_offset,
                      lug_depth, clearance, lug_position, channel_h, channel_a, turn) {
    difference() {
        union() {
            cylinder(r=outer,h=length);
            translate([0,0,0.04]) mirror([0,0,1])
                three_sphere_end(outer,lobe_r,lobe_x,lobe_z);
            translate([-outer-eyelet_offset,0,length/2]) rotate([90,0,0])
                reinforced_eyelet(eyelet_hole,eyelet_wall,eyelet_t,eyelet_offset+2);
        }
        // Open cylindrical bore extends into the lower spherical end.
        translate([0,0,-cavity_extension]) cylinder(r=bore,h=length+cavity_extension+0.1);
        // Radial bag outlet cuts only the front wall.
        translate([0,-outer-1,length/2]) rotate([-90,0,0])
            linear_extrude(height=outer-bore+4) dogbone_slot(slot_l,slot_w,slot_end);
        translate([0,0,length])
            bayonet_channels(bore,lug_depth,clearance,lug_position,channel_h,channel_a,turn);
    }
}
