use <geometry.scad>

// One-piece G-shaped accessory clip with an inward overlapping gate.
// Print in PETG and test flexibility. Not a load-bearing carabiner.
module g_clip(rx=12, ry=21, thickness=5, frame_width=3.8,
              gate_width=2.5, opening_angle=22, gap=1.8, overlap=2) {
    x=rx*cos(opening_angle);
    y=ry*sin(opening_angle);
    // Account for the elliptical frame narrowing above the opening.
    tip_y=y+overlap;
    tip_x=rx*sqrt(max(0,1-pow(tip_y/ry,2)))
        -frame_width/2-gate_width/2-gap;
    assert(tip_y<ry && tip_x>0 && gap>0);
    linear_extrude(height=thickness) union() {
        elliptical_arc(rx,ry,opening_angle,360-opening_angle,frame_width);
        rounded_path([[x,-y],[x-1.5,-y+1], [tip_x+1,-y+2],
            [tip_x,-y+4],[tip_x,tip_y]],gate_width);
    }
}
