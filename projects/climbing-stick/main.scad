/* [Alojamiento y ojal] */

// Alojamiento ciego del palo. Medidas en milímetros.
socket_diameter = 10;
socket_depth = 20;
eye_diameter = 14.6;

/* [Cuerpo y mordazas] */

body_thickness = 14;
edge_radius = 1; // [0:0.1:1]
spring_thickness = 8;
spring_slot_width = 2.45;
jaw_groove_diameter = 6;

/* [Refuerzo para PETG] */

// Espesor adicional del puente donde es más fino. Disminuye hacia la mordaza.
bridge_extra = 1.6; // [0:0.2:3]
// Alcance de la nervadura lateral del alojamiento. 0 la desactiva.
socket_rib_extra = 1.5; // [0:0.25:2.5]

/* [Hidden] */

$fn = 72;
mid_z = body_thickness / 2;
eye_center = [9.5, 30.1];
slot_start = [-1.48, 34.46];
slot_end = [23.25, 65.53];
epsilon = 0.02;

// X se centra en el alojamiento, Y empieza en su boca y Z en la cama.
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
spine = outline([-8.57, -1.3], [
    [-8.57, 35.9],
    [[-8.3, 43.8], [-7.58, 48.14], [-4.16, 53.38]],
    [[-2.68, 55.65], [-0.71, 57.51], [0.81, 56.67]],
    [[2.21, 55.89], [3.39, 53.78], [3.34, 51.62]],
    [[3.31, 49.53], [2.28, 47.15], [1.32, 44.75]],
    [[0.10, 41.68], [-1.53, 37.57], [-2.64, 34.9]],
    [[-3.1, 33.65], [-1.55, 32.63], [-0.57, 33.67]],
    [31.29, 73.68],
    [[33.03, 77.1], [27.03, 83.44], [23.95, 88.08]],
    [[22.74, 90.3], [26.71, 94.04], [28.59, 93.935]],
    [[30.45, 93.91], [33.49, 90.19], [35.42, 86.43]],
    [[37.26, 83.14], [38, 80.4], [37.69, 77.35]],
    [[37.3, 72.62], [32.41, 66.31], [28.33, 60.06]],
    [[24.42, 54.11], [21.75, 47.98], [22.03, 42.2]],
    [[21.97, 37.61], [24.09, 31.7], [23.75, 27.77]],
    [[23.34, 22.88], [20.08, 20.25], [18.65, 16.97]],
    [[16.48, 12.39], [17.39, 5.95], [17.38, -1.3]]
]);

// Perfil de la palma de la mordaza corta.
short_jaw = outline([-41.44, 53.33], [
    [[-41.38, 61.83], [-39.93, 69.98], [-38.47, 73.47]],
    [[-38.13, 74.46], [-37.96, 74.81], [-37.01, 74.83]],
    [[-35.28, 74.87], [-33.10, 73.75], [-31.42, 71.82]],
    [[-29.09, 69.19], [-28.16, 65.45], [-28.06, 61.15]],
    [[-27.94, 57.01], [-28.74, 53.34], [-30.53, 51.21]],
    [[-32.44, 48.61], [-36.41, 46.79], [-39.93, 46.81]],
    [[-41.25, 46.82], [-41.37, 47.33], [-41.40, 49.02]]
]);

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

// Brazo lateral, desde el pie de la mordaza corta hasta el cuerpo.
bridge = outline([-8.22, 0], [
    [[-12.09, 6.7], [-14.45, 14.94], [-17.79, 20.53]],
    [[-21.19, 26.19], [-27.37, 26.89], [-32.27, 23.31]],
    [[-33.42, 22.46], [-34.47, 21.67], [-35.51, 22.19]],
    [[-36.45, 22.92], [-40.86, 36.57], [-41.21, 47.08]],
    [[-41.66, 52.22], [-39.5, 57.82], [-36.19, 59.15]],
    [-28.18, 59.15],
    [[-28.28, 51.77], [-29.92, 44.26], [-26.67, 38.92]],
    [[-24.65, 35.5], [-19.09, 35.83], [-8.57, 35.9]],
    [-6.4, 36],
    [-6.4, 0]
]);

