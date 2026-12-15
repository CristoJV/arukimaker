/* [Wire dimensions] */

wire_diameter = 1.5;
wire_channel_width = 9;
wire_leg_inside_width = 13;

include <wire-profile.scad>

/* [Hidden] */

path = wire_path();
echo(channel_width=channel_width, grip_width=grip_width, leg_center_spacing=leg_center_spacing,
    reach=path[0].y, pin_centers=pin_centers, blank_length=blank_length());

formed_wire(path);
