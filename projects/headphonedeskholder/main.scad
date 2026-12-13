/*
    PREMIUM HEADPHONE DESK HOLDER
    ELEVATED CRADLE EDITION
    ==========================================================

    Features:
    - Elevated anatomical headphone cradle.
    - Retaining lip aligned with the desktop surface.
    - Matching inner and outer cradle curvature.
    - Reinforced upper jaw with a flat underside.
    - Straight-sided tapered female thread housing.
    - Wide printable trapezoidal screw.
    - Ergonomic hand-tightening knob.
    - Cylindrical corner relief channels.
    - Flat lateral printing face.
    - Rounded decorative edges.
    - Independent Print and Assembled views.
    - Thread calibration samples.
    - No external libraries required.

    Default dimensions:
    - Desktop thickness: 20 mm.
    - Supported desktop range: 10-45 mm.
    - Headphone cradle depth: 54 mm.
    - Holder width: 55 mm.
    - Wall thickness: 6.5 mm.
    - Screw diameter: 24 mm.
    - Thread pitch: 5 mm.

    All dimensions are expressed in millimeters.
*/


use <../../core/fasteners.scad>

/* [Visualization] */

// Select the visualization or export mode
part = "Print"; // [Print,Assembled,Holder,Screw,Thread_test,Test_screw]

// Minimum spacing between printed components
print_spacing = 12; // [5:1:30]

// Orient the holder on its lateral printing face
print_orientation = true;

// Display the desktop in the assembled preview
show_desk = true;


/* [Desk Dimensions] */

// Desktop thickness used in the assembled preview
desk_thickness = 20; // [10:0.5:45]

// Minimum supported desktop thickness
min_desk_thickness = 10; // [5:1:35]

// Maximum supported desktop thickness
max_desk_thickness = 45; // [20:1:65]

// Desktop insertion depth
clamp_depth = 50; // [45:1:80]

// Additional installation clearance
fit_clearance = 3; // [2:0.5:5]

// Thickness of each protective rubber pad
pad_thickness = 0; // [0:0.1:3]


/* [Headphone Cradle] */

// Overall holder width
width = 55; // [40:1:100]

// Available space for the headphone headband
cradle_depth = 54; // [25:1:90]

// Anatomical curvature radius
headband_radius = 85; // [55:1:200]

// Height of the outer retaining lip
lip_height = 18; // [8:1:40]

// Outward inclination of the retaining lip
lip_rake = 3; // [0:0.5:8]

// Vertical alignment of the retaining lip.
//
//   0 = Aligned with the desktop surface.
//   5 = 5 mm above the desktop.
//  -5 = 5 mm below the desktop.
lip_top_offset = 0; // [-15:0.5:15]

// Structural rounding at the elevated cradle connection
cradle_root_rounding = 6; // [2:0.5:12]

// Length of the smooth curvature transition into the spine
cradle_transition = 6; // [3:0.5:10]


/* [Structural Dimensions] */

// Nominal thickness of the jaws, spine, cradle, retaining lip and thread housing.
wall_thickness = 6.5; // [4:0.5:12]


/* [Finishing Details] */

// Cylindrical corner relief radius
relief_radius = 1.2; // [0:0.1:3]

// Rounded perimeter edge radius
edge_radius = 0.65; // [0:0.05:1.2]

// Structural corner smoothing
structural_rounding = 1.3; // [0.5:0.1:2]

// Keep the lateral printing face completely flat
flat_print_face = true;


/* [Adjustable Screw Clamp] */

// Nominal diameter shared by the male and female trapezoidal threads
thread_diameter = 24; // [20:1:32]

// Thread pitch
thread_pitch = 5; // [4:0.5:7]

// Radial thread depth
thread_depth = 1.6; // [1.2:0.1:2.4]

// Radial clearance between male and female threads
// The female crest diameter is thread_diameter plus twice this value.
thread_clearance = 0.35; // [0.2:0.05:0.65]

// Thread housing extension below the lower jaw
boss_extension = 13; // [8:1:20]

// Hand knob diameter
knob_diameter = 40; // [32:1:50]

// Hand knob height
knob_height = 9; // [7:1:15]


/* [Thread Housing] */

