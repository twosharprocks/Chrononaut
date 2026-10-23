# Chrononaut: Welcome Aboard

A native Godot 4.7 prototype: fly the Minnow into Wayfarer, dock, wait for the bay door to close, disembark, and walk through the approved corridor to navigation. Select a nearby star and complete a relativistic round trip with delayed messages and an Earth reunion report.

## Round trip

Double-click **Round Trip.cmd** to start in the navigation room. Press **E** at the console, choose a destination and compare cruise caps of 0.5c, 0.8c or 0.99c. The forecast includes finite 1 g acceleration and braking; short trips may never reach the selected cap. The normal welcome menu also offers **Start in navigation / round trip**.

Click **Depart on round trip**. Earth-frame and ship clocks advance together according to the trajectory. Pause/resume, adjust playback speed, or use **Next event** (which advances then pauses). Read message send and receive timestamps, and send a status report back to Earth. Calculated Earth receipt is explicitly distinguished from an acknowledgement aboard. At the destination, choose an immediate return or a two-year stationary survey. Reunion shows elapsed times and fictional changes at home; compare another profile or return to the navigation room.

Clocks are elapsed Julian years since this mission's departure, not calendar dates. For Proxima at the 0.8c cap, immediate return takes 12.537 Earth years / 8.680 ship years; surveying adds two years to each. Messages follow light-ray interceptions along both legs. This slice uses an ideal flat-spacetime model with stationary endpoints and no fuel, stellar motion or gravitational time dilation. It runs at the navigation console; a walkable Earth destination and exploration at the target star are not yet built. Mission progress is currently in memory and resets when the application closes or another profile is chosen.

Double-click **Play Chrononaut.cmd** on this computer, or import `project.godot` into Godot and press F6 on `main.tscn` (F5 runs the project).

## Controls

| Action | Control |
|---|---|
| Thrust forward / backward | W / S |
| Strafe | A / D |
| Rise / descend in flight | Space / Ctrl |
| Steer / look | Mouse |
| Brake in flight / faster walking | Shift |
| Toggle flight assist | F |
| Dock, disembark, inspect console | E |
| Recover to approach / walking checkpoint | R |
| Pause and release mouse | Esc |

Fly through the open bay toward the marked berth. Release W to slow with assist, or hold Shift to brake. Dock within 5 metres at less than 2 m/s, pointing down the bay. E engages the clamps and bay-door closure sequence. Once transfer clearance appears, E disembarks. Follow the marked pedestrian lane and NAVIGATION signs through the corridor, approach the central console, and press E. Walking is 6 km/h; Shift runs at 12 km/h.

## Art and structure

Original low-poly Blender carrier and scout are in `art/chrononaut-ships.blend`, as separate scenes; the original default Blender scene was retained. Runtime uses `assets/carrier.glb` and `assets/scout.glb`. The art source is excluded from Godot import. `art/build_ships.py` and then `art/detail_ships.py` recreate the authored geometry in a fresh Blender file. The detailed source file is the ready-to-edit version.

The connected scene renders at native window resolution with 4x MSAA. The bay, passage and navigation share bevelled geometry, textured metal, reflection probes and neutral-white lighting based on the ISS general-illumination reference. `scripts/carrier_interior.gd` builds the new rooms using the same construction helpers as `scripts/corridor.gd`. The original Blender exterior and scout remain, with the carrier exterior fitted around the new interior; the original oversized rooms and collision layout are not loaded. The Blender source is preserved.

The passage has 1.8 m clear width, a 2.2 m ceiling, 6 m frame spacing and 28 m length. Navigation is 7 x 10 m with a 2.2 m ceiling. The docking bay is 16 x 36 m with a 7 m ceiling, sized around the scout's 7.8 m collision width. All three spaces connect continuously at deck level. `Walk Corridor.cmd` still opens the standalone art study.

`scripts/main.gd` assembles the scene and handles movement, interaction, navigation and an automated walkthrough. Run Godot with `--path <this folder> -- --smoke-test` to exercise real movement through docking and the connected walking route, reject excessive docking speed and wrong orientation, check the bay closure interlock, and choose a destination. Rendered runs save screenshots under `tests/`; headless runs skip images.

## Scope and science

This slice tests the physical layout, playable transitions and a native console-based round trip. Orbital transfers and the galaxy catalogue remain in the earlier browser science prototype. The chart is explicitly schematic; star distances are rounded values carried over from that prototype's catalogue snapshot. The decorative background stars are not a real sky survey.

Movement is in the carrier's local rest frame. Thrust changes velocity; braking and flight assist expend implicit thruster effort. The 22 m/s speed cap, simplified collision hulls, docking clamp correction and uniform walking gravity are gameplay approximations. Bay closure now gates disembarkation, but pressure equalisation is a timed state transition rather than a gas-flow simulation. There is no claim of a full spacecraft dynamics model or physically generated gravity in this interior.

## Creative direction to preserve

Current priority: correct mechanics and a coherent art direction. Humour and character writing are deferred; the prototype uses neutral operational messages. Earlier humour and secrets ideas may return later. See `ART-DIRECTION.md` for spacecraft research and the proposed visual and architectural rules.

Retain the long-term concepts: a small exploration craft docking with a larger interstellar home; distinct ship and Earth clocks; messages limited by light speed; real nearby stars and exoplanets with uncertainty; solar-system launch dates and gravity assists; black-hole retreats; consciousness uploads; life seeding; and explicitly fictional FTL branches. Sleeping does not itself cause time dilation. A docked scout shares the carrier's journey; never multiply its dilation twice. Speculative technology must be distinguished from established physics.

Next milestones: persistent mission saves, travel integrated with life aboard the walkable carrier, a richer Earth-return scene, and refinement of carrier/scout silhouettes and gravity layout.

## Journey verification

- `--headless --path <project> --script tests/relativity_test.gd`: 765 numerical comparisons, including analytic no-coast travel time, proper-time/velocity identity, phase continuity, light-ray intersections and parity with browser-generated fixtures.
- `--headless --path <project> -- --journey-test`: navigation to departure, signal receipt/reply, destination choice, reunion, pause and compression invariance, and navigation return. Omit `--headless` to save rendered preview/message/reunion screenshots in `tests/`.
- Existing `-- --smoke-test` still exercises flight, docking interlocks and the connected walking route through destination selection.

These are model and integration checks, not independent scientific certification. `scripts/relativity.gd` contains the model; `scripts/journey_console.gd` contains presentation and authored scenario events.
