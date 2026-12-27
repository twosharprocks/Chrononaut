# Resume Chrononaut

**Parked 27 December 2026.** Wait for an explicit request to resume feature work. Start with the [December design decisions](DIRECTION.md) and [playable baseline](../README.md). Earlier ship, engine and roadmap choices are open to review.

## First session in 2027

Review the [parallel OpenExploration milestones](DIRECTION.md#parallel-development-with-speleonaut) with Speleonaut’s plans. Keep separate work sessions and resume each project only when requested. Use the Kepler study to compare VR scale and orientation with the proposed underwater chamber before selecting shared technology.

1. Inspect Git status, branch, remote and changes since the October tag. Preserve newer work. Review the distribution boundaries and open licensing questions before accepting contributions.
2. Review the [Kepler geometry](kepler/geometry.svg) alongside the [station studies](DIRECTION.md#kepler-and-the-moon). Confirm the engine and scope with the project owner.
3. Proposed first experiment: walk the rotating deck, release a ball, approach the hub and compare with lunar gravity. Check crew orientation, trajectory and camera comfort before committing to a larger environment.
4. Re-run the relevant baseline checks before changing behaviour. The existing prototype passed import, numerical, integration, smoke and browser tests on the second development PC with Godot 4.7.2. Blender 5.2.3 LTS was available there.

## Frozen baseline and verification

The source manifest records the 94 files of `v0.1.0-parked.20261023` at `26ba783716a6b9cf6c83590f8fec33d7036b53f1`. Run the following from the repository root to verify that version in a separate checkout. Choose an unused destination.

```sh
git worktree add --detach ../chrononaut-october v0.1.0-parked.20261023
python ../chrononaut-october/tools/verify_snapshot.py
```

On December main the verifier reports intentional differences in AGENTS.md, README.md and docs/RESUME.md. Inspect changes with `git diff v0.1.0-parked.20261023 --stat`. The verifier checks only files listed in the manifest.

Run these checks on the working version from the repository root with Godot available as `godot`.

```sh
godot --headless --path godot/chrononaut --editor --import --quit
godot --headless --path godot/chrononaut --script tests/relativity_test.gd
godot --headless --path godot/chrononaut -- --journey-test
godot --headless --path godot/chrononaut -- --smoke-test
node --test sites/chrononaut/tests/math.test.mjs sites/chrononaut/tests/mission.test.mjs
```

Numerical tests cover 765 comparisons plus causal/ordering assertions. Journey integration covers navigation, signal delivery/reply, survey choice, reunion, pause and time-skipping invariance. The longer smoke test exercises actual flight and walking collisions. Remove `--headless` from the journey test to refresh screenshots. The packaged screenshot baseline comes from the 19 October rendered tests.

## October prototype reference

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

Keep astronomical coordinates separate from metre-scale local physics. Never conflate a distant event with receipt of its light, or apply an extra dilation factor to a docked scout.

## Recovery material

The USB folder includes an original-workspace ZIP with the pre-packaging native/browser trees, editor caches, browser Git history, Blender backup, earlier deployment archives and project-specific notes. It is deliberately separate from the public repository. The curated checkout has portable launchers and clarified historical docs; the original ZIP preserves the laptop state unchanged. Extract recovery material into a new directory, not over the working checkout.