// Horizontal expansion of the conical reinforcement
boss_flare = 6; // [2:0.5:12]

// Expansion towards the decorative lateral face
boss_side_flare = 7; // [2:0.5:12]

// Extra width where the housing meets the printing face.
boss_bed_extension = 5; // [2:0.5:10]

// Overlap between the housing and lower jaw
boss_overlap = 2.5; // [1:0.5:4]


/* [Rendering Quality] */

// Anatomical surface resolution
curve_steps = 48; // [24:12:120]

// Rounded corner resolution
corner_steps = 6; // [4:2:16]

// Rounded perimeter resolution
edge_steps = 5; // [3:1:12]

// Radial thread resolution
thread_segments = 80; // [40:20:120]

// Helical resolution per revolution
steps_per_turn = 32; // [16:8:64]


/* [Hidden] */

$fn = 80;

eps = 0.03;


// ==========================================================
// DERIVED DIMENSIONS
// ==========================================================

half = width / 2;

jaw_end = clamp_depth + 0.65;
lower_jaw_z = -wall_thickness;

// Effective clamp opening

gap =
    max_desk_thickness
    + fit_clearance
    + 2 * pad_thickness;


// Actual desktop surface height

desktop_top =
    gap
    - pad_thickness;


// Automatically align the retaining lip with the desk.

lip_top_z =
    desktop_top
    + lip_top_offset;


// Automatically raise the headphone cradle.

cradle_z =
    lip_top_z
    - lip_height;

cradle_bottom_z =
    cradle_z
    - wall_thickness;


// The inclined lip has the same perpendicular thickness as the flat walls.
front_inner = -wall_thickness - cradle_depth;
lip_slope = lip_rake / lip_height;
lip_horizontal_thickness = wall_thickness * norm([1, lip_slope]);
front_inner_top = front_inner - lip_rake;
front_outer_top = front_inner_top - lip_horizontal_thickness;
front_outer_bottom = front_inner + lip_slope * wall_thickness - lip_horizontal_thickness;


// ==========================================================
// SCREW DIMENSIONS
// ==========================================================

screw_x =
    clamp_depth / 2 + 1;

major_r =
    thread_diameter / 2;

minor_r =
    major_r
    - thread_depth;

boss_r =
    trapezoidal_thread_outer_diameter(thread_diameter, thread_clearance) / 2
    + wall_thickness;

boss_bottom =
    lower_jaw_z
    - boss_extension;

boss_top =
    lower_jaw_z
    + boss_overlap;

thread_length =
    -boss_bottom;


// Leave space at the ends of the jaw for the taper, while keeping the
// full wall at the mouth when a thicker wall fills the available space.

boss_root_x = max(
    boss_r,
    min(boss_r + boss_flare, screw_x - 2, clamp_depth - screw_x - 2)
);

boss_outer_y = min(
    half - edge_radius - 0.5,
    boss_r + boss_side_flare
);


// Calculate the screw contact position.

function contact_z(t) =
    desktop_top
    - t
    - pad_thickness;


// Automatically calculate the screw shaft length.

shaft_length =
    contact_z(min_desk_thickness)
    - boss_bottom
    + 2;


// ==========================================================
// PARAMETER VALIDATION
// ==========================================================

assert(
    min_desk_thickness > 0
    && max_desk_thickness >= min_desk_thickness,
    "Invalid desktop thickness range."
);

assert(
    desk_thickness >= min_desk_thickness
    && desk_thickness <= max_desk_thickness,
    "Preview desk thickness is outside the adjustable range."
);

assert(
    headband_radius > half,
    "Increase the curvature radius."
);

assert(
    cradle_z > 1
    && cradle_z < gap - 4,
    "Adjust lip height or lip_top_offset for the selected desk range."
);

assert(
    boss_r < min(screw_x, jaw_end - screw_x)
    && boss_outer_y >= boss_r,
    "Increase clamp depth or width, or reduce wall thickness or thread diameter."
);

assert(
    thread_length >= 3 * thread_pitch,
    "Increase thread engagement length."
);

assert(
    thread_depth > 0
    && minor_r > 0
    && thread_depth <= 0.32 * thread_pitch + eps,
    "Use a shallower thread or a larger thread pitch."
);

