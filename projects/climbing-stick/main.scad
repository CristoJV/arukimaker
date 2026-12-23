use <pole-coupling.scad>
use <branch-adapter.scad>
use <m8-knob.scad>
use <jaw-seat.scad>

/* [Pieza] */

part = "Cabezal"; // [Cabezal,Adaptador,Pomo,Conjunto,Calibre]

/* [Cabezal y rosca italiana] */

collar_diameter = 32;

// Dimensiones de la sección Italie en FR2825653A1.
// https://patents.google.com/patent/FR2825653A1/fr
italian_diameter = 21;
italian_tip_diameter = 19;
italian_pitch = 4;
italian_depth = 1;
italian_engagement = 22;
italian_clearance = 0.35; // [0.15:0.05:0.60]

/* [Adaptador para ramas] */

// Diámetro libre en las crestas del relieve.
branch_diameter = 28;
adapter_diameter = 38;
branch_insertion = 48;
grip_relief = 0.8;
screw_offset = 27.5;
// Adelanto angular del apriete del adaptador, en grados.
adapter_thread_phase = 45; // [-180:1:180]

/* [Herraje M8] */

screw_hole_diameter = 8.6;
nut_flats = 13;
nut_height = 6.5;
// Holgura total de la tuerca cautiva entre caras y en espesor.
nut_clearance = 0.60; // [0.35:0.05:0.85]

/* [Pomo M8] */

knob_diameter = 36;
knob_height = 12;
knob_clearance = 0.30; // [0.15:0.05:0.65]
knob_retention = 0.30; // [0:0.05:0.45]

/* [Ojal] */

eye_diameter = 14.6;
eye_wall = 4.2;
eye_center = [-26, 18];

/* [Cuerpo y mordazas] */

body_thickness = 14;
edge_radius = 1; // [0:0.1:1]
spring_thickness = 8;
spring_slot_width = 2.45;
// Anchura en el arranque del fondo redondeado de los dos canales.
jaw_groove_diameter = 6;
// Anchura de la boca de los dos canales.
jaw_mouth_width = 9; // [9:0.1:10]
// Material adicional en cada cara del apoyo de la mordaza corta.
carabiner_support_extra = 1.5; // [0:0.25:2.5]
// Material adicional en cada labio del gancho largo y en su pared exterior.
wire_lip_extra = 1.2; // [0:0.2:2]
wire_back_extra = 0.8; // [0:0.2:1.6]

// Espesor del puente antes de la transición hacia la mordaza corta.
bridge_thickness = 12.5; // [8:0.5:14]

/* [Personalización] */

// Texto de hasta 8 caracteres. Déjalo vacío para ocultarlo.
label_text = "Titán";
// Sí: en relieve. No: grabado en la superficie.
label_raised = true;

/* [Hidden] */

$fn = 72;
mid_z = body_thickness / 2;
collar_face = -italian_engagement - 6;
tooth_stem_x = -8.57;
bridge_taper_start = -24;
bridge_taper_inset = max(0, min(1.5, bridge_thickness/6)-1);
collar_shoulder_x = 2.5;
collar_shoulder_size = [23, body_thickness-3.6];
collar_shoulder_radius = 1.5;
// Alinea el canto estrecho del cono con el canto recto bajo el diente.
collar_axis_x = tooth_stem_x-collar_shoulder_x+collar_shoulder_size.x/2+collar_shoulder_radius;
// Retrae el pie del cuerpo para que su canto termine dentro del collar.
spine_heel = min(17.38, sqrt(pow(collar_diameter/2, 2)-pow(mid_z, 2))-0.45);
axial_clearance = 0.7;
italian_taper = (italian_diameter-italian_tip_diameter)/italian_engagement;
slot_start = [-1.48, 34.46];
slot_end = [23.25, 65.53];
epsilon = 0.02;
long_jaw_angle = 50.37;
jaw_seat_extra_depth = 1.4;
seat_lip_extra = (jaw_mouth_width-jaw_groove_diameter)/2;
grooved_spring_thickness = spring_thickness+2*seat_lip_extra;
grip_pad_height = 1;
// Desplaza las paredes exteriores solo detrás de los asientos más profundos.
tip_back = (jaw_seat_extra_depth+0.15)*[sin(long_jaw_angle), -cos(long_jaw_angle)];
short_back = [-jaw_seat_extra_depth, 0];
// ISO 4017 / DIN 933 M8 × 30, 13 mm entre caras y 5,3 mm de altura nominal.
screw_head_flats = 13;
screw_head_height = 5.3;
knob_recess_depth = 4.6;
label_depth = 0.6;

