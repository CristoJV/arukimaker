# Acoustic core of an Aztec skull whistle

A **narrow air jet faces a blind chamber** next to an opening into the outlet bell. CT scans show four distinct regions. Frühholz and colleagues propose that jet-induced aspiration, interacting air streams, and turbulence generate the sound. Recordings of originals and replicas contain broadband noise with high-pitched components. Harder blowing can bring out the roughness. [2024 study](https://www.nature.com/articles/s44271-024-00157-7) · [Spectrograms](https://www.nature.com/articles/s44271-024-00157-7/figures/2)

![Schematic of the four acoustic regions and proposed airflow](../res/whistle-acoustics.svg)

## Archaeological references

| Specimen or site | What to look for |
| --- | --- |
| **Berlin, IV Ca 2621m** | Panel 1c shows a CT section and a drawing with a 0–4 cm scale. Use it to estimate proportions in that plane and locate the constriction where the blowing duct opens into the collision chamber. [Figure 1c](https://www.nature.com/articles/s44271-024-00157-7/figures/1) |
| **Berlin, IV Ca 2621u and 2621z** | Panel 1f compares the interior of **2621u** with a ceramic replica of **2621z**. The arrows show the proposed airflow. Panels 1b and 1d show the exterior profiles. [Photographs and sections](https://www.nature.com/articles/s44271-024-00157-7/figures/1) |
| **Tlatelolco, INAH 10-262662 and 10-263074** | The study includes recordings from two excavated whistles. The lab page has audio of an original and of a replica at three blowing pressures. [Study methods](https://www.nature.com/articles/s44271-024-00157-7) · [CAN Lab audio](https://caneuro.github.io/blog/2024/study-skullwhistle/#short-example-skull-whistle-sounds) |
| **Mazatepetl** | Velázquez Cabrera and Rivas Castro studied a ceramic fragment that could still produce sound. The illustrated account shows the fragment, a spectrogram, and a cross-section of an experimental model. It also reproduces José Luis Franco's drawings of the family of *air-spring aerophones*. [Mexicolore, images 2, 3 and 6](https://www.mexicolore.co.uk/aztecs/music/death-whistle) · [Acoustical Society of America abstract](https://doi.org/10.1121/1.3508553) |

The study describes skull whistles roughly **30–50 mm across**. In the full-size figure of 2621m, the 40 mm scale spans about 122 pixels. The longest visible dimension of cavity B spans roughly 40–45 pixels, or **13–15 mm in that section**. This gives a starting scale for prototyping. A faithful copy would also need the constriction dimensions, the gap between the facing openings, and the 3D cavity profiles. [Study](https://www.nature.com/articles/s44271-024-00157-7) · [Full-size figure with scale](https://media.springernature.com/full/springer-static/image/art%3A10.1038%2Fs44271-024-00157-7/MediaObjects/44271_2024_157_Fig1_HTML.png)

## How the interior could be formed in clay

CT scans show the cavities in the fired ceramic specimens. The exact tools and assembly sequence remain open questions in the consulted sources. Arnd Adje Both and ceramicist Osvaldo Padrón Pérez made clay replicas of the Berlin specimens and compared their interiors with CT scans. Velázquez Cabrera tested several methods on experimental models. [Replicas and CT scans](https://www.nature.com/articles/s44271-024-00157-7/figures/1) · [Velázquez Cabrera's experiments](https://www.mexicolore.co.uk/aztecs/music/death-whistle)

For a workshop replica, form the blind chamber and bell in wet clay with the interiors exposed. A smooth rod can form the blowing duct. Before joining the body with slip, aim the throat at the counterpressure chamber opening and clear excess clay from the outlet slot. This is a proposed workshop sequence based on the observed geometry.

## How the four regions connect

1. **A · Blowing duct.** The duct feeds air from the mouthpiece to a narrow throat that sets the jet's cross-section and direction. Keep the final throat and its alignment when adapting the exterior of the mouthpiece to a sculpture.
2. **B · Counterpressure chamber.** A roughly hemispherical cavity has a closed back and an opening facing the jet. The volume and size of the opening influence the pressure response.
3. **C · Collision chamber.** The space between the throat exit and B's opening is where the jet, entrained air and proposed return flow interact. The gap, alignment and side opening affect that interaction.
4. **D · Outlet bell.** The bell connects C to the outside. The parametric prototype opens through its base. An exterior sculpture can place the exit elsewhere if it preserves a clear passage from C.

The scans document the geometry. Venturi-related aspiration and recirculation are the study's interpretation of the airflow. The recordings let you compare the spectrum and timbre at different blowing pressures. [Section and proposed airflow](https://www.nature.com/articles/s44271-024-00157-7/figures/1) · [Spectrograms](https://www.nature.com/articles/s44271-024-00157-7/figures/2)

## What the reference STL shows

![Section of the original STL with the extracted core overlaid](../res/original-core-section.svg)

The [extracted reference core](../res/aztec-whistle-extracted-core.stl) measures approximately **27.5 × 69.4 × 67.2 mm** along the original axes. The section shows a rounded cavity separated from an annular passage by a thin partition. The comparison with the Berlin specimens is qualitative, and the blowing direction of the reference STL remains to be confirmed physically. [Original STL](../res/aztec-death-whistle.stl) · [Archaeological CT reference](https://www.nature.com/articles/s44271-024-00157-7/figures/1)

| Reference feature | Approximate size | Measurement |
| --- | ---: | --- |
| Upper opening | 215 mm² | Core section at Y = 124.017 mm, near the opening |
| Lower opening | 155 mm² | Main opening in a section at Z = 0.251 mm, near the base |
| Partition between chamber and annular passage | 0.71 mm | Measured along Z at X = 90.05 mm and Y = 94 mm, from Z ≈ 40.70 to 41.41 mm |

Those areas describe sections near the ends of the reference mesh. The centroids of those two sections are about **79 mm** apart. The parametric prototype uses a design target of **100 mm** between its inlet and outlet centers. To size the jet, measure the **narrowest throat section in a plane perpendicular to its axis**. The partition value is a local thickness useful for identifying a delicate area when working with clay.

## Using the OpenSCAD core designer

Open [aztec-whistle-core.scad](../aztec-whistle-core.scad) and use the Customizer. All linear dimensions are in millimeters.

- **`model = "solid_core"`** exports a positive pattern of the air volume. The default `solid_core_layout = "split_pair"` lays both halves cut-side down for printing. Use `half_a` or `half_b` to export one half, or `assembled` to export the complete air volume as a cutting tool for your own sculpture.
- **`model = "inverse"`** subtracts that same air volume from the outer body. Set `inverse_layout` to `split_pair`, `half_a`, `half_b`, or `assembled`. The two print halves have flat sides and face their channels upward. Half A has three alignment pins and half B has the mating sockets. For an acoustic test, seal the joint from the outside and keep the bottom opening clear.

| Customizer group | What you can change |
| --- | --- |
| **A · Blowing duct** | `inlet_length`, `inlet_diameter`, and `inlet_angle` set the straight inlet. `taper_length`, `jet_diameter`, and `minimum_jet_length` set the throat. |
| **B · Counterpressure chamber** | `counterpressure_diameter` and `counterpressure_depth` size the dome independently. Set the depth to half the diameter for a hemisphere. The facing aperture and lip thickness have separate controls. |
| **C · Collision chamber** | `collision_gap` sets the spacing along X between the facing openings. `jet_aim_offset` moves the jet vertically at the mouth of B. The cavity widens from `minimum_collision_diameter` as needed to clear both apertures. |
| **D · Outlet bell** | `bell_throat_width`, `minimum_bell_length`, `bell_exit_length`, and `bell_exit_width` set the passage and its opening at the base. The default `rounded_pharynx` uses `forward_exit_x`, `pharynx_flare_length`, `pharynx_neck_diameter`, and `secondary_waist_depth` to shape the forward outlet. |
| **Body** | `minimum_port_spacing` sets the minimum straight-line distance between the inlet and outlet centers. The base moves down as needed to fit the chosen outlet dimensions. |
| **Half alignment** | `alignment_pin_diameter`, `alignment_pin_length`, and `alignment_clearance` set the fit. Use `alignment_pins` to switch the registration features on or off. |

### Combined forward-outlet prototype

![Sections through the printed reference and the combined forward-outlet prototype](../res/forward-outlet-section.svg)

The default combines the four changes from the development plan. D drops from C, curves beneath B, and advances to **X = +14 mm** in the raw design coordinates before opening through the flat base. B is **14 mm** wide and **8.5 mm** deep. The jet diameter is **2.4 mm**, the collision gap is **1.6 mm**, and the jet is aimed **0.3 mm above the center** of the chamber mouth. The outlet uses a **5.4 mm primary throat**, a **0.75 mm rounded secondary waist** about **11 mm** downstream, and approximately **29 mm** of curved passage from the primary throat to the outlet. [Scream acoustics development plan](scream-acoustics-plan.md)

The inlet uses a **4.5 mm smooth taper** and a lightly rolled jet rim. B opens from a rounded lip into a bulb with a continuous shoulder and a curved blind end. C is an ovoid plenum connecting the jet, chamber mouth, and rounded takeoff of D. The takeoff widens gradually under B and blends into the throat. D uses continuous curves through both waists and a rolled rim at the base. The outer housing and mouthpiece lip are also rounded. These changes are intended to soften flow transitions. Their effect on the sound remains to be measured with the printed whistle.

The assembled mesh has **105.3 mm** between the centers of its ports, including the depth needed to clear B and fit the flare. The curved flare is about **29 mm** long. The rounded outlet measures **9 × 12 mm** across its widest points and opens at **Z = 0**.

The three registration points sit near the mouthpiece, the upper body, and the base. The default pins are **3.0 mm** in diameter and project **3.5 mm** from the seam. The blind sockets are **3.36 mm** in diameter through the straight portion, giving **0.18 mm radial clearance**, and end **0.45 mm** below the pin tips. The pin tips are rounded and the holes have flared entrances. Adjust `alignment_clearance` for the printed fit.

### Reference outlet profiles

![Sections through the plain and pharynx-inspired outlets](../res/outlet-profile-comparison.svg)

To reproduce the earlier **100 mm** test geometry, select `pharynx` or `plain` and set `inlet_length = 64`, `taper_length = 3`, `counterpressure_depth = 7`, `collision_gap = 1.2`, `jet_aim_offset = 0`, `pharynx_neck_diameter = 5`, `pharynx_flare_length = 26`, and `alignment_pins = false`. Those profiles return toward the inlet as they descend to the base.

The vocal tract shapes the spectrum of the sound made at the larynx. The corresponding experiment here puts the shaping element downstream of the jet and collision chamber. The `plain` profile has a continuous flare. The `pharynx` profile has a wider section followed by a **5 mm diameter, 3 mm long constriction** and a **26 mm final flare**. Both share the inlet, chambers, port positions, and outlet dimensions. [UNSW Voice Acoustics](https://www.phys.unsw.edu.au/jw/voice.html)

A simple quarter-wave reference, `f ≈ c/(4L)`, puts a **26 mm** section near **3.3 kHz** at room temperature. This sets an initial length for the experiment. The taper, end conditions, and interaction with the jet affect the actual spectral peaks. Human screams also exhibit roughness associated with rapid amplitude fluctuations around **30–150 Hz**. The passive flare shapes spectral balance. The roughness of the whistle depends on how its jet and cavities interact. [Vocal-tract resonances](https://www.phys.unsw.edu.au/jw/voice.html) · [Arnal et al., human scream acoustics](https://doi.org/10.1016/j.cub.2015.06.043)

Record the two assembled `inverse` profiles at the same microphone distance, angle, and recording gain. Use the same joint seal and leave the base opening clear. Compare the **2–4 kHz** region in spectrograms with identical settings, then listen for roughness across several steady takes at comparable blowing pressures. Change `pharynx_flare_length` to **22, 26, or 30 mm** to test how the spectral change moves. The two profiles have been checked as continuous 100 mm air volumes. Their acoustic effect remains to be measured with the printed prototypes.

The first printed whistle was high-pitched and sounded unlike a scream to the builder. The test series provides a way to compare the combined prototype against that recording and isolate individual changes if needed. [Scream acoustics development plan](scream-acoustics-plan.md)

Render with F6 before exporting an STL. Store local exports in the repository's ignored `stls/projects/aztec-death-whistle/` folder. The [source mesh](../res/aztec-death-whistle.stl), [extracted reference core](../res/aztec-whistle-extracted-core.stl), and the [left](../res/aztec-whistle-mold-a.stl) and [right](../res/aztec-whistle-mold-b.stl) reference molds are kept with the project resources and covered by the repository's [Git LFS rule](../../../.gitattributes). With Git LFS installed, run `git lfs install --local` from the repository root before staging the reference meshes.

### Making a different exterior shape

Build a solid sculpture around the air volume, then subtract the core in CAD. Place both openings at the new surface or extend the ends through it. Inspect the result in section to check that the partition is present and the openings reach the exterior.

### Building a test series

1. **Start with the A–B–C section.** Aim the throat toward the opening of B. Give C a clear path to D. Join the four air volumes at their intended connections. The remaining material forms the cavity walls. [Berlin section and airflow](https://www.nature.com/articles/s44271-024-00157-7/figures/1)
2. **Test one dimension at a time.** Try collision gaps of **0.8, 1.2, and 1.6 mm** with the same throat, chamber, and outlet. Once one gap produces a stable sound, vary the jet diameter or B's volume. Record at several pressures with the microphone in the same position. Compare the sound onset and the broadband noise and high-frequency peaks in a spectrogram. [Audio examples](https://caneuro.github.io/blog/2024/study-skullwhistle/#short-example-skull-whistle-sounds)
3. **Form the clay in accessible sections.** Splitting through the jet axis exposes the throat, lip and partition for cleaning before joining with slip. If clay surrounds a rigid core completely, the widened chamber traps it. A sacrificial wax core is another option if you can remove it before firing. Adjust wet dimensions using the linear shrinkage measured on a sample of the same clay.

## Images and recordings

- **Frühholz, S., Rodriguez, P., Bonard, M., Steiner, F., and Bobin, M. (2024).** *Psychoacoustic and Archeoacoustic nature of ancient Aztec skull whistles*. *Communications Psychology*. Includes CT scans, experimental reconstruction, and acoustic comparisons. [Article and DOI](https://doi.org/10.1038/s44271-024-00157-7) · [Full-size figure 1](https://media.springernature.com/full/springer-static/image/art%3A10.1038%2Fs44271-024-00157-7/MediaObjects/44271_2024_157_Fig1_HTML.png)
- **Roberto Velázquez Cabrera (2011).** *The ‘death whistle’*. José Luis Franco's drawings appear in image 2 and a section of the experimental model in image 3. [Article](https://www.mexicolore.co.uk/aztecs/music/death-whistle) · [Franco's drawings](https://www.mexicolore.co.uk/images-5/549_02_2.jpg) · [Experimental section](https://www.mexicolore.co.uk/images-5/549_03_2.jpg)
- **CAN Lab.** An original recording and replica examples at different blowing pressures. [Listening page](https://caneuro.github.io/blog/2024/study-skullwhistle/#short-example-skull-whistle-sounds)
- The local illustrations show the acoustic principle, the reference mesh, and the development of the outlets. [Schematic](../res/whistle-acoustics.svg) · [Core section](../res/original-core-section.svg) · [Reference outlets](../res/outlet-profile-comparison.svg) · [Forward outlet](../res/forward-outlet-section.svg)