assert(
    thread_clearance > 0
    && boss_overlap < wall_thickness,
    "Invalid thread housing dimensions."
);

assert(
    relief_radius >= 0
    && relief_radius < wall_thickness / 2,
    "Reduce the cylindrical relief radius."
);

assert(
    edge_radius >= 0
    && wall_thickness > 2 * edge_radius + 1,
    "Increase structural thickness or reduce edge radius."
);

assert(
    knob_diameter / 2 < screw_x + wall_thickness,
    "The screw head must clear the connecting wall."
);


// ==========================================================
// MATHEMATICAL UTILITIES
// ==========================================================

function clamp01(t) =
    max(0, min(1, t));

function smooth(t) =
    t * t * (3 - 2 * t);

function lerp(a, b, t) =
    a + (b - a) * t;

function unit(v) =
    v / norm(v);

function normal_left(v) =
    [-v[1], v[0]];

function xy(p) =
    [p[0], p[1]];

function prev(i, n) =
    (i + n - 1) % n;

function next(i, n) =
    (i + 1) % n;

function bezier(a, b, c, t) =
    pow(1 - t, 2) * a
    + 2 * (1 - t) * t * b
    + pow(t, 2) * c;


// ==========================================================
// ELEVATED MASTER SIDE PROFILE
// ==========================================================
//
// Each vertex contains:
//
// [horizontal position, vertical position, corner trim]
//
// The headphone cradle is elevated independently of
// the lower clamp jaw and threaded housing.
//
// The highest point of the retaining lip is aligned
// with the desktop when lip_top_offset is zero.
// ==========================================================

outline = [
    // Cradle underside and the straight lower jaw.
    [front_outer_bottom, cradle_bottom_z, 2.5 * structural_rounding],
    [-wall_thickness, cradle_bottom_z, cradle_root_rounding],
    [-wall_thickness, lower_jaw_z, 0],
    [jaw_end, lower_jaw_z, 0],

    // Flat surfaces facing the desk.
    [jaw_end, 0, 1.5],
    [0, 0, 0.3],
    [0, gap, 0.3],
    [jaw_end, gap, 1.5],

    // Upper jaw, spine and cradle top.
    [jaw_end, gap + wall_thickness, 1.5],
    [-wall_thickness, gap + wall_thickness, 4 * structural_rounding],
    [-wall_thickness, cradle_z, cradle_root_rounding],
    [front_inner, cradle_z, 4 * structural_rounding],

    // Parallel faces of the inclined retaining lip.
    [front_inner_top, lip_top_z, 1.1],
    [front_outer_top, lip_top_z, 2.5]
];


// ==========================================================
// PROFILE INSET
// ==========================================================

function inset_vertex(i, d) =

    let(

        n = len(outline),

        p = xy(outline[i]),

        a = normal_left(
            unit(
                p - xy(outline[prev(i, n)])
            )
        ),

        b = normal_left(
            unit(
                xy(outline[next(i, n)]) - p
            )
        ),

        inset = p + d * (a + b) / (1 + a * b)
    )

    // Keep the outside of the lower jaw flat across the full width.
    p[1] == lower_jaw_z ? [inset[0], lower_jaw_z] : inset;


// ==========================================================
// SMOOTH BEZIER CORNERS
// ==========================================================

function rounded_corner(p, i) =

    let(

        n = len(p),

        v = p[i],

        a = p[prev(i, n)],

        b = p[next(i, n)],

        r = min(
            outline[i][2],
            0.42 * norm(a - v),
            0.42 * norm(b - v)
        ),

        start = v + unit(a - v) * r,

        finish = v + unit(b - v) * r

    )

    outline[i][2] == 0 ? [v] : [

        for (j = [0 : corner_steps])

            bezier(
                start,
                v,
                finish,
                j / corner_steps
            )

    ];


// Subdivide long edges for smoother curved transitions.

function segment_steps(i) =

    max(

        1,

        ceil(

            norm(

                xy(outline[next(i, len(outline))])

                - xy(outline[i])

            ) / 4

        )

    );


// Generate the complete rounded cross-section.

