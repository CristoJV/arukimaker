use <pole-coupling.scad>

// Techo a 45° que termina en un puente de 5 mm, con 4 mm de fondo macizo.
function branch_shoulder(bore_diameter, grip_relief, insertion) =
    insertion + bore_diameter/2 + grip_relief - 2.5 + 4;

function branch_boss_face(bore_diameter, grip_relief, nut_height, nut_clearance) =
    bore_diameter/2 + grip_relief + 3 + nut_height + nut_clearance + 5;

module branch_housing(radius, seat_radius, shoulder, boss_face, boss_half_width, screw_z) {
    // Pie inclinado desde el tubo hasta el bloque de la tuerca.
    foot = radius - 5;
    block_bottom = screw_z - 10;
    ramp_start = block_bottom - (boss_face - foot);

    rotate_extrude($fn=72)
        polygon([[0,0], [radius-1,0], [radius,1], [radius,shoulder-3],
                 [seat_radius,shoulder], [0,shoulder]]);

    translate([0, boss_half_width, 0])
        rotate([90, 0, 0])
            linear_extrude(height=2*boss_half_width)
                polygon([[foot-5,ramp_start], [foot,ramp_start], [boss_face,block_bottom],
                         [boss_face,screw_z+10], [boss_face-1,screw_z+11],
                         [foot,screw_z+17], [foot-5,screw_z+17]]);
}

module branch_bore(radius, insertion) {
    rotate_extrude($fn=72)
        polygon([[0,-0.04], [radius+0.65,-0.04], [radius,1.2],
                 [radius,insertion], [2.5,insertion+radius-2.5], [0,insertion+radius-2.5]]);
}

module branch_grip(bore_r, grip_r, insertion) {
    // Dientes frente al tornillo, con rampa de entrada y flanco de retención.
    for (z = [6:6:insertion-3], angle = [122, 161, 200])
        rotate([0, 0, angle])
            rotate_extrude(angle=38, $fn=72)
                polygon([[bore_r+0.12,z], [grip_r,z+1.4], [grip_r,z+2],
                         [bore_r+0.12,z+2.55]]);
}

module m8_hardware_cut(nut_x, screw_z, boss_face, boss_half_width,
                       screw_diameter, nut_flats, nut_height, nut_clearance) {
    slot_flats = nut_flats+nut_clearance;
    slot_height = nut_height+nut_clearance;
    entry_depth = 1.2;
    entry_flare = 0.4;

    // El tornillo pasa por una sola pared. La tuerca se carga desde el costado.
    translate([0, 0, screw_z])
        rotate([0, 90, 0])
            cylinder(d=screw_diameter, h=boss_face+0.04, $fn=48);

    translate([boss_face-0.7, 0, screw_z])
        rotate([0, 90, 0])
            cylinder(d1=screw_diameter, d2=screw_diameter+1.4, h=0.74, $fn=48);

    difference() {
        union() {
            hull()
                for (y = [0, boss_half_width+0.04])
                    translate([nut_x, y, screw_z])
                        rotate([0, 90, 0])
                            rotate([0, 0, 30])
                                cylinder(d=slot_flats/cos(30), h=slot_height, $fn=6);

            // Embocadura biselada para centrar la primera punta de la tuerca.
            hull() {
                translate([nut_x, boss_half_width-entry_depth, screw_z-slot_flats/2])
                    cube([slot_height, 0.04, slot_flats]);
                translate([nut_x-entry_flare, boss_half_width, screw_z-slot_flats/2-entry_flare])
                    cube([slot_height+2*entry_flare, 0.04, slot_flats+2*entry_flare]);
            }
        }

        // Resalte detrás del bisel: sirve de apoyo inicial y retiene la tuerca.
        // Mantiene una interferencia nominal de solo 0,05 mm.
        translate([0, 0, screw_z-1.3])
            linear_extrude(height=2.6)
                polygon([[nut_x-0.1,boss_half_width-4.5],
                         [nut_x+nut_clearance+0.05,boss_half_width-3],
                         [nut_x-0.1,boss_half_width-entry_depth]]);
    }
}

module branch_adapter(bore_diameter, outer_diameter, insertion, grip_relief, screw_z,
                      screw_diameter, nut_flats, nut_height, nut_clearance,
                      collar_diameter, italian_diameter, italian_pitch,
                      italian_depth, italian_engagement, italian_taper, thread_phase=0) {
    grip_r = bore_diameter/2;
    bore_r = grip_r + grip_relief;
    outer_r = outer_diameter/2;
    shoulder = branch_shoulder(bore_diameter, grip_relief, insertion);
    overlap = thread_join();
    nut_x = bore_r + 3;
    boss_face = branch_boss_face(bore_diameter, grip_relief, nut_height, nut_clearance);
    boss_half_width = (nut_flats+nut_clearance)/(2*cos(30)) + 4;

    assert(grip_relief >= 0 && outer_r-bore_r >= 3, "Deja al menos 3 mm de pared en el tubo.");
    assert(screw_z-10 >= boss_face-outer_r+5 && screw_z+10 < insertion,
        "Deja espacio para el bloque del tornillo y su rampa.");

    difference() {
        union() {
            difference() {
                branch_housing(outer_r, collar_diameter/2, shoulder, boss_face, boss_half_width, screw_z);
                branch_bore(bore_r, insertion);
            }
            if (grip_relief > 0)
                branch_grip(bore_r, grip_r, insertion);
            translate([0, 0, shoulder-overlap])
                // Una fase positiva adelanta el ángulo final de apriete.
                rotate([0, 0, thread_phase-360*overlap/italian_pitch])
                    pole_thread(italian_diameter+overlap*italian_taper, italian_pitch, italian_depth,
                        italian_engagement+overlap, tip=1.2,
                        diameter_drop=(italian_engagement+overlap)*italian_taper);
        }
        m8_hardware_cut(nut_x, screw_z, boss_face, boss_half_width,
            screw_diameter, nut_flats, nut_height, nut_clearance);
    }
}
