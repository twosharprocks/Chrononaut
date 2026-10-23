# Choosing a future

19 October 2026. Extension to PROTOTYPE-BRIEF.md. Black-hole retreats, divergent technological futures and a Solar System navigation workbench are now intended components of the larger game. Their exclusion from the first playable journey is a staging choice, not exclusion from the vision.

## One game across three scales

You navigate both space and history. Travel, retreat and communication choices determine when you arrive, what you know, and which civilisation you encounter.

1. Solar System apprenticeship: transfers, launch windows and flybys. Days and years matter; relativistic clock differences are usually too small to drive everyday gameplay.
2. Interstellar exploration: signal delays, unequal ageing, colonies, and old ships overtaken by new technology.
3. Deep-future travel: deliberately wait near a black hole, encounter uploaded societies, and discover what became of seeded ecosystems.

These need not be a mandatory linear campaign. The orbital workbench should also work independently.

## Black-hole holidays

Select a modelled orbit or station, choose a local stay duration, preview the elapsed time at a specified distant reference station, and commit. Entry and exit journeys also consume time and resources. Possible motives: await a cure, escape an era, watch an experiment mature, or let an automated factory work elsewhere.

Sleep is ordinary local sleep. The clock difference comes from the traveller's worldline, not unconsciousness. Biological hibernation changes ageing processes without changing elapsed proper time. Name the distant reference station: there is no single clock belonging to the rest of the universe.

For a nonrotating Schwarzschild black hole, a circular freely orbiting clock has dτ/dt = sqrt(1 - 3GM/(rc²)), where t is normalised to a clock at rest far away. Stable circular orbits lie outside r = 6GM/c²; the boundary is marginally stable. The limiting dt/dτ there is sqrt(2): eight local hours correspond to about 11.31 distant hours, not years. This expression already includes orbital motion; do not multiply it by another special-relativistic factor.

One distant Julian year per eight local hours requires a ratio of 1,095.75. A generic low orbit does not deliver this. Extreme rotating-hole scenarios require a Kerr model with explicit spin, orbital direction, stability and feasibility checks. Near-horizon hovering is a different, propelled scenario. Preserve years-per-night retreats as a target pending a defensible configuration, or label the selected ratio as fictional.

Mass, radiation, tides and ability to leave affect habitability; being outside the horizon is insufficient. First implement a bounded Schwarzschild laboratory that makes the stable-orbit limit visible. Later add vetted Kerr routes. The player may schedule instructions and choose developments that justify waking, without a guaranteed cure or technological advance. Distant images and messages must also account for signal propagation, lensing and frequency shifts; a home clock calculation is not a live feed from Earth.

## Divergent futures

These are alternative histories across playthroughs, not a claim about quantum multiverses. Save a scenario seed. Discoveries depend on prerequisites and institutions; a society can invent, reject, lose or restrict a technology.

| Development | Explicit assumption | Playable consequence |
|---|---|---|
| Mind uploading | Fictional ability to emulate a person; define whether copies coexist and how legal identity works | A backup disagrees with the returning original about a promise |
| Digital minds | Subjective processing rate, hardware ageing, energy and maintenance are separate from physical proper time | An archivist experiences centuries while a traveller ages months |
| Upload sent at light speed | Files obey signal delays; copying does not settle continuity of consciousness | Meet a transmitted copy that arrived before your ship and built a different life |
| Hyperspace communication only | Fictional network, transit time, infrastructure and range | Governments coordinate quickly but help and freight still take years |
| FTL travel only | Fictional route or gate rules, separate from sub-light equations | Couriers outrun news and new ships overtake centuries-old missions |
| Both FTL transport and communication | Define shared infrastructure and failure modes | Networked empires coexist with isolated societies; outages reshape history |
| DNA archive | Encoding, reading and error-correction assumptions | A living archive contains instructions rather than a ready-made civilisation |
| Directed panspermia | Speculative delivery, survival and establishment of organisms | Discover existing life at the destination or unintended descendants of the payload |

DNA information, viable organisms, engineered genomes and human memories are different payload types. A design needs machinery and an environment to become an organism. Evolution is contingent; seeded microbes do not guarantee humans. Mind uploading is not an established capability or a settled answer to personal identity. Treat philosophical answers as scenario rules and character positions.

### Causality policy for FTL

Known local physics limits information and matter to light speed. Unrestricted controllable FTL combined with ordinary Lorentz symmetry creates causal-loop problems. Choose a fictional additional rule instead of silently claiming ordinary relativity covers every mechanic.

