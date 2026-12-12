use <../../../core/clips.scad>

// Project-specific adapter for the generic G-shaped clip.
module dispenser_clip(rx,ry,thickness,frame,gate,gap,overlap) {
    g_clip(rx=rx,ry=ry,thickness=thickness,frame_width=frame,
        gate_width=gate,gap=gap,overlap=overlap);
}
