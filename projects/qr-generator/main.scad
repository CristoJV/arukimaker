/* [Part] */
part = "assembled"; // [assembled:Assembled,white:White base,black:Black relief]

/* [Dimensions in mm] */
size_mode = "side"; // [side:Outer side length,module:Module size]
// Side length including the frame, used in side mode.
side = 60;
// Side length of each module, used in module mode.
module_size = 1.5;
// Margin on each side. Set to zero for an automatic four-module margin.
white_margin = 0;
total_thickness = 2.4;
black_thickness = 0.6;

/* [Frame] */
frame_enabled = true;
frame_width = 1.2;

/* [Caption] */
// Leave blank to print only the QR code.
label_text = "";
// Font size in mm.
font_size = 5;
label_font = "Nimbus Sans:style=Bold";

/* [QR] */
// Replace the "OK" example with the bit string from the JSON file. Keep the quotes.
qr_bits = "111111100101101111111100000100111001000001101110101101101011101101110100101001011101101110100010101011101100000100000101000001111111101010101111111000000001101100000000111011111111011000100000100001000001001110010011100100100011011110101001100001001001010110111100101010110000000001011010101010111111101001011100111100000101101110111011101110101001011100101101110100010001000110101110101000100010001100000101000001000110111111101010101010111";

/* [Hidden] */
count = sqrt(len(qr_bits));
edge = frame_enabled ? frame_width : 0;
pitch = size_mode == "module" ? module_size :
    white_margin == 0 ? (side - 2 * edge) / (count + 8) :
    (side - 2 * (edge + white_margin)) / count;
margin = white_margin == 0 ? 4 * pitch : white_margin;
qr_side = size_mode == "side" ? side : count * pitch + 2 * (margin + edge);
inner_side = qr_side - 2 * edge;
base_thickness = total_thickness - black_thickness;
band = label_text == "" ? 0 : 2.4 * font_size;

assert(part == "assembled" || part == "white" || part == "black", "Unknown part");
assert(size_mode == "side" || size_mode == "module", "Choose side or module");
assert(is_string(qr_bits) && count == floor(count), "Expected a string of N × N bits");
assert(count >= 21 && count <= 177 && (count - 21) % 4 == 0, "Invalid QR size");
assert(len([for (bit = qr_bits) if (bit != "0" && bit != "1") bit]) == 0, "Use only zeros and ones");
assert(!frame_enabled || (edge > 0 && inner_side > 0), "Check the frame width");
assert(qr_side > 0 && white_margin >= 0 && pitch > 0, "Check the size and margin");
assert(margin + 0.000001 >= 4 * pitch, "The margin must span at least four modules");
assert(black_thickness > 0 && base_thickness > 0, "Check the layer thicknesses");
assert(label_text == "" || font_size > 0, "The font size must be positive");
echo(qr_version = (count - 17) / 4, modules_per_side = count, module_size_mm = pitch,
     margin_mm = margin, side_mm = qr_side, base_thickness_mm = base_thickness,
     font_size_mm = label_text == "" ? 0 : font_size, total_height_mm = qr_side + band);

// Build on an integer grid so adjacent rows share exact coordinates.
// Inset the merged outline by 1% to separate diagonal contacts.
units = 100;
function dark(x, y) = x >= 0 && x < count && qr_bits[y * count + x] == "1";

module relief() {
    translate([edge + margin, edge + margin])
    scale([pitch / units, pitch / units, 1])
    linear_extrude(height = black_thickness, convexity = 10)
    offset(delta = -1)
        union() {
            for (y = [0 : count - 1]) {
                starts = [for (x = [0 : count - 1]) if (dark(x, y) && !dark(x - 1, y)) x];
                ends = [for (x = [1 : count]) if (dark(x - 1, y) && !dark(x, y)) x];
                for (i = [0 : 1 : len(starts) - 1])
                    translate([starts[i] * units, (count - 1 - y) * units])
                        square([(ends[i] - starts[i]) * units, units]);
            }
        }
}

module frame() {
    translate([0, -band])
        linear_extrude(height = black_thickness)
            difference() {
                square([qr_side, qr_side + band]);
                translate([edge, edge]) square([inner_side, inner_side + band]);
            }
}

module fitted_text() {
    // OpenSCAD 2021.01 has no textmetrics(). A temporary guide sets a minimum
    // width for resize(), so only text wider than the available space shrinks.
    width = inner_side * 0.9;
    intersection() {
        square([width, band], center = true);
        resize([width, 0])
            union() {
                text(label_text, size = font_size, font = label_font, halign = "center", valign = "center");
                translate([-width / 2, band]) square([width, 1]);
            }
    }
}

module caption() {
    translate([qr_side / 2, -band / 2])
        linear_extrude(height = black_thickness)
            fitted_text();
}

if (part != "black")
    color("white") translate([0, -band, 0]) cube([qr_side, qr_side + band, base_thickness]);
if (part != "white")
    color("black") translate([0, 0, part == "assembled" ? base_thickness : 0]) {
        relief();
        if (frame_enabled) frame();
        if (band > 0) caption();
    }