Proposed initial speculative mode: a preferred network reference frame with positive transit times and no backwards network-time arrivals. This deliberately adds fictional preferred structure. Local sub-light travel retains its physical model. A causal-loop mode would need its own event-system design. Entanglement is not an established FTL communication method. Never evaluate the SR gamma formula at v > c.

### Shared simulation contract

- Worldline segments record model identifier, units, position and accumulated proper time.
- Scenario policies separately specify upload availability, copy rules, subjective processing rates, FTL and biological payload rules.
- Events have locations, times and cause IDs. Messages have separate send and receive events. World truth and character knowledge are separate.
- People, copies, ships and colonies keep their own timelines. Computation speed does not replace a physical clock.
- Local processes drive civilisations; UI playback speed does not affect outcomes.
- Model changes happen at explicit boundary events. Do not use one universal slowdown multiplier for gravity, sleep, computation and FTL.

## Small scenarios to test

1. **The resort reservation:** compare an honest Schwarzschild retreat with a clearly fictional extreme resort. Decide whether to wait for a cure without certainty it will arrive. Test whether players understand that sleep itself causes no dilation.
2. **The person who got there first:** transmit an upload, then travel more slowly. Meet the divergent copy. Explore physical ageing, subjective experience and legal identity without declaring one authentic.
3. **Return to sender:** a seed mission spends centuries in transit. Later fast communications permit a recall only where the network reaches. Technical reach and mission ethics become one decision.

## Orbital-transfer workbench

The executable baseline in orbital_calculator.py calculates circular, coplanar Hohmann transfers and isolated patched-conic flybys. It reports cruise duration, required departure phase, alignment recurrence, heliocentric endpoint velocity changes, and flyby turning and energy changes. These are educational estimates.

Earth–Mars should give about 259 days of cruise, Mars about 44 degrees ahead at departure, and an alignment recurrence of about 780 days. Endpoint velocity differences are not launch-pad delta-v or a full mission fuel budget. Hohmann is a reference economical two-impulse transfer for this model, not a universal optimum.

**Actual calendar launches:** obtain dated heliocentric state vectors from JPL Horizons, cache the requests and time scales, solve Lambert transfers over departure/arrival grids, and show a porkchop chart. Present launch C3, flight duration, arrival excess speed and capture costs separately. Initially define efficient as minimum launch C3 subject to a selected flight-time limit, while exposing arrival costs. Another objective can produce a different best date. Do not derive precise optimal launch dates from recurrence alone.

**Actual slingshot routes:** join transfer legs at the same encounter epoch. An unpowered flyby preserves planet-relative excess-speed magnitude while turning its vector. Reject mismatched speeds and turns requiring a periapsis inside the atmosphere or chosen safety limit. Compare direct and assisted routes under the same launch energy, arrival requirements and time horizon. Model powered flybys separately.

A flyby can increase or decrease heliocentric energy. Saving fuel can add travel time. The isolated example demonstrates geometry, not a feasible Earth–Jupiter–Saturn mission.

## Next build order

1. Preserve the courier journey as the first complete playable loop.
2. Add a friendly interface to the checked orbital baseline, with assumptions visible.
3. Add Horizons and Lambert search before advertising calendar launch recommendations.
4. Add feasible flyby search before recommending outer-planet itineraries.
5. Add the bounded Schwarzschild laboratory and one future-history scenario.
6. Add extreme Kerr retreats and wider branches after their physical and fictional rules are explicit.

## Sources checked

- [NASA: black-hole visualisation](https://science.nasa.gov/universe/black-holes/supermassive-black-holes/new-nasa-black-hole-visualization-takes-viewers-beyond-the-brink/).
- [University of Maryland: GR course notes](https://www.physics.umd.edu/grt/taj/675e/675eNotes.pdf) — circular Schwarzschild geodesics.
- [Einstein Online: causal structure](https://www.einstein-online.info/en/explandict/causal/).
- [NASA/JPL: Mars launch windows](https://www.jpl.nasa.gov/edu/resources/lesson-plan/lets-go-to-mars-calculating-launch-windows/).
- [NASA: gravity-assist primer](https://science.nasa.gov/learn/basics-of-space-flight/primer/).
- [JPL Horizons](https://ssd.jpl.nasa.gov/horizons/manual.html) — next-stage ephemerides.
- [JPL approximate elements](https://ssd.jpl.nasa.gov/planets/approx_pos.html) — fixed semimajor axes used below; inclination, eccentricity and time dependence omitted.
