# Raised QR codes for two-color printing

## Generate a QR code

From `projects/qr-generator`, set up the environment once with Python 3.10 or later.

```sh
uv venv
uv pip install -r requirements.txt
```

Generate a QR code and open the file at the path printed by the command.

```sh
.venv/bin/python scripts/generate.py wifi --ssid 'Guest Wi-Fi' -o guests.json
```

1. Copy the bit string inside the quotes in the JSON file's `qr_bits` field.
2. In [main.scad](main.scad), replace the example string in `qr_bits = "...";`. Keep the quotes and the terminating semicolon.
3. Adjust the model in OpenSCAD. Press F5 to preview and F6 to render.

Each run creates a new JSON file in `output/`. OpenSCAD uses the string you
paste into the model. See the [five commands and their options](docs/generation.md).

## How the grid adapts

Each bit represents one module. A `1` is black and a `0` is white. The string
lists modules from left to right, starting with the top row. OpenSCAD calculates
`sqrt(len(qr_bits))` to find the number of modules per side. For example,
841 bits form a 29 × 29 grid. The model checks that the grid is square and
that its dimensions match a standard QR code. It adds the white margin when
drawing the model.

## Sizing for a 30 cm scanning distance

For a 29 × 29 QR code, try `size_mode = "module"` and `module_size = 1.5`.
The grid measures 43.5 mm. With a four-module white margin on each side and
a 1.2 mm frame, the square measures **57.9 mm**. Use this as a starting point
for a phone camera. Test the printed piece at the intended distance and under
the expected lighting.

If you have a fixed space, use `size_mode = "side"` and set the outer side
length. With `side = 60` and the same QR code, each module measures 1.56 mm.
The OpenSCAD console reports the module size, margin, and final dimensions.

## Customize the model

| Parameter | Default | Purpose |
| --- | --- | --- |
| `size_mode` | `"side"` | Choose `"side"` to set the outer side length or `"module"` to set the module size |
| `side` | 60 mm | Outer side length of the square, including the frame, in `"side"` mode |
| `module_size` | 1.5 mm | Side length of each module in `"module"` mode |
| `frame_enabled` | `true` | Set to `false` to remove the black frame |
| `frame_width` | 1.2 mm | Width of the raised frame |
| `white_margin` | 0 | Zero reserves four white modules per side. A manual margin in millimeters must span at least four modules |
| `total_thickness` | 2.4 mm | Thickness of the finished piece |
| `black_thickness` | 0.6 mm | Thickness of the raised black layer, including the frame |
| `label_text` | Empty | Caption below the QR code, such as `"Guest Wi-Fi"` |
| `font_size` | 5 mm | Font size. If the caption is too wide, the model compresses only the letter widths |
| `label_font` | `Nimbus Sans:style=Bold` | Installed font. Try `C059:style=Bold` for a serif option |

A single frame surrounds the QR code and caption. The caption sits below the
white QR margin and adds a strip measuring `2.4 × font_size` in height.
At a font size of 5 mm, the strip adds 12 mm to the total height.

## Print

With `part = "assembled"`, switch from white to black after the base finishes
printing. With the default thicknesses and a 0.2 mm layer height, print nine
white layers followed by three black layers.

To print the layers separately, select `white` or `black`. Both parts share
the same XY origin. Use transfer tape to hold the loose modules in place
while bonding them to the base.