// Contorno y espesor desacoplados para ajustar el brazo en la dirección Z.
bridge_height = outline([-0.1, -1.35], [
    [2, -1.42],
    [8, -1.42 - bridge_extra/2],
    [[15, -1.42 - bridge_extra/2], [18, -1.53 - bridge_extra/2], [22, -1.82 - bridge_extra/2]],
    [[26, -2.12 - 0.42*bridge_extra], [30.4, -2.99 - 0.24*bridge_extra],
     [33.5, -spring_thickness/2]],
    [62, -spring_thickness/2],
    [62, spring_thickness/2],
    [33.5, spring_thickness/2],
    [[30.4, 2.99 + 0.24*bridge_extra], [26, 2.12 + 0.42*bridge_extra],
     [22, 1.82 + bridge_extra/2]],
    [[18, 1.53 + bridge_extra/2], [15, 1.42 + bridge_extra/2], [8, 1.42 + bridge_extra/2]],
    [2, 1.42],
    [-0.1, 1.35]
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
    translate(eye_center)
        rotate_extrude()
            polygon(concat(
                [[0, -epsilon], [r+edge_radius, -epsilon]],
                [for (p = rim) [r+p.x, p.y]],
                [for (i = [len(rim)-1:-1:0]) [r+rim[i].x, body_thickness-rim[i].y]],
                [[r+edge_radius, body_thickness+epsilon], [0, body_thickness+epsilon]]
            ));
}

module socket_cut() {
    translate([0, -epsilon, mid_z])
        rotate([-90, 0, 0])
            cylinder(d=socket_diameter, h=socket_depth+epsilon);
}

module spring_slot() {
    translate([0, 0, -epsilon])
        linear_extrude(height=body_thickness+2*epsilon)
            hull() {
                translate(slot_start) circle(d=spring_slot_width);
                translate(slot_end) circle(d=spring_slot_width);
            }
}

module long_jaw_groove() {
    angle = 50.37;
    length = 90;
    translate([-16.9, 32, mid_z])
        rotate([0, 0, angle]) {
            rotate([0, 90, 0])
                cylinder(d=jaw_groove_diameter, h=length);
            translate([0, -epsilon, -jaw_groove_diameter/2])
                cube([length, 24, jaw_groove_diameter]);
        }
}

module short_jaw_groove() {
    // Barrido redondo abierto hacia el interior de la mordaza.
    hull()
        for (x = [-30.06, -23], y = [46.2, 81])
            translate([x, y, mid_z])
                sphere(d=jaw_groove_diameter, $fn=36);
}

module long_jaw_body() {
    difference() {
        union() {
            rounded_prism(spine, body_thickness, edge_radius);

            translate([0, 0, mid_z-spring_thickness/2])
                linear_extrude(height=spring_thickness)
                    polygon(spring_web);

            for (side = [-1, 1], pad = grip_pads) {
                z = mid_z + side*spring_thickness/2;
                translate([0, 0, z - (side == -1 ? 1 : epsilon)])
                    linear_extrude(height=1+epsilon)
                        polygon(pad);
            }
        }
        long_jaw_groove();
        spring_slot();
    }
}

module bridge_solid() {
    intersection() {
        translate([0, 0, mid_z-spring_thickness/2])
            linear_extrude(height=spring_thickness)
                polygon(bridge);

        union() {
            translate([-43, 0, mid_z])
                rotate([90, 0, 90])
                    linear_extrude(height=41)
                        polygon(bridge_height);

            // El extremo libre conserva todo el espesor de la lámina.
            translate([-43, 0, mid_z-spring_thickness/2-epsilon])
                cube([9.91, 62, spring_thickness+2*epsilon]);
        }
    }
}

module short_jaw_body() {
    difference() {
        union() {
            rounded_prism(short_jaw, body_thickness, edge_radius);
            bridge_solid();
        }
        short_jaw_groove();
    }
}

module socket_rib(extra) {
    hull()
        for (station = [
            [[-8, 3.8, mid_z], [1.1, 2.4, 0.27*body_thickness]],
            [[-9.45, 12.5, mid_z], [0.85+extra, 7.2, 0.18*body_thickness+extra]],
            [[-8.5, 22, mid_z], [2, 4, 0.28*body_thickness+0.4*extra]]
        ])
            translate(station[0])
                scale(station[1])
                    sphere(r=1, $fn=28);
}

module climbing_stick() {
    difference() {
        union() {
            long_jaw_body();
            short_jaw_body();
            if (socket_rib_extra > 0)
                socket_rib(socket_rib_extra);
        }
        translate([-50, -3, -epsilon])
            cube([100, 3, body_thickness+2*epsilon]);
        socket_cut();
        eye_cut();
    }
}

assert(edge_radius >= 0 && 2*edge_radius < body_thickness);
assert(spring_thickness > 2 && spring_thickness < body_thickness);
assert(jaw_groove_diameter > 0 && jaw_groove_diameter < spring_thickness);
assert(socket_diameter > 0 && socket_diameter < body_thickness && socket_depth > 0);
assert(eye_diameter > 0 && spring_slot_width > 0);
assert(bridge_extra >= 0 && socket_rib_extra >= 0);
climbing_stick();
