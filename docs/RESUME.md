# Resume Chrononaut

**Parked: 23 October 2026.** Preserve this baseline; do not treat a pending roadmap item as completed. The root README is the current public description. Older design documents are historical references.

## First session on the new PC

1. Copy the complete transfer folder from USB to a local drive. Run its `Verify-Transfer.ps1` before changing files.
2. Open the `Chrononaut/` folder as the development checkout. It contains the public source and local Git history. The separate bundle can reconstruct that history offline.
3. Install Godot 4.7.2 standard, Python 3 and Node.js if running tests. Install Blender if editing spacecraft; the asset session used Blender 5.2.2 LTS. These tools are not bundled. The last native renderer was Compatibility/OpenGL on Intel Iris Xe.
4. Import `godot/chrononaut/project.godot`; Godot rebuilds `.godot` caches. Start from navigation and complete a round trip, then try the approach/docking/walking route.
5. Run the checks below. Only then branch for new work. The preserved original backup is recovery material, not the default working copy.

No personal vault, Google Drive mount, Codex workspace location, MCP server or ChatGPT subscription is needed to run the project. Any AI/MCP setup on the new PC is optional development tooling and should be configured there, rather than copying account credentials.

## Verification

From the repository root, with executable names available on PATH:

```sh
python tools/verify_snapshot.py
godot --headless --path godot/chrononaut --editor --import --quit
godot --headless --path godot/chrononaut --script tests/relativity_test.gd
godot --headless --path godot/chrononaut -- --journey-test
godot --headless --path godot/chrononaut -- --smoke-test
node --test sites/chrononaut/tests/math.test.mjs sites/chrononaut/tests/mission.test.mjs
```

The source manifest verifies the frozen snapshot; after editing, changed-file reports are expected. Numerical tests cover 765 comparisons plus causal/ordering assertions. Journey integration covers navigation, signal delivery/reply, survey choice, reunion, pause and time-skipping invariance. The longer smoke test exercises actual flight and walking collisions. Remove `--headless` from the journey test to refresh screenshots. The packaged screenshot baseline comes from the 19 October rendered tests.

## Current design decisions

- Scout Minnow docks with carrier Wayfarer; the large craft is the interstellar home.
- Native 3D flight plus first-person interiors. A's angular geometry with B's materials/lighting is the selected style.
- Corridor: 28 m long, 1.8 m clear width, 2.2 m ceiling, frames about 6 m apart.
- Walk 6 km/h; run 12 km/h. One Godot unit is one metre.
- Bay: 16 × 36 × 7 m. Navigation: 7 × 10 × 2.2 m.
- Neutral-white lighting follows a 4500 K ISS general-mode reference; the renderer uses an RGB approximation.
- Humour and secrets are deferred. The former secret interaction is not part of the current integrated route.

## Where to work

- `scripts/main.gd`: scene assembly, flight, walking, docking, navigation entry and integration tests.
- `scripts/carrier_interior.gd`, `scripts/corridor.gd`: procedural connected spaces and materials.
- `scripts/relativity.gd`: native trajectory, proper-time and Earth-signal interception calculations.
- `scripts/journey_console.gd`: mission playback, messages, survey choice and reunion report.
- `art/chrononaut-ships.blend`: editable source. GLBs in `assets/` are the runtime models. Interiors are procedural Godot geometry, so changing Blender alone does not redesign them.
- `sites/chrononaut/dist/math.js`, `mission-model.js`: earlier scientific reference. `dist/` is hand-authored runnable source, not a disposable build folder.

Paths starting with `scripts/`, `art/` or `assets/` above are relative to `godot/chrononaut/`.

## Known boundaries

Mission state is in memory only. Resetting a profile or closing the program loses it. Native Earth reunion is a report, not a new walkable environment. Navigation has three rounded distances and a schematic chart; the measured catalogue and orbital planner remain browser-only. Black holes, uploads, FTL, life seeding, dynamic societies, stellar motion and engineered spin/thrust gravity are unimplemented. Uniform local gravity, assisted capped flight and timed bay pressure remain approximations.

Prioritise save/load, gameplay aboard during transit, a stronger return experience and destination inspection. Settle the carrier's gravity architecture before adding many rooms. Keep astronomical coordinates separate from metre-scale local physics. Never conflate a distant event with receipt of its light, or apply an extra dilation factor to a docked scout.

## Recovery material

The USB folder includes an original-workspace ZIP with the pre-packaging native/browser trees, editor caches, browser Git history, Blender backup, earlier deployment archives and project-specific notes. It is deliberately separate from the public repository. The curated checkout has portable launchers and clarified historical docs; the original ZIP preserves the laptop state unchanged. Extract recovery material into a new directory, not over the working checkout.
