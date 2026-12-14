# Infinity Chain Fidget

A 3D-printed fidget toy with two sprockets mounted side by side on a base
plate, and a roller chain running around them in a figure-8 (infinity)
loop. The sprockets don't touch. Each one tilts a little off the base plane,
one forwards and one backwards, so the two runs of chain pass one in front of
the other where they cross in the middle. Spin one sprocket and the other
turns the opposite way.

The model is a single parametric OpenSCAD file: `infinity_fidget.scad`.

## Using the model

Open `infinity_fidget.scad` in OpenSCAD and use the Customizer panel, or
pass parameters on the command line. The `part` parameter selects what to
show or export:

| `part`     | What it is                                          | Print notes                   |
| ---------- | --------------------------------------------------- | ----------------------------- |
| `assembly` | Everything, plus a see-through outline of the chain | View only                     |
| `assembled_stl` | Base and both sprockets in place, no bearings, with a box marking each chain link (`show_link_boxes`) | View/share only, not printable |
| `sprocket` | One sprocket with a 608 bearing pocket              | Print 2, back (lip) face down |
| `base`     | Base plate with two tilted pedestals and posts      | Flat, no supports             |
| `fit_test` | A bearing ring and a post for tuning press fits     | Print this first              |
| `chain_test` | Three short printed-chain strips at different tolerances, each labelled with its pin clearance | Print in place as laid out (links on edge), no supports |

```sh
openscad -D 'part="sprocket"' -o sprocket.stl infinity_fidget.scad
openscad -D 'part="base"'     -o base.stl     infinity_fidget.scad
openscad -D 'part="fit_test"' -o fit_test.stl infinity_fidget.scad
openscad -D 'part="chain_test"' -o chain_test.stl infinity_fidget.scad
openscad -D 'part="assembled_stl"' -o assembled.stl infinity_fidget.scad
```

Each run prints a summary to the console: centre distance, overall size,
tilt, separation at the crossing, twist along each free run, and the
sideways angle where the chain meets each sprocket.

### Assembly

1. Print `fit_test`. Adjust `brg_bore` and `post_d` until a 608 presses in
   and on firmly.
2. Press a bearing into each sprocket from the front until it seats against
   the lip.
3. Loop the chain over both sprockets in a figure-8.
4. Press both sprockets onto their posts together.
5. If the chain is too tight or too loose, change `centre_adjust` and
   reprint the base.

## How the geometry works

The model uses these axes: x runs along the line between the sprocket
centres, y is up, and z points towards the viewer.

- **Tilt axis.** Each sprocket tilts about the x axis. Sprocket A's top
  leans forwards and sprocket B's top leans backwards. By symmetry, each
  run of chain then stays at a constant depth, one in front of the centre
  and one behind it. Tilting about the x axis separates the runs more than
  tilting about any other axis.
- **Tilt angle.** The model solves for the smallest tilt that separates the
  two runs at the crossing by at least the chain's overall width plus
  `crossing_clear`.
- **Centre distance.** The model solves for the centre distance that makes
  the loop exactly `chain_links` pitches long: two straight runs, plus one
  pitch for each tooth wrapped on each sprocket.
- **Twist.** Along each free run, the chain twists from one sprocket's
  orientation to the other's. The total twist depends only on chain width
  relative to sprocket size. A longer chain spreads it over more links.
- **Sideways entry angle.** Each run meets its sprocket at a sideways angle.
  With flat sprockets this can't be designed away: a straight run with no
  sideways angle would have to lie in both sprocket planes, and two
  different runs can only do that if the sprockets are coplanar. The angle
  is roughly the separation at the crossing divided by the length of the
  free run, so a longer chain reduces it. **This is the main risk.**

## Current decisions

### Size: palm-sized (34 links, 14 teeth)

About 124 × 53 × 22 mm (base outline). The numbers below assume the
printed chain (8 mm pitch, 7.2 mm wide) and 1.5 mm of clearance at the
crossing.

| Links | Teeth | Length | Tilt  | Twist per link | Sideways entry |
| ----- | ----- | ------ | ----- | -------------- | -------------- |
| 32    | 14    | 115 mm | 16.8° | 4.4°           | 9.3°           |
| 34    | 14    | 124 mm | 15.9° | 3.6°           | 7.7°           |
| 36    | 14    | 133 mm | 15.5° | 3.1°           | 6.6°           |
| 40    | 14    | 151 mm | 15.0° | 2.5°           | 5.3°           |

