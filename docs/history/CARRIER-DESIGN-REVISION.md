> Historical development record. For current status and priorities, see the repository README and docs/RESUME.md. Earlier style, scope and milestone statements may be superseded.

# Chrononaut: a home between centuries

Design revision · 19 October 2026 · proposal for the next implementation

## Central experience

Pilot a small exploration craft, dock with a much larger interstellar carrier, and live aboard it as you travel between stars. Leave the carrier to explore destinations. Return to places and people whose histories have continued while you were away. Choose where to travel, when to arrive, and what relationships or responsibilities to carry across those gaps.

The carrier is a recurring home and community. Travel can bring discovery, relief, comedy, opportunity and belonging as well as loss. The player is an explorer with commitments, not necessarily a courier. Mara and the yellow line remain a useful first story, not a requirement that every mission be about a sibling reunion.

The user's Covenant and Endurance references establish the desired contrast between a small visiting craft and a substantial inhabited interstellar vessel. Develop an original silhouette, interior plan, characters and institutional culture. Horror is not assumed from the reference.

## What the article contributes

Thomas Ricouard's [Building games with Astra](https://developers.openai.com/blog/how-to-build-games-with-astra) describes visual references, procedural environments, authored Blender vehicles, multiple spatial scales, repeatable test scenes and measured iteration. Its examples connect rendering with simulation and use hands-on playtesting alongside automated checks. These are useful development methods, not proof that its full world size or performance will transfer to our game. Its fictional fast travel is a separate design choice.

Our application of those ideas follows below. The carrier concept comes from the user; the proposed game architecture and priorities are our synthesis.

## Preserve the entire original vision

| Existing ambition | Place in the revised game |
|---|---|
| Fun, scientifically grounded relativity | Routes, reunions and communication make clock differences consequential; optional explanations follow discoveries. |
| 32-bit style | Proposed low-poly 3D with pixel textures, restrained lighting, readable silhouettes and crisp interface text. Retro appearance does not require a 2D game. |
| Real stars and exoplanets | Navigation uses sourced catalogue values and uncertainties. Landforms, settlements and most environmental details are explicitly fictional reconstructions. |
| Real Earth–Mars dates and outer-planet assists | Preserve the independent workbench; later make it available at the carrier's navigation desk. Those near-term ephemerides do not cover the prototype's fictional 2080 era. Fetch matching dates before integrating date-specific routes. |
| Ship time versus home time | Retain worldline-based proper time, a named reference frame, and separate signal reception events. |
| Messages, return journeys and changed Earth | Retain the complete loop and make at least one delayed message change a mission choice. |
| Black-hole holidays and a lighthouse/resort | A later destination lets waiting be intentional. Include the approach, stay and departure; extreme ratios require a vetted model or an explicit fictional assumption. |
| Uploads and digital minds | Optional future societies distinguish physical proper time, biological ageing and subjective processing. A transmitted copy may have a different history. |
| FTL transport and communications | Separate scenario rules with an explicit causality policy. Neither enters the ordinary sub-light equations. |
| DNA archives and life seeding | Exploration payloads and later discoveries, with encoded information, viable organisms and reconstruction machinery treated separately. |
| Older ships overtaken by newer ones | A strong carrier encounter: compare departure era, onboard age and mission relevance. |
| Branching far futures | Persistent, seeded histories whose changes have causes. News reveals only what can have reached the player. |
| Humour and wonder | Institutional absurdity, asynchronous misunderstandings and different perspectives on time. Do not make every return a punishment. |
| History of physics, dimensions and quantum ideas | Preserve as optional later experiments or exhibits. They are not prerequisites for the first carrier mission. |

## Reassessing what exists

The browser workbench is a valuable scientific reference. It has dated transfer searches, sampled Jupiter assists, a nearby planet-host catalogue and checked relativistic journeys. The Yellow Line adds a playable return and causal message timing. Keep both available.

It is still a small narrative demonstrator: fixed letters, limited consequences for replies, a destination stay rather than exploration, and largely static illustrations. The prototype does not yet establish satisfying movement, flight, docking, environmental interaction or replayable decisions. Installing Godot and Blender supplies tools; it does not port the game or solve those design problems.

The next implementation should reuse the model contracts, provenance and test cases while replacing the presentation and extending the mission state. A new 3D renderer does not justify rewriting the physics from scratch without comparison tests.

## The carrier and the small craft