function section(d) =

    let(

        p = [

            for (i = [0 : len(outline) - 1])

                inset_vertex(i, d)

        ],

        c = [

            for (i = [0 : len(p) - 1])

                rounded_corner(p, i)

        ]

    )

    [

        for (i = [0 : len(p) - 1])

            each concat(

                c[i],

                segment_steps(i) > 1

                ? [

                    for (j = [1 : segment_steps(i) - 1])

                        lerp(

                            c[i][len(c[i]) - 1],

                            c[next(i, len(p))][0],

                            j / segment_steps(i)

                        )

                ]

                : []

            )

    ];


// ==========================================================
// ANATOMICAL CRADLE CURVATURE
// ==========================================================
//
// Both cradle surfaces follow the same vertical arc.
// The nominal cradle thickness remains constant away
// from the rounded structural transitions.
// ==========================================================

function cradle_arc(y) =

    sqrt(

        headband_radius * headband_radius

        - y * y

    )

    - headband_radius;


// Fade the cradle curvature towards the desk clamp.

function cradle_weight(x) =

    smooth(

        clamp01(-x / wall_thickness)

    );


// Horizontal transition between cradle and spine.

function spine_zone(x) =

    smooth(

        clamp01(

            (x + wall_thickness + cradle_transition)

            / cradle_transition

        )

    );


// Vertical transition along the connecting wall.

function spine_weight(x, z) =

    1

    - spine_zone(x)

    * smooth(

        clamp01(

            (z - cradle_z)

            / (gap - cradle_z)

        )

    );


function surface_displacement(x, y, z) =
    let(
        arc = cradle_arc(y),
        // Keep the curved cradle junction above the flat underside at the spine.
        spine_arc = lerp(arc, max(arc, -cradle_z + eps), spine_zone(x)),
        height_weight = clamp01((z - lower_jaw_z) / cradle_z)
    )
    spine_arc * height_weight * cradle_weight(x) * spine_weight(x, z);


// ==========================================================
// ASYMMETRIC PERIMETER ROUNDING
// ==========================================================
//
// The negative Y face remains flat for printing.
//
// The opposite face receives rounded perimeter edges,
// providing a more refined appearance.
// ==========================================================

left_r =

    flat_print_face

    ? 0

    : edge_radius;


function edge_inset(y) =

    let(

        r =

            y < 0

            ? left_r

            : edge_radius,

        d = max(0, half - abs(y))

    )

    r <= 0 || d >= r

    ? 0

    : r

        - sqrt(

            max(

                0,

                r * r - pow(r - d, 2)

            )

        );


// Generate additional cross-sections near rounded edges.

ys = concat(

    // Optional rounding of the printing face

    left_r > 0

    ? [

        for (i = [0 : edge_steps - 1])

            -half

            + left_r

            * (1 - cos(90 * i / edge_steps))

    ]

    : [],


    // Main anatomical surface

    [

        for (i = [0 : curve_steps])

            -half

            + left_r

            + (width - left_r - edge_radius)

            * i / curve_steps

    ],


    // Rounded decorative face

    edge_radius > 0

    ? [

        for (i = [edge_steps - 1 : -1 : 0])

            half

            - edge_radius

            * (1 - cos(90 * i / edge_steps))

    ]

    : []

);


// ==========================================================
// CONTINUOUS SWEPT BODY
// ==========================================================

module swept_body() {

    n = len(section(0));

    m = len(ys);


    vertices = [

        for (y = ys)

            for (p = section(edge_inset(y)))

                [

                    p[0],

                    y,

                    p[1]

                    + surface_displacement(
                        p[0],
                        y,
                        p[1]
                    )

                ]

    ];


    faces = concat(

        // First lateral face

        [

            [

                for (i = [n - 1 : -1 : 0])

                    i

            ]

        ],


        // Continuous triangulated surfaces

        [

            for (

                k = [0 : m - 2],

                i = [0 : n - 1]

            )

                each [

                    [

                        k * n + i,

                        k * n + next(i, n),

                        (k + 1) * n + next(i, n)

                    ],

                    [

                        k * n + i,

                        (k + 1) * n + next(i, n),

                        (k + 1) * n + i

                    ]

                ]

        ],


        // Final lateral face

        [

            [

                for (i = [0 : n - 1])

                    (m - 1) * n + i

            ]

        ]

    );


