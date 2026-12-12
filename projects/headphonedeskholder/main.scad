/*
    PREMIUM HEADPHONE DESK HOLDER
    ==========================================================

    Features:
    - Continuous anatomical curvature of the headphone cradle.
    - Matching curvature on both cradle surfaces.
    - Curved upper clamp surface with a flat underside.
    - Reinforced upper jaw with controlled minimum thickness.
    - Cylindrical corner relief channels.
    - Rounded terminal retaining beads.
    - Inclined headphone retaining lip.
    - Smooth structural transitions.
    - Rounded perimeter edges.
    - Optional M5 locking mechanism.
    - Fully parametric, single-piece construction.

    Physical strength and fit require testing.

    All dimensions are in millimeters.
*/


/* [Desk Dimensions] */

// Desktop thickness
desk_thickness = 20; // [10:0.5:70]

// Clamp insertion depth
clamp_depth = 40; // [20:1:80]

// Clearance between the retaining beads
fit_clearance = 0.4; // [-0.5:0.1:2]

// Thickness of each protective pad
pad_thickness = 0; // [0:0.1:3]


/* [Headphone Cradle] */

// Overall holder width
width = 55; // [30:1:100]

// Available depth for the headphone headband
cradle_depth = 54; // [25:1:90]

// Anatomical curvature radius
headband_radius = 85; // [55:1:200]

// Outer retaining lip height
lip_height = 18; // [8:1:40]

// Outer retaining lip thickness
lip_thickness = 5.5; // [4:0.5:12]

// Outward inclination of the retaining lip
lip_rake = 3; // [0:0.5:8]


/* [Structural Dimensions] */

// Target minimum upper jaw thickness at the lateral edges
// Additional material compensates for perimeter rounding
minimum_upper_thickness = 5; // [3:0.25:10]

// Lower clamp jaw thickness
lower_jaw = 5.2; // [3:0.2:12]

// Vertical connecting wall thickness
spine = 7.5; // [5:0.5:15]

// Constant cradle thickness
cradle_thickness = 6.5; // [4:0.5:12]


/* [Upper Jaw Curvature] */

// Enable the curved upper surface
// The underside remains flat to fit the desktop
curved_upper_jaw = true;

// Match the upper jaw curvature to the headphone cradle
match_cradle_radius = true;

// Independent upper jaw radius when matching is disabled
upper_jaw_radius = 110; // [55:1:250]


/* [Premium Finishing Details] */

// Cylindrical corner relief radius
relief_radius = 1.6; // [0:0.1:3]

// Internal retaining bead height
bead_height = 0.65; // [0.1:0.05:1.5]

// Retaining bead transition length
bead_length = 3; // [2:0.5:6]

// External decorative bead height
external_bead = 0.45; // [0:0.05:1.5]

// Perimeter edge rounding
edge_radius = 0.65; // [0:0.05:1.1]


/* [Optional Locking Mechanism] */

// Enable M5 screw and captive nut housing
use_m5 = false;

// Additional locking mechanism clearance
screw_gap = 7; // [5:0.5:15]


/* [Visualization] */

// Orient the model for side printing
print_orientation = false;

// Show a transparent desktop reference
show_desk = false;


/* [Rendering Quality] */

// Number of segments across the curved surfaces
curve_steps = 100; // [30:10:150]

// Number of segments per rounded profile corner
corner_steps = 12; // [4:2:20]

// Number of segments per rounded perimeter edge
edge_steps = 8; // [3:1:12]


/* [Hidden] */

$fn = 100;

eps = 0.03;


// ==========================================================
// DERIVED DIMENSIONS
// ==========================================================

half = width / 2;


// Compensate for perimeter rounding to preserve material
// at the lateral edges of the upper jaw.

upper_jaw =
    minimum_upper_thickness
    + 2 * edge_radius;


// Reinforce the lower jaw when using the M5 mechanism.

low =
    use_m5
    ? max(lower_jaw, 8)
    : lower_jaw;


// Effective clamp opening.

gap =
    desk_thickness
    + fit_clearance
    + 2 * (pad_thickness + bead_height)
    + (use_m5 ? screw_gap : 0);


// Cradle reference positions.

front_inner = -spine - cradle_depth;
front_outer = front_inner - lip_thickness;


// Upper jaw curvature radius.

top_radius =
    match_cradle_radius
    ? headband_radius
    : upper_jaw_radius;


// ==========================================================
// PARAMETER VALIDATION
// ==========================================================

assert(
    headband_radius > half,
    "Headband radius must exceed half the holder width."
);

assert(
    top_radius > half,
    "Upper jaw radius must exceed half the holder width."
);

assert(
    clamp_depth > 2 * bead_length + 8,
    "Clamp depth is too short."
);

assert(
    min(
        upper_jaw,
        low,
        spine,
        cradle_thickness,
        lip_thickness
    ) > 2 * edge_radius + 1,
    "Increase wall thickness or reduce edge radius."
);

