# Parked snapshot validation — 23 October 2026

The isolated publication copy was tested on the laptop before publication:

- Clean Godot asset import with the editor cache omitted: passed.
- Native relativity model: 765 numerical comparisons passed, including analytical identities and parity with the browser model.
- Native journey integration: navigation, outbound flight, delayed signal, outgoing status, survey choice, reunion and navigation return passed. Pause and skipping invariance passed.
- Native flight/walking smoke test: approach, low-speed/aligned docking, bay-closure interlock and continuous walk to navigation passed.
- Browser model suite: 11 tests passed.
- Portable launcher: PowerShell syntax parsed without errors. It supports a user-selected executable, PATH or WinGet discovery.
- Selected publication text: no detected Windows personal-profile paths or common credential patterns; local Markdown links resolved. No source asset exceeded 50 MiB.

The screenshot baseline was captured and inspected during development on 19 October. The packaging checks were headless and did not claim a new human playtest, a clean-PC performance measurement or external physics review.

Run `python tools/verify_snapshot.py` to compare the checkout with the SHA-256 publication manifest. This verifies file integrity, not scientific correctness.