    polyhedron(

        points = vertices,

        faces = faces,

        convexity = 16

    );

}


// Cut both elliptical sections at the printing face before joining them.
// The endpoints on that face then form straight edges along the taper.
function housing_section(top, half_steps=40, side_steps=20) =
    let(
        rx = top ? boss_root_x : boss_r,
        ry = top ? boss_outer_y : boss_r,
        bed_ry = half + boss_bed_extension + (top ? 2 : 0),
        cut = asin(half / bed_ry),
        z = top ? boss_top : boss_bottom
    )
    concat(
        [for (i = [0 : half_steps])
            let(a = 180 * i / half_steps) [rx * cos(a), ry * sin(a), z]],
        [for (i = [1 : side_steps - 1])
            let(a = 180 + cut * i / side_steps) [rx * cos(a), bed_ry * sin(a), z]],
        [[-rx * cos(cut), -half, z], [rx * cos(cut), -half, z]],
        [for (i = [side_steps - 1 : -1 : 1])
            let(a = -cut * i / side_steps) [rx * cos(a), bed_ry * sin(a), z]]
    );

module threaded_boss() {
    bottom = housing_section(false);
    top = housing_section(true);
    segments = len(bottom);
    faces = concat(
        [[for (i = [0 : segments - 1]) i]],
        [
            for (i = [0 : segments - 1])
                let(j = next(i, segments))
                each [[i, segments + i, segments + j], [i, segments + j, j]]
        ],
        [[for (i = [segments - 1 : -1 : 0]) segments + i]]
    );

    translate([screw_x, 0, 0])
        polyhedron(points = concat(bottom, top), faces = faces, convexity = 12);
}


// ==========================================================
// CYLINDRICAL CORNER RELIEF CHANNELS
// ==========================================================
//
// These channels provide clearance for square desktop
// corners.
//
// Keep the radius small to preserve structural material.
// ==========================================================

module relief(z) {

    translate([

        0,

        -half - eps,

        z

    ])

        rotate([-90, 0, 0])

            cylinder(

                r = relief_radius,

                h = width + 2 * eps

            );

}


module corner_reliefs() {

    if (relief_radius > 0) {

        relief(0);

        relief(gap);

    }

}


// ==========================================================
// COMPLETE HEADPHONE HOLDER
// ==========================================================

module headphone_holder() {

    difference() {

        union() {

            swept_body();

            threaded_boss();

        }


        corner_reliefs();


        translate([

            screw_x,

            0,

            boss_bottom

        ])

            trapezoidal_thread_hole(
                thread_diameter, thread_pitch, thread_depth, thread_length,
                radial_clearance = thread_clearance,
                segments = thread_segments,
                steps_per_turn = steps_per_turn,
                overlap = eps
            );

    }

}


// Rounded knob with eight finger recesses and a flat printing face.
module hand_knob() {
    r = knob_diameter / 2;
    difference() {
        rotate_extrude($fn = 96)
            polygon([
                [0, 0],
                [r - 1.5, 0],
                [r - 0.7, 0.3],
                [r - 0.2, 0.8],
                [r, 1.5],
                [r, knob_height - 1.5],
                [r - 0.2, knob_height - 0.8],
                [r - 0.7, knob_height - 0.3],
                [r - 1.5, knob_height],
                [0, knob_height]
            ]);

        for (a = [0 : 45 : 315])
            translate([(r + 3.5) * cos(a), (r + 3.5) * sin(a), -eps])
                cylinder(r = 5.5, h = knob_height + 2 * eps, $fn = 48);
    }
}

module clamp_screw(length = shaft_length) {
    union() {
        hand_knob();
        translate([0, 0, knob_height - eps])
            trapezoidal_screw_shaft(
                thread_diameter, thread_pitch, thread_depth, length + eps,
                segments = thread_segments,
                steps_per_turn = steps_per_turn
            );
    }
}


// ==========================================================
// THREAD CALIBRATION SAMPLE
// ==========================================================
//
// Print a calibration sample before manufacturing the
// complete holder.
//
// Increase thread_clearance if the fit is too tight.
// Reduce thread_clearance if the fit is too loose.
// ==========================================================