// X va de la mordaza corta a la larga, Y sigue el eje del palo y Z mide el espesor.
// Cada tramo del perfil es una recta [x,y] o una cúbica [control1,control2,fin].
function cubic(a, b, c, d, t) =
    (1-t)*(1-t)*(1-t)*a + 3*(1-t)*(1-t)*t*b + 3*(1-t)*t*t*c + t*t*t*d;

function segment_end(segment) = len(segment) == 2 ? segment : segment[2];

function outline(start, segments) = [
    start,
    for (i = [0:len(segments)-1])
        let(segment = segments[i], previous = i == 0 ? start : segment_end(segments[i-1]))
        each (len(segment) == 2
            ? [segment]
            : [for (j = [1:12]) cubic(previous, segment[0], segment[1], segment[2], j/12)])
];

// Contorno exterior, diente central y extremo curvo de la mordaza larga.
spine = outline([tooth_stem_x, -1.3], [
    [tooth_stem_x, 35.9],
    [[-8.3, 43.8], [-7.58, 48.14], [-4.16, 53.38]],
    [[-2.68, 55.65], [-0.71, 57.51], [0.81, 56.67]],
    [[2.21, 55.89], [3.39, 53.78], [3.34, 51.62]],
    [[3.31, 49.53], [2.28, 47.15], [1.32, 44.75]],
    [[0.10, 41.68], [-1.53, 37.57], [-2.64, 34.9]],
    [[-3.1, 33.65], [-1.55, 32.63], [-0.57, 33.67]],
    [31.29, 73.68],
    [[33.03, 77.1], [27.03, 83.44], [23.95, 88.08]],
    [[22.74, 90.3], [26.71, 94.04], [28.59, 93.935]],
    [[30.45+0.4*wire_back_extra, 93.91]+0.3*tip_back, [33.49+wire_back_extra, 90.19]+tip_back,
     [35.42+wire_back_extra, 86.43]+tip_back],
    [[37.26+wire_back_extra, 83.14]+tip_back, [38+0.65*wire_back_extra, 80.4]+0.7*tip_back,
     [37.69+0.35*wire_back_extra, 77.35]+0.35*tip_back],
    [[37.3-0.1*wire_back_extra, 72.62]+0.1*tip_back, [32.41, 66.31], [28.33, 60.06]],
    [[24.42, 54.11], [21.75, 47.98], [22.03, 42.2]],
    [[21.97, 37.61], [24.09, 31.7], [23.75, 27.77]],
    [[23.34, 22.88], [20.08, 20.25], [18.65, 16.97]],
    [[16.54, 12.21], [spine_heel, 4.25], [spine_heel, -1.3]]
]);

// Los dos realces en D comparten el contorno superior con el tronco.
short_jaw_tip_start = [-41.44, 53.33]+short_back;
short_jaw_tip_curve = [
    [[-41.38, 61.83]+short_back, [-39.93, 69.98]+short_back, [-38.47, 73.47]+short_back],
    [[-38.13, 74.46]+short_back, [-37.96, 74.81]+short_back, [-37.01, 74.83]+short_back],
    [[-35.28, 74.87]+0.65*short_back, [-33.10, 73.75], [-31.42, 71.82]],
    [[-29.09, 69.19], [-28.16, 65.45], [-28.06, 61.15]]
];

short_jaw_tip = outline(short_jaw_tip_start, concat(short_jaw_tip_curve, [
    [[-27.94, 57.01], [-28.74, 53.34], [-30.53, 51.21]],
    [[-32.44, 48.61], [-36.41, 46.79], [-39.93, 46.81]],
    [[-41.25, 46.82], [-41.37, 47.33], [-41.40, 49.02]+0.6*short_back]
]));

