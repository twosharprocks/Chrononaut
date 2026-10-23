# Connected carrier validation

The native scene now connects the 16 x 36 x 7 m docking bay, approved 1.8 x 2.2 x 28 m corridor, and 7 x 10 x 2.2 m navigation room. Rendered walkthroughs passed and their approach, hangar, connected-corridor, destination-menu and navigation screenshots were inspected.

The final headless walkthrough also passed after checking the disembarkation interlock and closed bay-door position. It used the real flight and walking functions, rejected fast and reversed docking, waited for capture and bay closure, traversed the continuous collision geometry, opened navigation and selected Epsilon Eridani. Pilot collision is disabled during flight and enabled on disembarkation. Walking and running retain 6 km/h and 12 km/h settings and the corridor's unscaled character dimensions.

Result: `SMOKE PASS: flight -> low-speed docking -> disembark -> collision walk -> navigation`

Pressure equalisation is an explicit timed prototype state. The exterior/scout geometry is still the earlier Blender design; the new art work covers the three connected interior spaces. No interstellar travel or galaxy simulation is claimed by these tests.