The carrier supplies long-range propulsion, shielding, habitation, laboratories, maintenance and communications. The exploration craft supplies local access, docking and eventually landing. These are proposed capabilities, not a solved propulsion engineering design.

Start with four connected spaces:

1. **Docking bay:** a visible place for the player's craft, airlock, departure checklist and maintenance changes.
2. **Navigation and observation room:** choose a destination, inspect known data, preview Earth and onboard durations, and distinguish a calculated map from received imagery.
3. **Communications room:** receive dated messages and decide which information or instructions to send back.
4. **Habitation space:** a galley or small greenhouse, personal objects, and a crewmate whose life continues beside yours.

Make the route between these rooms short. A large exterior need not require a fully simulated thousand-room interior. Optional visible machinery and inaccessible compartments can establish scale.

First-person walking aboard, with an exterior ship camera for docking, is the proposed initial control scheme. Keyboard/gamepad comfort and camera motion need testing. Avoid requiring awkward six-axis precision before the player encounters the central time mechanic; offer docking assistance.

## Clocks and travel rules

- Dock and rendezvous at safe relative speeds, initially while the carrier is at rest in the departure/destination frame. Do not offer instantaneous docking into a carrier sweeping past at relativistic speed.
- While docked, the player, shuttle and carrier share the same journey to the accuracy of the initial model. Do not apply the time-dilation factor twice.
- An undocked shuttle has its own trajectory and accumulated proper time. Rejoining is a physical meeting event, not a teleport or a reset of age.
- Initially the carrier decelerates and waits during the excursion. Later, a scheduled departure can become a meaningful constraint. A missed carrier should have an intentional recovery path.
- Shipboard physical motion uses small local coordinates. Interstellar position and clocks live in the travel model. Changing a render origin or entering an interior never advances or resets a clock.
- Time compression advances the same underlying simulation for every system. Sleep skips conscious play; speculative stasis can change biological ageing; neither independently changes physical proper time.
- If habitats use spin or thrust gravity, declare the current ship configuration. Do not present an unspecified gravity dampener as established physics. The first flight model can omit small internal clock gradients while stating that approximation.
- Preserve the distinction between calculated present positions in a selected frame and photons or messages actually received. A distant view is not an instant report of current civilisation. A map may show predictions, labelled with age and uncertainty.

At a fixed distance, higher cruising speed does not automatically make more Earth time pass: it generally gets you there earlier in that frame. Longer routes, waiting and selected strong-gravity trajectories produce different opportunities to move into the future. Decisions should respect those differences.

## A compact next playable mission

Target a 10–15 minute first playthrough, with replayable choices. This is a scope target, not a development estimate.

1. Fly a short, assisted approach and dock the small craft with the carrier near Earth. Walk through the airlock and meet the crew.
2. At navigation, choose between nearby systems and preview the consequences. Only one destination needs a polished explorable location initially; other route choices can have orbital encounters.
3. Begin the crossing. Walk to communications when a delayed transmission arrives. Time compression pauses at decisions, while uncompressed exploration remains comfortable.
4. A message changes the mission: a previously requested instrument is now obsolete, but another community might still use it. Choose whether to alter the payload plan and tell home what you intend. The response cannot arrive before its calculated signal journey.
5. At arrival, the carrier brakes and holds position. Undock, visit a small orbital facility or a clearly fictional surveyed landing site, collect an observation, and return. An orbital facility is the lower-scope fallback if terrain would delay the complete loop.
6. Choose immediate departure or the already-established two-year survey. Time and mission results, rather than an arbitrary morality score, determine what follows.
7. Return home, dock, and walk through a changed space. See new signs, equipment, inhabitants and personal details; compare clocks at the reunion. A reply should have changed something concrete if it arrived in time.

One possible comic detail: mission control has revised the standard instrument connector twice while the original request is still travelling. Let characters react to the inconvenience without mocking the science.

## Visual direction

Use early 3D console character rather than the current flat placeholder rectangles: faceted hulls, carefully chosen pixel textures, dithered shadows and a limited palette. Keep text sharp and let players disable strong display filters. The inhabited carrier should feel warm and used; navigation and exterior scenes can carry the cold scale of space.

The first art review should cover the same four situations: shuttle beside carrier; bay and airlock; communications room; that room after a later return. The carrier and shuttle need original front/side/top references, scale anchors and docking alignment. The same authored asset should appear outside, in the bay and in navigation illustrations where practical.