The default printed joint can rock about 6.5° (see below). The sideways
bend at entry is spread over the first two or three joints of each run, so
34 links should be comfortable and 32 is borderline.

_Alternatives:_ a longer chain (the easiest way to reduce the sideways
angle), or larger sprockets (less tilt, but a larger sideways angle unless
the chain also gets longer).

### Chain: 3D-printed, print-in-place, roller-chain style

Roller-chain look, with links alternating between outer links (plates and
pins) and inner links (plates and bushings). The whole loop prints in one
piece with no connecting link needed.

- **Printed on edge.** Each link stands on its plates with the pins lying
  horizontal. Every link starts on the bed, nothing prints in mid-air, and
  the pins' layer lines run along the pins (their strong direction).
- **Deliberate play.** Radial clearance between pin and bore (`pc_clear`)
  and gaps between inner and outer plates (`pc_gap`) let each joint rock
  sideways and twist. With the defaults (0.4 / 0.4), the plate gaps limit
  rock to about 6.5°, and the bore would allow about 10°.
- **Thinner than 25H.** 7.2 mm wide instead of 8.4 mm, which cuts the tilt
  and the sideways bend.
- **Printed pins** (3 mm) to start. Metal pins (cut 2 mm steel rod or dowel
  pins) are the fallback if printed pins wear or snap.

_Rejected:_

- **ANSI 25H roller chain** (bought and tested): far too little twist and
  almost no sideways bend. A crossed loop needs both.
- **Ball chain:** flexes in every direction and is easy to drive, but it's
  not the look we're after. Its standard connector is also wider and longer
  than a ball, so the wheels would have to let it pass.
- **Bicycle chain:** built for sideways flex, but the 1/2" pitch makes
  everything much bigger.
- **Side-bow chain:** industrial chain designed to bend sideways, but not
  made at this size.
- **O-ring or round belt:** trivial to cross, but loses the chain look.
  Still useful as a quick test of the layout.

_Alternatives still open:_ ball-and-socket links (flex in every direction,
but weaker, harder to print and less chain-like).

### Bearings: 608 skate bearings

Each sprocket has a press-fit pocket with a lip behind it that bears on the
outer race. A printed post presses into the inner race, and a narrow
shoulder touches only the inner race. Pressing on a sprocket loads it
through the lip, bearing and shoulder.

_Alternatives:_ printed plain bushings on printed axles (cheaper, but they
won't spin freely), or an M8 bolt through each bearing instead of a printed
post (stronger, and the sprockets can be removed).

### Sprocket tooth form

Teeth are ANSI-style: seat radius from the roller diameter, ANSI outside
diameter, and flanks shaped as arcs centred on the neighbouring seat. They
are 2.0 mm thick (a little under the 2.4 mm gap between the printed chain's
inner plates), with 45° chamfers on the tips to help a chain that arrives at
an angle lead in.

_Alternatives:_ thinner teeth or larger chamfers, to tolerate more sideways
angle at entry.

### Mounting: fixed pedestals on a flat base

The pedestals are tilted and their height is calculated so the chain clears
the base by `plate_clear`. Chain tension is set by the centre distance
(`centre_adjust`), so changing it means reprinting the base.

_Alternatives:_ a slot for one post, or an eccentric post, to adjust
tension without reprinting. A spring-loaded idler isn't practical here
because both runs are working runs.

### Tool: OpenSCAD

The model is fully parametric: tilt, centre distance and pedestal height
are all derived from the inputs. _Alternatives:_ CadQuery or Fusion 360.

## Open questions and next steps

- [x] ~~Flex test of 25H chain~~: too stiff, so we switched to a printed chain.
- [ ] Find out which printer the library has (model, nozzle, bed size).
- [ ] **Print `chain_test`.** Check that every joint is free straight off
      the bed, then twist and bend each strip by hand. Pick the loosest
      clearance that still feels like chain rather than rattling, and set
      `pc_clear` and `pc_gap` from it.
- [ ] Add a `chain` part that prints the full closed loop (laid out as an
      oval to fit the bed).
- [ ] Print `fit_test`, then tune `brg_bore` and `post_d`.
- [ ] Print a first assembly and check the crossing clearance, chain
      tension, and how the chain runs over the sprockets.
- [ ] Decide whether the sprockets need a finger grip or other features on
      the front face.