assert(
    relief_radius >= 0
    && relief_radius < min(upper_jaw, low, spine) / 2,
    "Reduce the cylindrical relief radius."
);

assert(
    minimum_upper_thickness >= 3,
    "Upper jaw thickness is too small."
);

assert(
    edge_radius >= 0
    && edge_radius < min(half, 1.2),
    "Invalid perimeter edge radius."
);


// ==========================================================
// MASTER SIDE PROFILE
// ==========================================================
//
// Each point contains:
//
// [horizontal position, vertical position, corner trim]
//
// The profile defines the complete structural section,
// including the clamp, cradle and retaining lip.
// ==========================================================

outline = [

    // Lower cradle surface

    [front_outer, -cradle_thickness, 1.8],

    [-spine, -cradle_thickness, 2.0],


    // Lower jaw structural transition

    [3, -low, 2.0],

    [clamp_depth - bead_length - 2, -low, 0.7],


    // Lower external terminal bead

    [
        clamp_depth - 0.8,
        -low - external_bead,
        0.6
    ],

    [
        clamp_depth + 0.65,
        -low - external_bead,
        0.9
    ],


    // Lower internal retaining bead

    [
        clamp_depth + 0.65,
        bead_height,
        1.2
    ],

    [
        clamp_depth - bead_length,
        bead_height,
        0.9
    ],

    [
        clamp_depth - bead_length - 2,
        0,
        0.8
    ],


    // Internal desk clamp surfaces

    [0, 0, 0.3],

    [0, gap, 0.3],


    // Upper internal retaining bead

    [
        clamp_depth - bead_length - 2,
        gap,
        0.8
    ],

    [
        clamp_depth - bead_length,
        gap - bead_height,
        0.9
    ],

    [
        clamp_depth + 0.65,
        gap - bead_height,
        1.2
    ],


    // Upper external terminal bead

    [
        clamp_depth + 0.65,
        gap + upper_jaw + external_bead,
        1.1
    ],

    [
        clamp_depth - 0.8,
        gap + upper_jaw + external_bead,
        0.6
    ],

    [
        clamp_depth - bead_length - 2,
        gap + upper_jaw,
        0.7
    ],


    // Reinforced upper jaw and connecting wall

    [
        -spine,
        gap + upper_jaw,
        2.4
    ],

    [
        -spine,
        0,
        2.5
    ],


    // Anatomical cradle surface

    [
        front_inner,
        0,
        3
    ],


    // Inclined retaining lip

    [
        front_inner - lip_rake,
        lip_height - 2,
        1.2
    ],


    // Rounded terminal lip bead

    [
        front_inner - lip_rake + 0.6,
        lip_height,
        0.9
    ],


    // Outer retaining lip

    [
        front_outer - lip_rake,
        lip_height + 0.3,
        1.8
    ]

];


// ==========================================================
// VECTOR UTILITIES
// ==========================================================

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


function clamp01(t) =
    max(0, min(1, t));


// Smooth interpolation with continuous tangency.

function smooth(t) =
    t * t * (3 - 2 * t);


// ==========================================================
// PROFILE INSET
// ==========================================================
//
// Generates inset sections for the rounded lateral edges.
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
        )

    )

    p + d * (a + b) / (1 + a * b);


// ==========================================================
// QUADRATIC BEZIER CORNERS
// ==========================================================

function bezier(a, b, c, t) =

    (1 - t) * (1 - t) * a

    + 2 * (1 - t) * t * b

    + t * t * c;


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

    [

        for (j = [0 : corner_steps])

            bezier(

                start,

                v,

                finish,

                j / corner_steps

            )

    ];


// Complete rounded cross-section.

function section(d) =

    let(

        p = [

            for (i = [0 : len(outline) - 1])

                inset_vertex(i, d)

        ]

    )

    [

        for (i = [0 : len(p) - 1])

            each rounded_corner(p, i)

    ];


// ==========================================================
// ANATOMICAL CRADLE CURVATURE
// ==========================================================
//
// Both cradle surfaces receive the same displacement,
// maintaining a constant vertical thickness.
// ==========================================================

function cradle_arc(y) =

    sqrt(

        max(

            0,

            headband_radius * headband_radius

            - y * y

        )

    )

    - headband_radius;


// Curvature fades through the connecting wall.

function cradle_weight(x) =

    smooth(

        clamp01(-x / spine)

    );


// ==========================================================
// REINFORCED UPPER JAW CURVATURE
// ==========================================================
//
// The previous design could reduce the upper jaw thickness
// when applying the anatomical displacement.
//
// The upper jaw now uses an independent positive crown.
//
// Its curvature:
// - Is zero at the lateral edges.
// - Reaches its maximum at the center.
// - Adds material instead of removing it.
// - Does not affect the flat desktop contact surface.
//
// The result is a curved exterior with a flat underside,
// apart from the intentional retaining beads and edge fillets.
// ==========================================================

