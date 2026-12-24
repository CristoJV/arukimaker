# Climbing Stick wire bending jig

The six-pin base forms Ø2.0 mm stainless steel wire into a U with a retaining tip on each leg. The M4 clamp holds the starting end on a 45° lead-in to the upper-left pin. The side tab takes a bench clamp. [Base model](../climbing-stick-wire-bender-base.scad) · [Illustrated bending sequence](../res/climbing-stick-wire-bender.svg) · [Español](../res/climbing-stick-wire-bender_es.svg)

In the base model, select `On head` and press F5 to see the bridge in the long jaw's flexure slot and the straight legs bearing on the upper and lower grip pads. Select `Wire` to see the formed wire on its own. The base and both views use the same profile. [Shared wire profile](../../wire-bender/wire-profile.scad)

## Wire dimensions

| Dimension | Starting value |
| --- | ---: |
| Wire diameter | 2.0 mm |
| Clear width at the retaining bends, set by the long channel mouth | 9.0 mm |
| Clear width between the straight legs at the grip pads | 13.0 mm |
| Spacing between the straight leg centerlines | 15.0 mm |
| Straight run on each leg | 33.0 mm |
| Reach from the bridge centerline to the tip ends | 50.2 mm |
| Successive tip bends | 15° inward, then 60° outward |
| Finished straight tip and outward flare | 4.0 mm at 45° |
| Developed wire length between the cut marks | 115.8 mm |

The model reads the channel mouth width and the spacing across the opposing grip pads from the head. The offset bends bring the legs in to the channel width before the tips flare outward. The 33 mm straight run is an initial estimate for the carabiner reach. Check where the tips make contact before trimming. Adjust `straight_leg_length` to change the reach or `mount_clearance` to change the fit at the pads. `tip_flare_angle` also sets the direction of the clamp on the jig.

The pin coordinates below are in millimeters, with the origin at the bridge midpoint and positive Y toward the retaining tips. The screw is at `[-20.31, 56.20]`, 16 mm from the upper-left pin along the 45° diagonal. In the base model, select `Setup` and press F5 to see the pins, the finished profile, and the extra wire under the screw.

| Pin pair | Left pin | Right pin |
| --- | --- | --- |
| Upper, outer tip bends | `[-9.00, 44.89]` | `[9.00, 44.89]` |
| Middle, inner tip bends | `[-4.00, 36.50]` | `[4.00, 36.50]` |
| Lower, 90° corners | `[-4.00, 3.50]` | `[4.00, 3.50]` |

## Parts and assembly

See the shopping list for pin, screw, nut, and wire specifications. [Bill of materials](bill-of-materials.md) · [Lista de materiales](lista-de-materiales.md)

| Part | Specification |
| --- | --- |
| Printed base | About 54 × 74 mm including the left tab. The main body is 25 mm thick. The tab projects 22 mm, with a clamping width of 28 mm and a thickness of 12 mm. |
| Forming pins | Six smooth Ø5 × 30 mm steel pins. The Ø5.30 × 20 mm blind sockets leave 10 mm of each pin exposed. |
| Wire clamp | ISO 4762 M4 × 12 socket-head cap screw with a Ø12 mm plain washer about 1 mm thick. |
| Captive nut | Standard M4 hex nut, 7 mm across the flats and 3.2 mm thick. It slides into the open end of the angled pad with the thread vertical. |

1. Print the base flat with the sockets facing up. PETG at 0.2 mm layers, five or six perimeters, and 40–60% infill is a starting point. The captive-nut slot bridges about 7.4 mm.
2. Check that the pins seat by hand with minimal side play. Adjust `diametral_clearance` as needed. Slide in the M4 nut and thread the screw with its washer from above. Leave room for the wire under the washer.
3. Put the base flat on the workbench with the side tab near the edge. Grip the tab with a bench clamp and keep its jaw clear of the wire and the bending tool.

To assemble the lever, slide the seventh Ø5 × 30 mm pin through its pusher socket. Set the pusher to project 2.75 mm below the lever head and tighten the second M4 × 12 screw against the pin. Check that the pusher clears the base with the lever seated on a pivot pin. [Lever model](../../wire-bender/lever.scad)

## Starting at the upper-left pin

The sequence follows the wire from the clamped end around the U to the other tip. Install each pin as you reach it, so the unused pins leave room for the straight stock to swing.

1. Cut a blank of about 146 mm for the starting dimensions. This leaves 20 mm to grip at the first tip and 10 mm for trimming at the last tip. Mark both final cut lines and the bridge midpoint.
2. Install the upper-left pin. Lay the first end against the angled guide, tangent to the pin, and tighten the M4 screw on the extra stock. Bend the free length around the upper pin to open the first tip.
3. Install the left middle pin and make the counterbend until the first leg runs straight toward the bottom of the jig.
4. Insert the lower-left pin and make the first 90° bend across the bridge. Insert the lower-right pin and make the second 90° bend up the other leg. Check that the bridge midpoint stays centered.
5. Install the right middle pin, then the upper-right pin. Form the offset and flare at the second tip. Use smooth-jaw pliers for the tight bends. The removable lever can help wherever its head and pusher clear the pins, screw, and bench clamp. [Removable lever](../../wire-bender/lever.scad)
6. Loosen the wire clamp and lift out the wire. Seat the bridge in the flexure slot with a straight leg on each grip pad. Check pad contact, tip contact with your carabiner, and free return. Mark the final cuts, trim, and deburr.

For a new batch of wire, try a short bend first and check the shape after release. The jig sets a 3.50 mm centerline bend radius under load with the Ø5 mm pins. Springback can increase the relaxed radius and open the bend angles.