// El puente y el tronco de la mordaza comparten un contorno continuo.
short_jaw_bridge = outline([-8.22, 0], concat([
    [[-12.09, 6.7], [-14.45, 14.94], [-17.79, 20.53]],
    [[-21.19, 26.19], [-27.37, 26.89], [-32.27, 23.31]],
    [[-33.42, 22.46], [-34.47, 21.67], [-35.51, 22.19]],
    [[-36.45, 22.66], [-41.48, 36.57]+short_back, [-41.48, 47.51]+short_back],
    [[-41.48, 49.45]+short_back, [-41.46, 51.39]+short_back, short_jaw_tip_start]
], short_jaw_tip_curve, [
    [[-27.94, 57.01], [-28.85, 52.3], [-28.84, 46.6]],
    [[-28.83, 43.32], [-27.82, 40.86], [-26.67, 38.92]],
    [[-24.65, 35.5], [-19.09, 35.83], [tooth_stem_x, 35.9]],
    [-5.5, 36],
    [-5.5, 0]
]));

// Lámina entre el diente y el gancho. La ranura separa su tramo flexible.
spring_web = outline([0.78, 56.54], [
    [23.15, 83.42],
    [[24.04, 84.48], [25.14, 85.65], [24.39, 87.04]],
    [24.3, 89.4],
    [28.3, 90.8],
    [33.9, 86.6],
    [35, 78],
    [28.3, 67.4],
    [16, 50.8],
    [2.4, 33],
    [-4.6, 32.5],
    [-5.4, 50]
]);

grip_pads = [
    [[6.75, 63.66], [8, 65.18], [11.88, 61.97], [9.49, 59.09]],
    [[12.56, 70.68], [18.65, 78.04], [22.2, 75.1], [14.91, 66.3]]
];

// El perfil gira en sentido horario. La normal derecha apunta al interior.
function right_normal(v) = [v.y, -v.x]/norm(v);

function inset_vertex(profile, i, amount) =
    let(n = len(profile),
        point = profile[i],
        before = right_normal(point - profile[(i+n-1)%n]),
        after = right_normal(profile[(i+1)%n] - point))
    point + amount*(before + after)/(1 + before*after);

function quarter_round(radius, steps=5) = [
    for (i = [0:steps])
        let(angle = i*90/steps)
        [radius*(1-sin(angle)), radius*(1-cos(angle))]
];

module rounded_prism(profile, height, radius) {
    if (radius == 0) {
        linear_extrude(height=height)
            polygon(profile);
    } else {
        lower = quarter_round(radius);
        rings = concat(lower, [for (k = [len(lower)-1:-1:0]) [lower[k].x, height-lower[k].y]]);
        n = len(profile);
        last = len(rings)-1;

        polyhedron(
            points=[for (ring = rings, i = [0:n-1])
                let(p = inset_vertex(profile, i, ring.x)) [p.x, p.y, ring.y]],
            faces=concat(
                [[for (i = [n-1:-1:0]) i]],
                [for (j = [0:last-1], i = [0:n-1])
                    let(a=j*n+i, b=j*n+(i+1)%n, c=b+n, d=a+n)
                    each [[a,b,c], [a,c,d]]],
                [[for (i = [0:n-1]) last*n+i]]
            ),
            convexity=8
        );
    }
}

module eye_cut() {
    r = eye_diameter/2;
    rim = quarter_round(edge_radius);
    translate([eye_center.x, eye_center.y, mid_z-bridge_thickness/2])
        rotate_extrude()
            polygon(concat(
                [[0, -body_thickness], [r+edge_radius, -body_thickness]],
                [for (p = rim) [r+p.x, p.y]],
                [for (i = [len(rim)-1:-1:0]) [r+rim[i].x, bridge_thickness-rim[i].y]],
                [[r+edge_radius, 2*body_thickness], [0, 2*body_thickness]]
            ));
}

module carry_eye() {
    half = bridge_thickness/2;
    tapered_half = half-bridge_taper_inset;
    radius = eye_diameter/2+eye_wall;
    left = min(eye_center.x-max(radius, 10), bridge_taper_start-1)-epsilon;
    right = max(eye_center.x+max(radius, 10), tooth_stem_x+1, collar_axis_x+7-collar_diameter/2)+epsilon;
    top = eye_center.y+max(radius, 13)+epsilon;
    bottom = min(eye_center.y-radius, -14)-epsilon;
    // Las caras del ojal y del puente comparten la cuña en el encuentro.
    lower = [
        [left, -half-epsilon],
        [bridge_taper_start, -half], [tooth_stem_x, -tapered_half],
        [right, -tapered_half]
    ];
    profile = concat(lower, [for (i = [len(lower)-1:-1:0]) [lower[i].x, -lower[i].y]]);

