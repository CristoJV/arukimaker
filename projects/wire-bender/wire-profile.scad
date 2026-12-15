/* [Wire profile] */

straight_leg_length = 33;
inner_tip_angle = 15; // [5:1:85]
// Lead-in angle against the straight leg, also the finished outward flare.
tip_flare_angle = 45; // [5:1:80]
straight_tip_length = 4;

/* [Forming pins] */

pin_diameter = 5;

/* [Hidden] */

channel_width = is_undef(wire_channel_width) ? 9 : wire_channel_width;
grip_width = is_undef(wire_leg_inside_width) ? 13 : wire_leg_inside_width;
leg_center_spacing = grip_width + wire_diameter;
bend_radius = (pin_diameter + wire_diameter)/2;
bridge_length = leg_center_spacing - 2*bend_radius;
tip_offset_length = ((grip_width-channel_width)/2 - 2*bend_radius*(1-cos(inner_tip_angle)))
    / sin(inner_tip_angle);

function direction(angle) = [cos(angle), sin(angle)];
function on_bend(center, angle) = center + bend_radius*direction(angle);
function mirror_side(p) = [-p.x, p.y];

corner_pin = [-bridge_length/2, bend_radius];
inner_tip_pin = corner_pin + [0, straight_leg_length];
offset_start = on_bend(inner_tip_pin, 180-inner_tip_angle);
offset_end = offset_start + tip_offset_length*direction(90-inner_tip_angle);
outer_tip_pin = offset_end + bend_radius*direction(180-inner_tip_angle);
lead_angle = 90 + tip_flare_angle;
lead_tangent = on_bend(outer_tip_pin, tip_flare_angle);
left_pins = [corner_pin, inner_tip_pin, outer_tip_pin];
pin_centers = concat(left_pins, [for (p = left_pins) mirror_side(p)]);

function bend_points(center, start, end) =
    let(steps = ceil(abs(end-start)/5))
    [for (i = [0:steps]) on_bend(center, start+(end-start)*i/steps)];

function wire_path() =
    let(left = concat(
        bend_points(corner_pin, -90, -180),
        bend_points(inner_tip_pin, 180, 180-inner_tip_angle),
        bend_points(outer_tip_pin, -inner_tip_angle, tip_flare_angle),
        [lead_tangent + straight_tip_length*direction(lead_angle)]))
    concat([for (i = [len(left)-1:-1:0]) left[i]], [for (p = left) mirror_side(p)]);

function blank_length() = bridge_length
    + 2*(straight_leg_length + tip_offset_length + straight_tip_length)
    + bend_radius*(180 + 2*(2*inner_tip_angle+tip_flare_angle))*PI/180;

assert(inner_tip_angle > 0 && inner_tip_angle < 90 && tip_offset_length > 0,
    "Set an inward tip angle that lets the retaining section reach the channel width.");

function wire_normal(path, i) =
    let(tangent = path[min(i+1, len(path)-1)] - path[max(i-1, 0)])
    [-tangent.y, tangent.x]/norm(tangent);

module formed_wire(path=wire_path()) {
    sides = 16;
    last = len(path)-1;
    radius = wire_diameter/2;

    polyhedron(
        points=[for (i = [0:last], j = [0:sides-1])
            let(angle = 360*j/sides,
                p = path[i] + radius*cos(angle)*wire_normal(path, i))
            [p.x, p.y, radius*sin(angle)]],
        faces=concat(
            [[for (j = [0:sides-1]) j]],
            [for (i = [0:last-1], j = [0:sides-1])
                let(a = i*sides+j, b = a+sides,
                    c = (i+1)*sides+(j+1)%sides, d = c-sides)
                each [[a, b, c], [a, c, d]]],
            [[for (j = [sides-1:-1:0]) last*sides+j]]),
        convexity=6
    );
}
