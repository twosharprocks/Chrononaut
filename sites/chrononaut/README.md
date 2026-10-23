# Chrononaut — Flight Lab

Interactive static browser prototype for orbital transfers, a 3D exoplanet-host neighbourhood and relativistic travel. No build dependencies or API keys.

## Run

From this directory: `python -m http.server 8770 --bind 127.0.0.1 --directory dist`, then open http://127.0.0.1:8770. Use HTTP rather than opening index.html as a file because the app loads modules, JSON and a worker.

## Verify

`node --test tests/*.test.mjs`

`node tools/check-search.mjs Mars` (also Saturn, Uranus, Neptune). These searches check encounter closure and unpowered-flyby excess-speed conservation. Solver unit tests include a published Vallado Lambert example, interpolation endpoints and relativistic clock identities.

## Data and scope

`tools/fetch_data.py` refreshes public NASA/JPL snapshots with Python's standard library and network access. Cached files include provenance. The UI works from those cached files; it does not require NASA availability at runtime. Planetary ephemerides cover 2026 through December 2047; exoplanet snapshot was retrieved on 19 October 2026. Literature distance overrides are explicit in `dist/catalogue-corrections.js` and on affected system cards.

Read REASSESSMENT.md for the game direction and model limits. This is the scientific workbench milestone; the first pixel-art narrative scene is available at play.html; the black-hole simulator and speculative future systems are not implemented yet. Earlier design material is retained under design/.

## First playable scene

Open `/play.html` for The Yellow Line: choose one of three catalogued destinations, depart, receive physically delayed messages, reply, choose an immediate return or a two-year survey, and reunite with your sister. Includes browser-local saves, pause and event skipping. New mission resets only this scene. The art is original canvas pixel art. Eleven model tests cover the original workbench and round-trip clock/message invariants.