function upper_crown(y) =

    curved_upper_jaw

    ? sqrt(

        max(

            0,

            top_radius * top_radius - y * y

        )

    )

    - sqrt(

        top_radius * top_radius - half * half

    )

    : 0;


// Apply no curvature to the underside of the upper jaw.
//
// The displacement increases smoothly through the jaw
// thickness until the full exterior curvature is reached.

function upper_crown_weight(z) =

    smooth(

        clamp01(

            (z - gap) / upper_jaw

        )

    );


// Gradually remove the cradle curvature from the vertical
// connecting wall as it approaches the upper clamp jaw.

function spine_weight(z) =

    1 - smooth(

        clamp01(

            z / (gap - bead_height)

        )

    );


// Unified surface deformation.
//
// The headphone cradle remains curved on both sides.
//
// The upper jaw receives a positive crown while its lower
// contact surface remains flat across the holder width.

function surface_displacement(x, y, z) =

    x < -spine - eps

    // Cradle and retaining lip.

    ? cradle_arc(y)


    : z >= gap - bead_height

    // Upper clamp jaw: positive exterior curvature only.

    ? upper_crown(y) * upper_crown_weight(z)


    // Lower cradle and connecting wall transition.

    : cradle_arc(y)

        * cradle_weight(x)

        * spine_weight(z);


// ==========================================================
// ROUNDED LATERAL EDGES
// ==========================================================

function edge_inset(y) =

    edge_radius <= 0

    ? 0

    : let(

        d = max(0, half - abs(y))

    )

    d >= edge_radius

    ? 0

    : edge_radius

        - sqrt(

            max(

                0,

                edge_radius * edge_radius

                - pow(edge_radius - d, 2)

            )

        );


// Generate additional sections near the lateral edges.

ys = concat(

    // Left rounded perimeter

    edge_radius > 0

    ? [

        for (i = [0 : edge_steps - 1])

            -half

            + edge_radius

            * (1 - cos(90 * i / edge_steps))

    ]

    : [],


    // Main curved surface

    [

        for (i = [0 : curve_steps])

            -half

            + edge_radius

            + (width - 2 * edge_radius)

            * i / curve_steps

    ],


    // Right rounded perimeter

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
//
// Generates a continuous solid with:
//
// - Anatomically curved cradle.
// - Constant cradle thickness.
// - Convex upper clamp surface.
// - Flat upper clamp underside.
// - Reinforced lateral edges.
// - Smooth rounded perimeter.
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


        // Triangulated continuous surfaces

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

        convexity = 12

    );

}


// ==========================================================
// CYLINDRICAL CORNER RELIEF CHANNELS
// ==========================================================
//
// Full-width cylindrical recesses provide clearance for
// square desktop corners and allow limited jaw compliance.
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

        // Lower internal corner

        relief(0);


        // Upper internal corner

        relief(gap);

    }

}


// ==========================================================
// OPTIONAL M5 LOCKING MECHANISM
// ==========================================================

module locking_mechanism() {

    screw_x = clamp_depth * 0.62;


    // M5 screw clearance hole

    translate([

        screw_x,

        0,

        -low - eps

    ])

        cylinder(

            d = 5.5,

            h = low + 2 * eps

        );


    // Recessed M5 hex nut housing

    translate([

        screw_x,

        0,

        -4.2

    ])

        cylinder(

            d = 8.3 / cos(30),

            h = 4.2 + eps,

            $fn = 6

        );

}


// ==========================================================
// FINAL HEADPHONE HOLDER
// ==========================================================

module headphone_holder() {

    difference() {

        swept_body();

        corner_reliefs();

        if (use_m5)

            locking_mechanism();

    }

}


// ==========================================================
// DESKTOP REFERENCE
// ==========================================================
//
// Visible only in preview mode.
// Excluded from the exported STL.
// ==========================================================

module desk_reference() {

    desk_bottom =

        gap

        - bead_height

        - pad_thickness

        - fit_clearance / 2

        - desk_thickness;


    color([0.65, 0.45, 0.28, 0.35])

        translate([

            0,

            -half - 20,

            desk_bottom

        ])

            cube([

                clamp_depth + 40,

                width + 40,

                desk_thickness

            ]);

}


// ==========================================================
// PRINT ORIENTATION
// ==========================================================

module orient() {

    if (print_orientation)

        translate([0, 0, half])

            rotate([90, 0, 0])

                children();

    else

        children();

}


// ==========================================================
// DIMENSION REPORT
// ==========================================================

echo(

    "Nominal upper jaw thickness at edges:",

    upper_jaw

);

echo(

    "Nominal upper jaw thickness at center:",

    upper_jaw + upper_crown(0)

);

echo(

    "Target minimum lateral thickness:",

    minimum_upper_thickness

);


// ==========================================================
// FINAL RENDER
// ==========================================================

color("#303236")

    orient()

        headphone_holder();


if (show_desk && $preview)

    %orient()

        desk_reference();