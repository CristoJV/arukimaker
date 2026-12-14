# Development plan for a scream-like whistle

The printed 100 mm prototype sounds distinctly high-pitched to the builder and has little resemblance to a human scream. The next design should send the outlet forward beneath the counterpressure chamber, retain the underside opening, and lower the dominant sound modestly. The listening target is a chilling alarm scream from an adult woman. Choose a specific recording as the reference so the comparison captures its attack, spectral shape, and roughness.

**Recommended prototype.** Route D forward in the XZ plane and out through the bottom. Keep the 14 mm chamber diameter and increase the depth of B from **7 to 8.5 mm**. Use a smooth pharynx profile with a **5.4 mm primary throat**, one shallower rounded waist, and about **29 mm of passage from the primary throat to the outlet**, measured along the centerline. Build up to this combination in stages so a listening improvement can be traced to a particular change.

The combined prototype is now the default in OpenSCAD. It includes a **1.6 mm collision gap**, **0.3 mm** of upward jet aim, and rounded transitions at the inlet, jet, pressure chamber, and outlet. The test sequence below can be used to isolate the effect of each change after listening to the combined version. [Combined geometry and section](acoustic-core-report.md#combined-forward-outlet-prototype)

## What the printed reference geometry tells us

The inlet jet travels toward positive X and negative Z. The center of D's takeoff is at **X = +0.6 mm**, while the center of the base opening is at **X = −3.3 mm** in the raw design coordinates. The outlet therefore returns **3.9 mm toward the inlet** as it descends. The reference chamber is a horizontal blind dome. Its mouth is directly across from the jet, so a forward outlet needs to pass **beneath the dome** and preserve the lip around that mouth. [OpenSCAD designer](../aztec-whistle-core.scad) · [Reference outlet sections](../res/outlet-profile-comparison.svg)

For the first forward design, start with the base opening centered around **X = +14 mm** relative to the jet exit plane. Let D drop out of C through the existing takeoff, curve forward under B, then meet the flat underside. Keep the passage clear of B with a wall at least as thick as the selected body wall where the ducts run alongside one another. Keep the **9 × 12 mm** outlet opening for this comparison. With the inlet fixed and the ports **100 mm** apart, shifting the outlet to X = +14 mm moves the raw base up from about **Z = −38.9 to −27.6 mm**. Allow **up to 105 mm** of port spacing in the first test if the extra depth is needed for the bend and flare. Use Z = 0 for the underside in the assembled export.

## Lowering the pitch and adding roughness

A narrow, persistent spectral line would point to a stable whistle tone. A broad region of strong energy describes the spectral balance. Fast variations in amplitude contribute to roughness. Human alarm screams often contain strong modulation around **30–150 Hz**, so the experiment should measure both the spectrum and the time variation. [Human scream acoustics](https://doi.org/10.1016/j.cub.2015.06.043) · [Skull whistle spectrograms](https://www.nature.com/articles/s44271-024-00157-7/figures/2)

| Change | First trial | What to look for |
| --- | --- | --- |
| **Deeper counterpressure chamber B** | Set `counterpressure_depth` to **8.5 mm**. Keep the **14 mm** diameter, **4.5 mm** mouth, **1.2 mm** lip and collision gap, and **2.4 mm** jet. | The dome volume grows from about **0.72 to 0.87 cm³**. A fixed-neck Helmholtz estimate gives a resonance around **9% lower**. Use that as a starting hypothesis for B and measure what happens to the coupled whistle. A depth of **9.5 mm** is a second trial if the first shift is too small. |
| **Longer final flare in D** | Use **29 mm along the curved path** from the primary throat to the exit. | A quarter-wave reference moves from **3.30 kHz** at 26 mm to **2.96 kHz** at 29 mm. The actual peaks depend on the tube areas, bends, and acoustic loading. Check whether the outlet brings down the perceived brightness while keeping some energy in the **2–4 kHz** region. |
| **Gentle second waist in D** | Round the transitions at the **5.4 mm** primary throat. Place a broad **0.6–0.8 mm** inward bulge on one wall about **10–12 mm** farther downstream. Blend it over **5–7 mm** with a smooth curve. | The two area changes are inspired by constrictions and expansions in the vocal tract. Keep the second waist wider than the primary throat, with an equivalent diameter of at least **6.8 mm**. Compare the spectral envelope and the blowing effort directly against the single-throat control. |
| **Jet and collision coupling** | If a strong stable tone persists, test a **1.6 mm** collision gap against the **1.2 mm** reference. A later trial can move the jet aim **0.3 mm** in the center plane while keeping the gap fixed. | Small changes at C can alter the onset and steadiness of the oscillation. Listen for repeatable bursts or fluctuations at the same blowing pressure, and watch for a loss of reliable onset. |

Build the pharynx profile as a continuous passage with rounded area changes across the split plane. In `solid_core` the wall bulge is a shallow recess in the positive air volume. In `inverse` it becomes an inward bulge on the duct wall. A single rounded bulge is a practical first experiment. A second feature can be tested after the first one shows a repeatable benefit. The vocal-tract analogy gives a way to tune the spectrum. Roughness still has to come from the dynamics of the whistle itself. [UNSW voice acoustics](https://www.phys.unsw.edu.au/jw/voice.html)

## Print and test in this order

| Prototype | Change for this print | Decision |
| --- | --- | --- |
| **Printed control** | Record the whistle already made. Note whether it uses `plain` or `pharynx`, and record the joint seal and dimensions. | Locate the dominant line or broad peak and capture the starting timbre under repeatable blowing. |
| **Forward outlet** | Move the base exit forward and sweep D under B. Use the same outlet profile as the control, matching its cross-sectional areas and effective flare length as closely as the bend allows. | Continue when the core is continuous, the dome and outlet remain distinct beneath C, and the whistle starts reliably. Record any length difference introduced by rerouting. |
| **Deeper B** | Apply **8.5 mm** depth to B on the forward outlet design. | Prefer a modest downward shift. If a stable dominant frequency exists, target roughly **7–15% below the printed control** and retain reliable onset. |
| **Rounded pharynx** | First try the single throat and **29 mm** flare. Then add the shallow downstream waist to that same geometry. | Keep the waist if it brings the recording closer to the chosen scream in a matched-loudness comparison and the whistle remains easy to start. |
| **Collision adjustment** | Use the best outlet and B, then test the wider collision gap. Try the small jet-aim offset in a separate print if needed. | Favor repeatable roughness over increased brightness or a higher sound level alone. |

Before exporting, section the design through **Y = 0** and check the wall under B, the open path from C to D, and the opening at **Z = 0**. Render the `solid_core` assembled and in halves to check that each path is continuous. Render the `inverse` halves to check that the bulges and duct surfaces are visible from the parting plane. Measure the flare length along the bend and the constrictions across sections normal to the local flow.

## How to choose the winner

1. Make three short recordings per design at comparable medium blowing effort. Repeat at low and high effort for the finalists. Keep the microphone fixed at about **40 cm**, use the same gain and angle, seal the joint the same way, and leave the bottom exit clear. Use a steady test segment and save the attack as well.
2. Record mono WAV at **48 kHz** and use the same spectrogram settings for all takes. Compare the dominant frequency if one is stable, the energy around **2–4 kHz**, and the amount of time-dependent variation. To quantify roughness, compare the **30–150 Hz** energy in the amplitude envelope of the same audible band, for example **1–5 kHz**, over equal-duration steady segments.
3. Use copies matched in loudness for the listening comparison. Shuffle the takes alongside the reference and score **human-likeness**, **resemblance to the chosen alarm scream**, and **chilling quality** from 1 to 5. Keep the raw recordings to compare level and onset repeatability. Reject a result that only appears in one take or needs much more blowing effort.

If the single-throat version already shapes the spectrum and the recording still sounds like a steady whistle, prioritize the collision adjustment before adding more wall features. The verdict about resemblance to a human scream depends on the recordings.
