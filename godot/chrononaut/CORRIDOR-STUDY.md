# Walkable corridor art study

Current scale: **1.8 m minimum clear walking width**, **2.2 m finished ceiling height**, **28 m between end-wall inner faces**. Structural ribs are at z = 2, -4, -10, -16 and -22 m (6 m spacing); the last bay terminates at the end bulkhead after 4 m. Panels and luminaires have their own smaller intervals. Equipment is recessed outside the clear passage, and frame/console collisions agree with the visible geometry. The player remains 1.75 m tall with a 1.7 m eye height; movement is not scaled. Automated tests include travel on both sides of the narrower passage.

Open **Walk Corridor.cmd**, or open `corridor.tscn` in Godot and press F6. This is an independent scene; the original carrier prototype remains the default project scene.

WASD walks at 6 km/h (1.6667 m/s), mouse looks, Shift runs at 12 km/h (3.3333 m/s), R returns to the entrance, and Esc pauses/releases the pointer. These are steady-state speeds with brief acceleration/deceleration. End doors are sealed boundaries, not interactive doors. No docking or transit simulation is included in this room.

The revised study uses bevelled meshes, reinforced ribs, cylindrical pipes, brackets, projecting equipment boxes and vent blades. Materials distinguish painted panels from reflective metal, with roughness variation and subtle normal maps. Local reflection probes capture the room. Directional ceiling lights cast shadows in each bay, with restrained fill approximating bounced light. This is not baked global illumination or ray tracing.

NASA's ISS Solid State Lighting Assembly description specifies 4500 K for general operations, 2700 K for pre-sleep and 6500 K for phase shifting. The corridor follows the **4500 K general mode**, using a neutral, display-white-balanced RGB approximation rather than a calibrated spectrum or measured ISS illumination level. Colour temperature does not determine shadow softness; the smaller light source and directional illumination provide stronger shadows. [NASA source](https://ntrs.nasa.gov/citations/20160005080).

The world renders at native window resolution with 4x MSAA, rather than the earlier half-resolution nearest-scaled viewport. It uses the existing Compatibility renderer to keep the study usable on the current Intel Iris Xe hardware. The concept artwork remains a direction reference, not a claim that this procedural study matches every detail of the generated images.

Geometry and materials are built by `scripts/corridor.gd`; there are no downloaded assets or changes to the Blender carrier. Fixed local downward gravity is an explicit art-test convention, pending the carrier's gravity architecture.

Verification: the rendered test measures two seconds of steady-state travel at each requested speed, then walks the real controller to the far end and checks end/side collision boundaries. Screenshots are saved under `tests/corridor-entry.png`, `tests/corridor-materials.png` and `tests/corridor-return.png`. Run with `res://corridor.tscn -- --corridor-test` after the project path argument. Frame timing is a local observation, not a hardware-wide benchmark.

Playtest questions: Does the room feel convincingly three-dimensional? Are the surfaces too clean or too noisy? Is the light level comfortable? Does the angular structure feel right at human scale? Settle these before remodelling the carrier.