    intersection() {
        translate([eye_center.x, eye_center.y, mid_z-half])
            linear_extrude(height=bridge_thickness)
                hull() {
                    circle(d=eye_diameter+2*eye_wall);
                    for (x = [-6.5, 6.5])
                        translate([x, 9.5]) circle(r=3.5);
                    // El pie del ojal nace en el collar al imprimir el cabezal de pie.
                    translate([collar_axis_x+4-collar_diameter/2-eye_center.x, -11-eye_center.y]) circle(r=3);
                }
        translate([0, top, mid_z])
            rotate([90, 0, 0])
                linear_extrude(height=top-bottom) polygon(profile);
    }
}

module spring_slot() {
    // Atraviesa también los labios ensanchados y los resaltes de la lámina.
    slot_height = body_thickness+2*(seat_lip_extra+wire_lip_extra+1+epsilon);
    translate([0, 0, mid_z])
        linear_extrude(height=slot_height, center=true)
            hull() {
                translate(slot_start) circle(d=spring_slot_width);
                translate(slot_end) circle(d=spring_slot_width);
            }
}

module long_jaw_groove() {
    translate([-16.9, 32, mid_z])
        rotate([0, 0, long_jaw_angle])
            rotate([90, 0, 90])
                mirror([1, 0, 0])
                    jaw_seat(jaw_mouth_width, jaw_groove_diameter, jaw_seat_extra_depth,
                        [[7, 0], [90, 0]], 24);
}

module short_jaw_groove() {
    // El fondo sale en curva hacia la cara interior del puente.
    stations = outline([37, -11.4], [
        [[38.5, -11.4], [39.6, -1.8], [44, -0.7]],
        [[45, -0.45], [49, 0], [52, 0]],
        [71, 0],
        [[72.05, 0], [72.8, 1.55], [73.65, 1.55]],
        [81, 1.55]
    ]);
    translate([-30.06, 0, mid_z])
        rotate([90, 0, 180])
            jaw_seat(jaw_mouth_width, jaw_groove_diameter, jaw_seat_extra_depth, stations, 8);
}

module long_jaw_reinforcement() {
    half = body_thickness/2;
    base = half-edge_radius-0.1;
    lip = half+seat_lip_extra;
    tip = lip+wire_lip_extra;
    lower = outline([24, -base], [
        [[28, -base], [29, -lip], [34, -lip]],
        [76, -lip],
        [[80, -lip], [81, -tip], [85, -tip]],
        [96, -tip]
    ]);
    profile = concat(lower, [for (i = [len(lower)-1:-1:0]) [lower[i].x, -lower[i].y]]);

    intersection() {
        translate([0, 0, mid_z-tip])
            rounded_prism(spine, 2*tip, edge_radius);
        translate([-10, 0, mid_z])
            rotate([90, 0, 90])
                linear_extrude(height=60) polygon(profile);
    }
}

module long_jaw_body() {
    difference() {
        union() {
            rounded_prism(spine, body_thickness, edge_radius);
            if (wire_lip_extra+seat_lip_extra > 0)
                long_jaw_reinforcement();

            translate([0, 0, mid_z-grooved_spring_thickness/2])
                linear_extrude(height=grooved_spring_thickness)
                    polygon(spring_web);

            for (side = [-1, 1], pad = grip_pads) {
                z = mid_z + side*grooved_spring_thickness/2;
                translate([0, 0, z - (side == -1 ? grip_pad_height : epsilon)])
                    linear_extrude(height=grip_pad_height+epsilon)
                        polygon(pad);
            }
        }
        long_jaw_groove();
        spring_slot();
    }
}

