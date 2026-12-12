use <../../../core/shapes.scad>
use <../../../core/bayonet.scad>

// Cap with a continuous roll passage and circular mating face at Z=0.
module dispenser_cap(bore,outer,lobe_r,lobe_x,lobe_z,cavity_extension,
                     depth,plug_wall,clearance,lug_depth,lug_height,lug_angle,lug_position) {
    difference() {
        union() {
            three_sphere_end(outer,lobe_r,lobe_x,lobe_z);
            bayonet_plug(bore,depth,plug_wall,clearance,lug_depth,lug_height,lug_angle,lug_position);
        }
        translate([0,0,-depth-0.05])
            cylinder(r=bore-clearance-plug_wall,h=depth+cavity_extension+0.05);
    }
}
