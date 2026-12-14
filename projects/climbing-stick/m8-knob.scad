// Se imprime con el alojamiento hexagonal hacia arriba.
module m8_knob(diameter, height, head_flats, recess_depth, clearance, retention) {
    radius = diameter/2;
    hex_flats = head_flats + clearance;
    recess_floor = height-recess_depth;
    entrance = 0.8;
    rim = 1.4;
    overlap = 0.04;

    assert(diameter > head_flats+12 && recess_depth > entrance+1.5 && height > recess_depth+2);
    assert(clearance >= 0 && retention >= 0);

    difference() {
        rotate_extrude($fn=96)
            polygon([[0,0], [radius-rim,0], [radius,rim],
                     [radius,height-rim], [radius-rim,height], [0,height]]);

        for (angle = [0:60:300])
            rotate([0, 0, angle])
                translate([radius+2.6, 0, -overlap])
                    cylinder(r=6.2, h=height+2*overlap, $fn=48);

        difference() {
            union() {
                translate([0, 0, recess_floor])
                    cylinder(d=hex_flats/cos(30), h=recess_depth+overlap, $fn=6);
                translate([0, 0, height-entrance])
                    cylinder(d1=hex_flats/cos(30), d2=(hex_flats+1.4)/cos(30),
                        h=entrance+overlap, $fn=6);
            }

            // Tres estrías flexibles sujetan la cabeza tras el chaflán de entrada.
            if (retention > 0)
                for (angle = [30:120:270])
                    rotate([0, 0, angle])
                        translate([hex_flats/2, 0.5, 0])
                            rotate([90, 0, 0])
                                linear_extrude(height=1)
                                    polygon([[0.2,recess_floor-overlap],
                                             [-retention,recess_floor-overlap],
                                             [-retention,height-entrance-1.1],
                                             [0.2,height-entrance+overlap]]);
        }
    }
}
