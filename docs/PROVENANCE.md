# Sources, assets and assumptions

## Project-created material

The game code, procedural interior geometry, Blender spacecraft source/exports, authored mission text and documentation were developed in the Chrononaut project with AI assistance. The original Blender default scene is retained in the source file. No film/game spacecraft models or proprietary franchise textures were intentionally imported for this snapshot.

`art/style-studies/A-industrial-retro.png` and `B-cinematic.png` (under the native project) were generated as concept references. Their README retains the prompts and marks them as aspirational. They are not evidence of implemented visuals or engineering feasibility. Test-folder PNGs are actual game captures.

An open-source licence for original project material is **not yet selected**. Make an explicit code/art licensing decision before describing the repository as permissively licensed. External datasets and referenced works retain their own provenance and terms; no blanket licence is applied to them here.

## Scientific data

Browser data snapshots in `sites/chrononaut/dist/data/` retain source/retrieval metadata. `tools/fetch_data.py` documents and reproduces the download requests.

- [NASA/JPL Horizons](https://ssd.jpl.nasa.gov/horizons/manual.html): sampled planetary positions/velocities, 2026–2047. Interpolation supports educational calendar searches, not launch-second mission planning.
- [NASA Exoplanet Archive](https://exoplanetarchive.ipac.caltech.edu/): nearby exoplanet-host records. The source snapshot records 19 October 2026 retrieval. This is not a complete nearby-star census or a fully measured galaxy.
- `catalogue-corrections.js`: explicit literature-backed overrides for selected discrepant distances; remaining values have not been exhaustively audited.

No endorsement by NASA, JPL or catalogue contributors is implied. Keep data provenance when refreshing or redistributing snapshots.

## Physics and visual research

The native relativistic model ports the project's browser model and is checked against analytical identities and browser fixtures. Both use idealised flat spacetime. The orbital solver is an educational patched-conic approximation with sampled routes. The model limits in the root README and workbench are part of the intended presentation.

`godot/chrononaut/ART-DIRECTION.md` and `CORRIDOR-STUDY.md` preserve links to spacecraft concept-design research and NASA lighting references. Historical notes may describe older decisions. Referenced films and games are inspiration only. Humour, broader science-fiction technologies and galaxy-scale scenarios are retained future ideas, not features of the parked build.