module thread_test() {
    hex_nut(
        thread_diameter, thread_pitch, thread_depth,
        height = 2 * thread_pitch,
        width = 2 * boss_r,
        radial_clearance = thread_clearance,
        segments = thread_segments,
        steps_per_turn = steps_per_turn,
        overlap = eps
    );
}


// ==========================================================
// DESKTOP REFERENCE
// ==========================================================
//
// Visible only in the assembled preview.
// Excluded from the exported STL.
// ==========================================================

module desk_reference() {

    color([0.65, 0.45, 0.28, 0.35])

        translate([

            0,

            -half - 20,

            desktop_top - desk_thickness

        ])

            cube([

                clamp_depth + 40,

                width + 40,

                desk_thickness

            ]);

}


// ==========================================================
// HOLDER PRINT ORIENTATION
// ==========================================================
//
// The negative Y face is placed directly on the build plate.
// ==========================================================

module holder_on_bed() {

    translate([0, 0, half])

        rotate([90, 0, 0])

            headphone_holder();

}


// ==========================================================
// ASSEMBLED VIEW
// ==========================================================
//
// The screw position follows the selected desktop thickness.
//
// The retaining lip is aligned with the desktop surface
// when lip_top_offset is set to zero.
// ==========================================================

module assembled_view() {

    screw_base =

        contact_z(desk_thickness)

        - shaft_length

        - knob_height;


    male_thread_start =

        screw_base

        + knob_height

        - eps;


    // Align male and female helical thread phases.

    phase =

        360

        * (

            male_thread_start

            - (boss_bottom - eps)

        )

        / thread_pitch;


    // Main holder

    color("#303236")

        headphone_holder();


    // Installed clamping screw

    color("#676B70")

        translate([

            screw_x,

            0,

            screw_base

        ])

            rotate([0, 0, phase])

                clamp_screw();


    // Optional desktop reference

    if (show_desk && $preview)

        %desk_reference();

}


// ==========================================================
// PRINT LAYOUT
// ==========================================================
//
// Both components are positioned on Z = 0.
//
// Holder:
// - Printed on its flat lateral face.
// - Main structural profile parallel to the layers.
// - Straight-sided reinforcement around the threaded housing.
//
// Screw:
// - Printed vertically.
// - Hand knob directly on the build plate.
// ==========================================================

module print_layout() {

    screw_print_x =

        max(

            jaw_end,

            screw_x + boss_root_x

        )

        + print_spacing

        + max(

            knob_diameter / 2,

            major_r

        );


    // Main holder

    color("#303236")

        holder_on_bed();


    // Separate vertical clamping screw

    color("#676B70")

        translate([

            screw_print_x,

            0,

            0

        ])

            clamp_screw();

}


// ==========================================================
// DIMENSION REPORT
// ==========================================================

echo(

    "Desktop upper surface (mm):",

    desktop_top

);

echo(

    "Nominal retaining lip top (mm):",

    lip_top_z

);

echo(

    "Cradle elevation (mm):",

    cradle_z

);

echo(

    "Female thread length (mm):",

    thread_length

);


// ==========================================================
// FINAL RENDER
// ==========================================================
//
// Print:
//     Holder and screw separated on the build plate.
//
// Assembled:
//     Complete installed holder.
//
// Holder:
//     Main holder only.
//
// Screw:
//     Clamping screw only.
//
// Thread_test:
//     Female thread calibration sample.
//
// Test_screw:
//     Male thread calibration sample.
//
// Use F6 before exporting the STL.
//
// Inspect horizontal thread overhangs in the slicer.
// Localized support may be required.
//
// Test the thread fit and structural strength before use.
// Tighten by hand only, particularly when printing in PLA.
// ==========================================================

if (part == "Print") {

    print_layout();

}

else if (part == "Assembled") {

    assembled_view();

}

else if (part == "Holder") {

    if (print_orientation)

        holder_on_bed();

    else

        headphone_holder();

}

else if (part == "Screw") {

    clamp_screw();

}

else if (part == "Thread_test") {

    if (print_orientation)

        translate([0, 0, boss_r])

            rotate([90, 0, 0])

                thread_test();

    else

        thread_test();

}

else if (part == "Test_screw") {

    clamp_screw(3 * thread_pitch);

}

else {

    assert(false, "Unknown part selection.");

}
