# Chrononaut

**Explore the universe. Decide what knowledge should outlive you.**

Chrononaut is a space exploration game and scientific sandbox. The planned opening follows a field researcher helping to found *The Chrononaut's Companion*, a guide to rebuilding civilisation. Your first expedition takes a copy from Earth orbit to the Moon.

**Development parked · 27 December 2026.** You can play the October carrier prototype and use the browser Flight Lab today. The proposed Kepler station, lunar expedition and standalone Observatory are design work for review in 2027.

[Read the design and distribution plan](docs/DIRECTION.md) · [Resume development](docs/RESUME.md) · [Browse the frozen prototype](https://github.com/twosharprocks/Chrononaut/tree/v0.1.0-parked.20261023)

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

## Where the project is heading

![Kepler concept with a rotating habitat and a modular research station](docs/kepler/exterior.png)

*Kepler in low Earth orbit, circa 2040. AI-generated concept art for the proposed opening.*

The aim is a digital twin of the observable universe. Players can plan flights using real astronomical data, investigate delayed signals and leave discoveries for future researchers. The Guide also has a purpose outside the game. Its readers should be able to recover knowledge and repeat experiments with the tools available to them.

For 2027 we plan to develop Chrononaut alongside **[Speleonaut](https://github.com/twosharprocks/Speleonaut)**, an underwater cave exploration game, as part of **[OpenExploration](https://github.com/twosharprocks/Open-Exploration)**. The first proposed VR studies pair Kepler’s rotating habitat with a submerged chamber to explore how players perceive scale and orientation. See the [parallel development plan](docs/DIRECTION.md#parallel-development-with-speleonaut).

The agreed distribution direction pairs **free, open-source scientific tools** with a **paid game on Steam** and **freely accessible educational material** with illustrated print editions for sale. Licensing decisions are pending. See the [2027 review questions](docs/DIRECTION.md#distribution-and-preservation).

## Repository map

| Path | Contents |
|---|---|
| `godot/chrononaut/` | Native game, scenes, scripts, GLBs, Blender source, art studies and test captures |
| `sites/chrononaut/` | Browser workbench, data snapshots, narrative prototype and scientific tests |
| `docs/` | Current handoff, provenance and historical design records |
| `tools/` | Source-manifest verification |
| `source-manifest.json` | File sizes and SHA-256 hashes of the October 2026 tag |

## Sharing and attribution

This is an AI-assisted development snapshot created for **TwoSharpRocks**. AI tools assisted with code, procedural assets, documentation and concept imagery. The two style-study images are aspirational generated concepts, not screenshots; the images above are actual Godot captures.

No additional open-source licence has been selected for the project's original code or art in this initial snapshot. Public visibility is not a declaration that all assets share a permissive licence. See [PROVENANCE.md](docs/PROVENANCE.md) for the external data sources and the pending licensing decision. Referenced games, books and films are inspirations; Chrononaut is not affiliated with them.
