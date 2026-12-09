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

```sh
openscad -D 'part="sprocket"' -o sprocket.stl infinity_fidget.scad
openscad -D 'part="base"'     -o base.stl     infinity_fidget.scad
openscad -D 'part="fit_test"' -o fit_test.stl infinity_fidget.scad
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

### Size: palm-sized (40 links, 18 teeth)

About 112 × 53 × 23 mm. The numbers below assume 25H chain (overall width
about 8.4 mm) and 1.5 mm of clearance at the crossing.

| Links | Teeth | Length | Tilt  | Twist per link | Sideways entry |
| ----- | ----- | ------ | ----- | -------------- | -------------- |
| 40    | 18    | 112 mm | 19.3° | 4.2°           | 11.3°          |
| 46    | 18    | 134 mm | 17.3° | 2.7°           | 7.4°           |
| 52    | 18    | 154 mm | 16.7° | 2.1°           | 5.7°           |
| 46    | 22    | 121 mm | 18.3° | 4.0°           | 13.2°          |
| 52    | 22    | 144 mm | 14.9° | 2.3°           | 7.7°           |

_Alternatives:_ a longer chain (the easiest way to reduce the sideways
angle), or larger sprockets (less tilt, but a larger sideways angle unless
the chain also gets longer).

### Chain: bought ANSI 25H roller chain

25H is cheap and widely available, and the model's sprockets are built
around its dimensions. Its downside is width: about 8.4 mm across the pin
heads, so the crossing needs a lot of separation and therefore a lot of
tilt. 25H probably also tolerates less twist and sideways flex than this
layout asks of it.

_Alternatives:_

- **Standard 25 chain:** slightly narrower (about 7.9 mm), so slightly less
  tilt.
- **Bicycle chain:** built for sideways flex, but the 1/2" pitch makes
  everything much bigger.
- **3D-printed chain:** joints can be given deliberate twist and sideways
  play, and the chain can be made thinner. Only worth doing if 25H proves
  too stiff, or for looks.
- **O-ring or round belt on pulleys:** trivial to cross. Useful as a quick
  prototype of the layout, but it loses the chain aesthetic.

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
are about 2.8 mm thick, with 45° chamfers on the tips to help a chain that
arrives at an angle lead in.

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

- [ ] **Chain flex test.** Hold about 8 links of the actual 25H chain and
      measure how far it twists and bends sideways. Pick the link count from
      that.
- [ ] Measure the actual chain (overall width, plate height, roller
      diameter) and update the chain parameters.
- [ ] Print `fit_test`, then tune `brg_bore` and `post_d`.
- [ ] Print a first assembly and check the crossing clearance and chain
      tension.
- [ ] Decide whether the sprockets need a finger grip or other features on
      the front face.
- [ ] If 25H is too stiff, design a printed chain with extra joint play.