Blender is for modular authored assets and source files. Godot is for movement, interactions, scenes, rendering and game-state integration. Use a deliberate export step to GLB so reviewed runtime assets are reproducible; Godot recommends glTF and supports Blender export/import through that format. [Godot formats](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html)

## Technical proposal and limits

Recommend Godot for the new carrier prototype, keeping the browser workbench as a separate accessible reference. This is a project fit decision, not a claim that the article's Three.js stack is inadequate. Make a small export and performance test early before promising browser parity with the native build.

Separate five concerns:

1. **Catalogue:** sourced measurements, units, epoch, uncertainty and explicit fictional additions.
2. **Travel model:** worldline segments, proper times, departure/arrival/docking events and signal intersections.
3. **History:** deterministic scenario events and their dependencies, alongside each character's received knowledge.
4. **Game state:** mission objectives, docking, cargo, decisions, save version and procedural seed.
5. **Presentation:** local rooms, flight views, maps, assets and effects consuming that state.

Do not put light-year-sized metre coordinates directly into ordinary scene physics. Use a large-scale address plus a local frame near the active ship or facility. Godot documents loss of precision far from the origin; local frames must also preserve velocities and collision continuity during transitions. [Godot coordinate guidance](https://docs.godotengine.org/en/stable/tutorials/physics/large_world_coordinates.html)

Procedural geography should be stable for a seed and separate from historical changes. A return should reveal a rebuilt settlement, not a newly randomized coastline. Visual ground and collision must describe the same surface. Full continuous planet descent is a later milestone; dependable docking, disembarking and returning are the first continuity requirements.

Keep heavy generation outside the control/render loop. Track frame-time distribution, memory, loaded geometry and collision readiness on the user's actual machine. Any initial asset budgets are working budgets until measured, not guarantees derived from someone else's benchmark.

No runtime language model is needed for this slice. Authored dialogue and deterministic history make timing and consequences testable. AI-assisted development does not require putting unpredictable AI-generated physics or plot facts into the running game.

## Acceptance checks before expansion

- A complete real-control run can launch, dock, walk, select a route, receive a message, visit the destination and return.
- A save/reload preserves the carrier, shuttle, clocks, received messages, choices and scenario seed without duplicating rewards or mail.
- The same route agrees with the existing reference calculations within a declared tolerance.
- No message or character response reveals an event before information could arrive.
- A reply changes a visible outcome only after delivery.
- Boarding and render-origin changes preserve position, velocity and elapsed time; no collision gaps or unexpected jumps.
- Two choices produce meaningfully different outcomes that players can explain without reading an equation.
- Art remains readable during movement; walking and docking feel comfortable in human playtests.
- At least one player can distinguish ageing, proper time, time compression and message delay after the mission.

Use named test starting points for approach, docked interior, incoming message, destination excursion and return. Also play the full transitions: a successful isolated room does not establish that boarding works.

## Build sequence

1. Review a carrier/shuttle silhouette and one interior composition; establish the retro rendering treatment.
2. Build the local Godot docking-bay blockout with movement, airlock interaction and assisted docking. Validate the Blender-to-Godot asset pipeline here.
3. Port the verified travel and signal contracts with shared reference fixtures. Add the navigation desk and message room.
4. Add one causal mission branch, one destination excursion and the altered return space. Complete saves and the full loop.
5. Improve feel and art from playtests, then investigate continuous descent and wider destination variety.
6. Expand into the retained long-term systems: black-hole retreats, overtaking ships, uploads, seed missions and fictional FTL branches.

The initial revision changed the design direction only. On 19 October 2026, a first native Godot slice was added under `godot/chrononaut`: Blender-authored carrier and scout, local flight, assisted docking, disembarkation, a walkable corridor, and a navigation destination choice. The deployed browser game and original vault notes remain unchanged. The native journey simulation is still a later milestone.

## Current priority: mechanics and art direction

The user has deferred humour until the mechanics and art direction are established. Use neutral operational language in the prototype. Earlier comedy and secrets ideas are a future option, not a current acceptance requirement. Existing optional inspection interaction can remain as a mechanics test. Resolve spacecraft architecture, gravity, docking and the retro material treatment before expanding the story or building more rooms. See `godot/chrononaut/ART-DIRECTION.md` for the researched direction based on Interstellar and The Expanse.
