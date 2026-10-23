# Chrononaut

**Explore the stars. Return to a different time.**

Chrononaut is an early space-exploration game about relativity, delayed communication and the futures we choose to enter. A small exploration craft docks with a larger interstellar carrier—a walkable home for journeys during which years aboard and years on Earth can diverge.

**Status: parked development snapshot · 23 October 2026.** Development is paused pending a move to a more capable PC. This repository preserves the playable prototype, editable assets, science workbench and design work. It is not a finished game, a complete galaxy simulation or a production release.

![The connected carrier corridor, rendered in Godot](godot/chrononaut/tests/connected-corridor.png)

*Actual Godot prototype. Angular industrial geometry, metal surfaces and neutral-white lighting are the approved interior direction.*

## Playable today

### Godot carrier and round trip

- Fly the **Minnow** into the **Wayfarer**, approach at a safe speed and alignment, dock, wait for bay closure and disembark.
- Walk through the connected docking bay, corridor and navigation room.
- Choose Proxima Centauri, Barnard's Star or Epsilon Eridani and compare cruise caps of 0.5c, 0.8c or 0.99c.
- Complete a console-based outbound and return journey with finite acceleration and braking, separate Earth/ship clocks, delayed incoming messages and outgoing status reports.
- Return immediately or spend two years surveying. Reunion reports elapsed time and authored changes on Earth.
- Pause, compress time or skip to the next event without changing the underlying trajectory or signal timings.

The walkable ship and console journey are connected. Travel currently takes place in the console interface; an explorable destination, Earth arrival environment and persistent saves are not implemented.

![Round-trip reunion report, rendered in Godot](godot/chrononaut/tests/journey-reunion.png)

### Browser Flight Lab

The earlier browser prototype remains useful as a separate science sandbox:

- Dated Earth–Mars transfer searches using cached planetary ephemerides for 2026–2047.
- Direct routes compared with sampled Jupiter-assisted trajectories to outer planets, including arrival speed and powered-flyby costs.
- A rotatable neighbourhood of catalogued exoplanet hosts within 100 parsecs, with source metadata and explicit distance corrections. The surrounding Milky Way is schematic.
- Relativistic flight comparisons and **The Yellow Line**, an earlier pixel-art narrative round trip with delayed letters, reunion and browser-local saves.

These orbital and catalogue tools have not yet been integrated into the native Godot navigation room.

## Run it

### Native game

1. Install **Godot 4.7.2 standard** (the tested version; no .NET edition required).
2. Clone/download this repository and import `godot/chrononaut/project.godot` in Godot. Allow the first asset import to finish, then press **F5**.
3. Choose **Start in navigation / round trip**, press **E** at the console, choose a star and depart. Alternatively, begin with the flight-and-docking approach.

Windows launchers in `godot/chrononaut/` support `GODOT_EXE`, a `godot`/`godot4` command on PATH, or a WinGet installation. **Round Trip.cmd** starts in navigation; **Play Chrononaut.cmd** opens the main scene; **Walk Corridor.cmd** opens the standalone art study. They do not install software.

From a terminal, with Godot available as `godot`:

```sh
godot --path godot/chrononaut --editor --import
godot --path godot/chrononaut -- --navigation
```

WASD moves; mouse steers/looks; E interacts; Esc pauses. In flight, Space/Ctrl changes altitude, Shift brakes and F toggles assistance. On foot, Shift runs. R recovers to a checkpoint.

### Browser workbench

With Python 3 installed, run from the repository root:

```sh
python -m http.server 8770 --bind 127.0.0.1 --directory sites/chrononaut/dist
```

Open <http://127.0.0.1:8770> for Flight Lab, or <http://127.0.0.1:8770/play.html> for The Yellow Line. Use HTTP rather than opening HTML files directly. The included data snapshots allow offline operation; refreshing the data requires internet access.

Blender is only needed to edit/rebuild the spacecraft assets. The game loads the included GLBs, so Blender and MCP plugins are not required to play. The authored `.blend` file and generation scripts are included; the development environment used Blender 5.2.2 LTS. Node.js is needed only for the browser model tests. No ChatGPT subscription or API key is required to run either prototype.

## Scientific scope

The native journey uses **flat spacetime, stationary endpoints and ideal 1 g proper acceleration**, coasting if the selected cap is reached and braking to rest. It compares traveller proper time with time in the Earth reference frame. Received news is delayed by light propagation along the moving ship's trajectory. A docked scout shares the carrier's journey; its dilation is not applied twice.

For Proxima at a 0.8c cap, an immediate round trip takes approximately **12.537 Earth years / 8.680 ship years**. A two-year stationary survey adds two years to both. Distances are rounded, and years are Julian years of 365.25 days.

Fuel, engineering feasibility, shielding, stellar motion and gravitational time dilation are outside this model. Local walking uses uniform gravity; flight assistance, collision hulls, docking correction and timed pressure clearance are prototype approximations. The orbital workbench uses sampled patched-conic solutions, not globally optimal mission designs. Catalogue membership does not establish habitability. Fictional messages and societies are labelled scenario content.

The code is tested within these assumptions; it has not received independent scientific certification. See [model and data provenance](docs/PROVENANCE.md).

## Direction and ambitions

The long-term aim is to make time differences tangible through exploration, communication, relationships and returning home. The carrier provides continuity while the outside world changes.

Retained future ideas include black-hole retreats, uploaded consciousness, generation ships overtaken by later expeditions, DNA archives and life seeding, and diverging far-future societies. FTL travel and hyperspace communications would be explicit fictional branches with declared causal rules, separate from the sublight baseline.

The visual direction has evolved beyond the original 32-bit proposal: angular industrial forms, convincing materials, neutral-white lighting and readable spatial depth. *Interstellar* and *The Expanse* are design references for functional spacecraft, not sources of copied assets. Humour, engaging characters and secrets remain possible later additions; mechanics and art direction currently take priority.

## Resume priorities

1. Reproduce the tests and playable flow on the new PC; measure rendering performance.
2. Add persistent mission saves and connect the journey to activity aboard the walkable carrier.
3. Develop a recognisable Earth-return scene and one meaningful mission decision with consequences.
4. Integrate sourced destination inspection; decide where the orbital workbench fits.
5. Resolve the carrier's gravity layout and refine exterior/scout assets.
6. Add one carefully specified speculative scenario after the baseline loop is convincing.

See [RESUME.md](docs/RESUME.md) for the handoff, known limitations and verification commands. Development remains parked until explicitly resumed.

## Repository map

| Path | Contents |
|---|---|
| `godot/chrononaut/` | Native game, scenes, scripts, GLBs, Blender source, art studies and test captures |
| `sites/chrononaut/` | Browser workbench, data snapshots, narrative prototype and scientific tests |
| `docs/` | Current handoff, provenance and historical design records |
| `tools/` | Source-manifest verification |
| `source-manifest.json` | File sizes and SHA-256 hashes of this publication snapshot |

## Sharing and attribution

This is an AI-assisted development snapshot created for **TwoSharpRocks**. AI tools assisted with code, procedural assets, documentation and concept imagery. The two style-study images are aspirational generated concepts, not screenshots; the images above are actual Godot captures.

No additional open-source licence has been selected for the project's original code or art in this initial snapshot. Public visibility is not a declaration that all assets share a permissive licence. See [PROVENANCE.md](docs/PROVENANCE.md) for the external data sources and the pending licensing decision. Referenced games, books and films are inspirations; Chrononaut is not affiliated with them.
