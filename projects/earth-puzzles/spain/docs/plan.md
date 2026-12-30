# Spain puzzle plan

Stop after each checkpoint and wait for approval to start the next phase.

## 1. Map and scale

Project Spain and neighboring land in Equal Earth on a 220 mm square.
Give the Balearics one carrier and place both Canary provinces in a 16:9
inset at the lower right. Mark the city borders on square carriers.
Plan equal base tiles for larger maps.

**Checkpoint** — Inspect the full-size proof. Verify 50 provinces, two
autonomous cities, five surrounding pieces, clear carrier edges and a
2 × 2 layout at 440 mm.

## 2. Land and sea relief

Use cached Copernicus DEM GLO-30 tiles for land and the GEBCO 2026 grid
for water. Sample both on the same projected grid, with a separate placement
for the Canary inset. Include neighboring land and the coast inside both city
squares. Convert elevation and depth into whole print layers and reserve a
minimum solid base.

**Checkpoint passed** — The 220 mm proof has 57 pieces. With proportional
relief, both frames use 0.087772 layers per 100 m. The 0.2 mm layers give 0.6 mm of elevation and 0.8 mm of
depth. The total relief is 4.4 mm with the 3 mm base. Solving for one
layer per 500 m gives a 501.298 mm square. Three layers per 100 m require
a 7,519.474 mm square.

The original fixed-layer test used a shared sea level at 33 mm above the bottom. The highest sample is 3,641.1 m near
Teide and the deepest is 5,079 m in the Atlantic. With three 0.2 mm layers
per 100 m, the total is 3 mm of base plus 30 mm of depth and 21.6 mm of
elevation. The 500 m test gave 13.4 mm overall with a 3.2 mm base.

The Teide sample matches the Copernicus overview at 28.27204° N,
16.64210° W. The deep sample matches GEBCO at 45.04873° N, 9.38816° W.
On the Gulf of Cádiz shelf at 36.5° N, 6.5° W, GEBCO gives −54 m and
EMODnet gives −54.2 m. At 36.1° N, 6.9° W, the values are −699 m and
−698.6 m respectively.

### Sources

- [Copernicus DEM GLO-30](https://registry.opendata.aws/copernicus-dem/)
  is a global surface model at one arc-second spacing, with EGM2008
  heights. The default map reads the 8× overview at eight arc-seconds.
- [GEBCO Bathymetric Compilation Group 2026](https://doi.org/10.5285/4f68d5c7-45eb-f999-e063-7086abc036fa)
  provides the GEBCO_2026 Grid at 15 arc-seconds. Elevations generally
  refer to mean sea level, with local differences in shallow water.
  The model treats both source datums as a shared zero for printing.
- [EMODnet Bathymetry](https://ows.emodnet-bathymetry.eu/wcs?service=WCS&request=GetCapabilities&version=2.0.1)
  provides the comparison grid at 1/16 arc-minute spacing. Its depths
  refer to Lowest Astronomical Tide. The comparison checks local agreement
  without correcting the difference between vertical datums.

## 3. Print and retention

Print Spain as 50 provinces and two autonomous cities. Integrate the seabed
and neighboring countries into the base. Omit detached fragments that
cannot form a printable body and keep the exposed mainland seat flat. Use a pair of opposed disc magnets
or a printed press-fit pin for each piece. Use a hollow locator and a coastal
lip to resist sliding and rotation. Engrave names on the underside
where space allows. Use rear release holes and butterfly keys for tiled bases.

**Earlier digital checkpoint** — The 220 mm set contains 52 removable
pieces, one base and two test seats. All 55 binary STLs were read back as
single closed solids with positive volume. All 52 magnet pockets and
52 steel recesses fit a 3 mm disc. The 52 hollow guides fit their sockets
with at least 0.2 mm nominal clearance per side. The mainland uses one
shared seat at 2.4 mm below sea level. The default 1.2 mm rim only raises
exposed coast and carrier edges. The proportional assembly measures 220 × 220 × 8.2 mm,
including 3.8 mm of extra backing for the deepest magnet pocket. The
exported base covers all 353,280 tested interior samples at the common
seat height of 5.2 mm. The remaining mainland features are the magnet
recesses and hollow guides.

A 440 mm test at 0.4 mm pitch produced four closed 220 mm square tiles
and a printable key for eight joints. The [bill of materials](bom.md)
covers the default map.

**Earlier four-plate checkpoint** — The 680 mm map uses four 340 mm cores with
10 mm integral tabs. The 58 STL files include four base tiles, 52 removable
pieces and two test seats. The largest tile is 350 × 350 mm. The eight
side joints have 0.4 mm nominal clearance. The closest guide centre lies
4.6 mm from an internal seam. All 52 names fit horizontally on the parts.
The 200 m strata use a single 0.2 mm layer, giving 3.6 mm of elevation,
5 mm of seabed depth and 15 mm of assembled height.

**350 mm checkpoint** — The four-plate map uses the same horizontal scale
in both frames. Each 175 mm core has 15 mm tabs and the largest plate
measures 190 × 190 mm. Each 100 m stratum uses one 0.2 mm layer. The
finished assembly measures 24.6 mm. Land starts at level zero and the
shallowest water is one layer below it. The coast follows the GISCO
outline, with a 0.2 mm minimum step on the 350 mm map.
The 52 names have at least 1 mm clearance from the magnet recesses.
The eight joints have 0.4 mm clearance and the closest guide centre
lies about 4.6 mm from an internal joint.

**Physical checkpoint pending** — Print the finished Las Palmas part
and its narrow test strip, then the two rounded joint coupons. Test the
magnetic pair and optional pin separately. Check vertical retention with
the magnets and release before printing the full base. See the [print guide](guide.md).