module short_jaw_envelope(trunk_half) {
    bridge_half = bridge_thickness/2;
    // La envolvente rebasa el redondeo del tronco cuando este ensancha el puente.
    end_half = trunk_half >= bridge_half ? trunk_half+2*epsilon : trunk_half;
    lower = outline([-1, -bridge_half], [
        [24, -bridge_half],
        [[30, -bridge_half], [35, -end_half], [43, -end_half]],
        [76, -end_half]
    ]);
    section = concat(lower, [for (i = [len(lower)-1:-1:0]) [lower[i].x, -lower[i].y]]);
    // Rebaja cada cara del puente en cuña al acercarse al diente.
    stations = [[-44, 0], [bridge_taper_start, 0], [tooth_stem_x, bridge_taper_inset], [-4, bridge_taper_inset]];
    n = len(section);
    last = len(stations)-1;

    polyhedron(
        points=[for (station = stations, point = section)
            [station.x, point.x, mid_z+point.y-sign(point.y)*station.y]],
        faces=concat(
            [[for (i = [0:n-1]) i]],
            [for (j = [0:last-1], i = [0:n-1])
                let(a=j*n+i, b=j*n+(i+1)%n, c=b+n, d=a+n)
                each [[a,d,c], [a,c,b]]],
            [[for (i = [n-1:-1:0]) last*n+i]]
        ),
        convexity=4
    );
}

module short_jaw_back_bevels(jaw_half) {
    // Dos cortes oblicuos en los cantos traseros de la palma.
    for (side = [-1, 1])
        multmatrix([
            [1, 0.13, 0.92, short_back.x-39.18],
            [0, 1, 0, 62],
            [0, 0, side, mid_z+side*jaw_half],
            [0, 0, 0, 1]
        ])
            translate([-10, -19, -5]) cube([10, 37, 8]);
}

module short_jaw_body() {
    jaw_half = body_thickness/2+carabiner_support_extra+seat_lip_extra;
    trunk_half = jaw_mouth_width/2+min(2, (body_thickness-jaw_groove_diameter)/4);
    stock_half = max(trunk_half, bridge_thickness/2)+epsilon;
    // Los realces sobresalen también en planta para unir sus caras al tronco.
    tip = [for (i = [0:len(short_jaw_tip)-1]) inset_vertex(short_jaw_tip, i, -epsilon)];

    difference() {
        union() {
            intersection() {
                translate([0, 0, mid_z-stock_half])
                    rounded_prism(short_jaw_bridge, 2*stock_half, edge_radius/2);
                short_jaw_envelope(trunk_half);
            }
            translate([0, 0, mid_z-jaw_half])
                rounded_prism(tip, 2*jaw_half, edge_radius);
        }
        short_jaw_groove();
        short_jaw_back_bevels(jaw_half);
    }
}

// The bridge crosses the flexure slot opposite the first pair of grip pads.
function long_jaw_wire_mount(wire_diameter) =
    assert(wire_diameter > 0 && wire_diameter < spring_slot_width,
        "The wire must fit into the flexure slot.")
    let(
        axis = (slot_end-slot_start)/norm(slot_end-slot_start),
        across = [-axis.y, axis.x],
        pad_center = (grip_pads[0][0]+grip_pads[0][2])/2,
        slot_point = slot_start + ((pad_center-slot_start)*axis)*axis,
        setback = min(0.20, (spring_slot_width-wire_diameter)/2),
        bridge = slot_point-setback*across
    )
    [jaw_mouth_width, grooved_spring_thickness+2*grip_pad_height,
        [bridge.x, bridge.y, mid_z], axis];

module along_pole() {
    translate([collar_axis_x, collar_face, mid_z])
        rotate([-90, 0, 0]) children();
}

module collar() {
    base = italian_engagement;
    along_pole() {
        cylinder(d1=collar_diameter-1.6, d2=collar_diameter, h=1);
        translate([0, 0, 1-epsilon])
            cylinder(d=collar_diameter, h=base-1+2*epsilon);
        hull() {
            translate([0, 0, base])
                cylinder(d=collar_diameter, h=epsilon);
            translate([collar_shoulder_x, 0, 16-collar_face])
                linear_extrude(height=epsilon)
                    offset(r=collar_shoulder_radius)
                        square(collar_shoulder_size, center=true);
        }
    }
}

