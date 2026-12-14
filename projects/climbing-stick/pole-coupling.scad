use <../../core/fasteners.scad>

// Perfil de flancos anchos con transiciones redondeadas en cresta y fondo.
function rounded_tooth() = [
    [0,1], [0.11,1], [0.15,0.96], [0.19,0.84], [0.36,0.16],
    [0.40,0.04], [0.44,0], [0.56,0], [0.60,0.04], [0.64,0.16],
    [0.81,0.84], [0.85,0.96], [0.89,1], [1,1]
];

function thread_join() = 0.04;

module pole_thread(diameter, pitch, depth, length, tip=0, diameter_drop=0) {
    trapezoidal_screw_shaft(diameter, pitch, depth, length, tip_length=tip,
        segments=72, steps_per_turn=48, profile=rounded_tooth(), diameter_drop=diameter_drop);
}

// La fase en la cara de asiento se mantiene al prolongar el cortador.
// El techo cónico del alojamiento ciego reduce el tramo a puentear.
module pole_recess(diameter, pitch, depth, engagement, clearance, blind=true, taper=0) {
    overlap = thread_join();
    crest = diameter/2 + clearance;
    root = crest - depth;
    entry = 1.4;
    roof_tip = 2.5;
    roof_base = root - engagement*taper/2;
    cut_length = engagement + 2*overlap;

    translate([0, 0, -overlap]) {
        rotate([0, 0, -360*overlap/pitch])
            pole_thread(2*crest+overlap*taper, pitch, depth, cut_length,
                diameter_drop=cut_length*taper);
        cylinder(r1=crest+0.65, r2=root-entry*taper/2-0.1, h=entry+overlap, $fn=72);
    }

    if (blind)
        translate([0, 0, engagement])
            cylinder(r1=roof_base, r2=roof_tip, h=roof_base-roof_tip, $fn=72);
}

module italian_gauge(diameter, pitch, depth, engagement, clearance, taper) {
    difference() {
        cylinder(d=diameter+6, h=engagement, $fn=72);
        pole_recess(diameter, pitch, depth, engagement, clearance, blind=false, taper=taper);
    }
}