// Texto en una cara local Z=0, con la normal exterior en +Z.
module personalized_label(width, height) {
    assert(len(label_text) <= 8, "El texto admite hasta 8 caracteres.");
    if (label_text != "")
        translate([0, 0, -(label_raised ? epsilon : label_depth)])
            linear_extrude(height=label_depth+epsilon)
                // Las referencias fijan el tamaño mínimo antes de cada resize.
                // El corte en Z=0 las elimina y conserva las proporciones de la fuente.
                projection(cut=true)
                    resize([width, 0, 0], auto=true)
                        union() {
                            resize([0, height, 0], auto=true)
                                union() {
                                    linear_extrude(height=1, center=true)
                                        text(label_text, size=7, font="Russo One:style=Regular",
                                            halign="center", valign="center");
                                    translate([0, 0, 2]) cube([0.1, height, 0.1], center=true);
                                }
                            translate([0, 0, 2]) cube([width, 0.1, 0.1], center=true);
                        }
}

module head_label() {
    translate([5.5, 22, body_thickness]) personalized_label(22, 8.5);
}

module knob_label() {
    // Cara exterior cerrada, opuesta al alojamiento de la cabeza M8.
    rotate([180, 0, 0]) personalized_label(knob_diameter-12, 9);
}

module climbing_stick() {
    difference() {
        union() {
            long_jaw_body();
            short_jaw_body();
            carry_eye();
            collar();
            if (label_raised) head_label();
        }
        along_pole()
            pole_recess(italian_diameter, italian_pitch, italian_depth,
                italian_engagement+axial_clearance, italian_clearance, taper=italian_taper);
        eye_cut();
        if (!label_raised) head_label();
    }
}

module adapter() {
    branch_adapter(branch_diameter, adapter_diameter, branch_insertion, grip_relief, screw_offset,
        screw_hole_diameter, nut_flats, nut_height, nut_clearance, collar_diameter,
        italian_diameter, italian_pitch, italian_depth, italian_engagement, italian_taper,
        adapter_thread_phase);
}

module knob() {
    difference() {
        union() {
            m8_knob(knob_diameter, knob_height, screw_head_flats,
                knob_recess_depth, knob_clearance, knob_retention);
            if (label_raised) knob_label();
        }
        if (!label_raised) knob_label();
    }
}

assert(edge_radius >= 0 && 2*edge_radius < body_thickness);
assert(spring_thickness > 2 && spring_thickness < body_thickness);
assert(jaw_groove_diameter > 0 && jaw_groove_diameter < spring_thickness && jaw_groove_diameter <= jaw_mouth_width);
assert(jaw_mouth_width >= 9 && jaw_mouth_width <= 10, "La boca del canal debe medir entre 9 y 10 mm.");
assert(bridge_thickness >= spring_thickness && bridge_thickness <= body_thickness);
assert(carabiner_support_extra >= 0 && wire_lip_extra >= 0 && wire_back_extra >= 0);
assert(eye_diameter > 0 && eye_wall > edge_radius && spring_slot_width > 0);
assert(italian_clearance >= 0 && italian_engagement >= 2*italian_pitch);
assert(italian_tip_diameter <= italian_diameter && italian_tip_diameter > 2*italian_depth+5);
assert(collar_diameter > body_thickness && collar_diameter >= italian_diameter+2*italian_clearance+6,
    "El collar debe cubrir el espesor del cuerpo y dejar 3 mm de pared alrededor de la rosca.");

if (part == "Cabezal") {
    translate([-collar_axis_x, mid_z, -collar_face])
        rotate([90, 0, 0]) climbing_stick();
} else if (part == "Adaptador") {
    adapter();
} else if (part == "Pomo") {
    translate([0, 0, label_raised && label_text != "" ? label_depth : 0]) knob();
} else if (part == "Calibre") {
    italian_gauge(italian_diameter, italian_pitch, italian_depth,
        italian_engagement, italian_clearance, italian_taper);
} else if (part == "Conjunto") {
    color("#465F7B") climbing_stick();
    along_pole()
        translate([0, 0, -branch_shoulder(branch_diameter, grip_relief, branch_insertion)]) {
            color("#CA8444") adapter();
            boss = branch_boss_face(branch_diameter, grip_relief, nut_height, nut_clearance);
            color("#465F7B")
                translate([boss+screw_head_height-knob_recess_depth+knob_height, 0, screw_offset])
                    rotate([0, -90, 0]) knob();
        }
} else {
    assert(false, "Selecciona Cabezal, Adaptador, Pomo, Conjunto o Calibre.");
}
