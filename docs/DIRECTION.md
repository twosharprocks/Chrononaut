# Chrononaut · December 2026 design decisions

Development is parked for a 2027 review. The [playable prototype](../README.md#playable-today) demonstrates the October flight and science work. This document describes the intended project.

## Parallel development with Speleonaut

The 2027 plan brings two exploration games under OpenExploration. Chrononaut looks outwards from Earth orbit. Speleonaut takes players into underwater caves, with options for assisted exploration, simulated diving, guided expeditions and scientific investigation. Each project should give players a place worth exploring and researchers a way to test an idea.

| Proposed milestone | Chrononaut | Speleonaut |
|---|---|---|
| Presence | Walk Kepler’s rotating habitat | Explore one underwater chamber at human scale |
| Physics | Compare rotation, microgravity and lunar gravity | Investigate buoyancy and underwater optics |
| Evidence | Inspect astronomical observations and star catalogues | Compare photographs, survey observations and reconstructed surfaces |
| Deep time | Explore trajectories and cosmological histories | Simulate cave formation and compare it with documented geometry |
| Research | Reproduce an experiment in the Observatory | Test competing formation models in the Karst Laboratory |
| Adventure | Carry the Guide’s archive to the Moon | Experience a documented expedition through The Unseen Atlas |

Start by comparing how people judge scale and orientation in VR. In each prototype, ask players to identify a feature at human scale, find it on a miniature model and return to it. Check whether they retain their bearings and can tell an observation from an interpretation.

Compare results before sharing code. Potential areas of reuse include VR interaction, source and uncertainty labels, time controls, visual comparisons and reproducible experiment records. Keep the physics models independent. Decide on a common engine or toolkit only when the prototypes demonstrate a shared need.

Speleonaut would use reviewed derivatives from OpenExploration’s CaveFlow workflow. Keep sensitive site records and research assets private. Each project has its own release decisions, and each cave edition needs permission for its intended use. The distribution plan below applies to Chrononaut.

## Distribution and preservation

Someone who finds the Guide decades from now should be able to repeat its experiments without a Steam account. Someone who buys the game should get a complete adventure even if development ends with the Moon.

| Project | Planned access | What it should provide |
|---|---|---|
| Chrononaut Core | Free and open source on GitHub | Reusable physics models, data import, tests and reproducible calculations |
| Chrononaut Observatory | Free and open source on GitHub, usable independently | An offline mission planner, astronomical visualisations, teaching experiments and eventually scripting and data export |
| Chrononaut | Paid game through Steam | The immersive world, authored expeditions, characters, spacecraft interiors, VR and in-world Guide |
| The Chrononaut's Companion | Freely accessible educational material and paid physical editions | A practical manual, technical illustrations, maps and instructions for reconstructing knowledge |

Keep the scientific tools independent of storefront services and paid assets. Archive datasets with versions, sources and permissions. Where redistribution is restricted, record how to obtain the data. Aim for documented formats, reproducible builds and offline use.

**Decisions for 2027**

- Define the boundary between scientific libraries, Observatory, game code and authored content. Decide whether further gameplay code should be open.
- Review dependencies, data rights, attribution, contributor terms and rights to publications, artwork, recordings, campaigns and branding. Apache 2.0 and MPL 2.0 are candidates for code. Consider Creative Commons terms for eligible educational writing. The current [provenance and licensing status](PROVENANCE.md) still applies.
- Evaluate a free demonstration before a paid Earth–Moon release. Revisit pricing, support, physical publishing and long-term stewardship after playtesting. No release date or price has been set.

## Kepler and the Moon

Around 2040 an ordinary human researcher helps found the Guide aboard Kepler, a fictional successor to the ISS. The date is provisional. A proposed first expedition delivers an archive to the Moon. Can someone who lacks our language, power supply and computers recover it and rebuild civilisation? The printed handbook should take that question as seriously as the game does.

![Calculated section of the rotating deck with local vertical and sight line](kepler/geometry.svg)

At a floor radius of 37 m and 2 rpm, a stationary occupant experiences about 1.623 m/s² of apparent gravity. Feet point away from the axis. In a centred, level view along the tangent, the deck rises straight ahead. At 10 m along the arc it has risen 1.34 m above the original tangent and local vertical has turned 15.49°. Deck, ceiling, people and fixtures must share the same geometry. For moving objects account for rotating-frame effects or compute trajectories in an inertial frame.

[Exterior](kepler/exterior.png) · [Habitat](kepler/habitat.png) · [Microgravity laboratory](kepler/laboratory.png)

These AI-generated studies guide materials and lighting. The habitat image exaggerates the distant rise. Use the calculated section for geometry. The non-rotating spine houses docking and microgravity research. Access across the rotary joint, mass balance, clearances and escape routes require engineering review.

**Space weather matters on the first trip.** Put reachable refuges on both sides of the rotary joint. Model shielding as supplies move, personal dose during travel and EVA, and time to shelter. Distinguish flare radiation, energetic particles and coronal mass ejections. Replay a lunar alert with the rover in different locations and compare exposure and science recovered. Normal playback and time skips should agree. For interstellar travel, evaluate magnetic deflection of charged particles alongside neutral gas, dust, power, cooling and secondary radiation.

Background reading includes [NASA on solar storms](https://science.nasa.gov/sun/solar-storms-and-flares/) and [Orion crew protection](https://www.nasa.gov/reference/crew-systems/).

## Playing a life

- Start with one biological researcher. Time, knowledge, trust, engineering and logistics drive progression. Keep exploration accessible regardless of wealth and make combat optional.
- Let players leave and rejoin a guided search for extraterrestrial intelligence. A lunar far-side radio investigation could develop into a peaceful exchange spanning generations. Record uncertainty, authorship and corrections in local editions of the Guide. Leave room for dry humour and accounts of everyday life.
- Offer ready-made ships, detailed engineering, automated navigation and direct control. Default to first person on foot and third person in flight. Allow switching and consider VR comfort from the first spatial prototype.
- Support real time, acceleration, event skips, delegated activities and branching histories. A successor can inherit unfinished research after a character dies. Treat rejuvenation, suspended animation, uploads and divergent copies as distinct future possibilities. Leave questions of personal continuity open.
- Start with single-player and multiple observers. Preserve the option of multiplayer. Later scenarios could begin at different dates with original histories of settlement, transport networks, abundance, technological loss or diverging forms of humanity.

## Building a scientific twin

Start near Earth and expand outwards. Identify what was measured, inferred, simulated, generated or authored. Record sources, uncertainties, model versions and initial conditions so discoveries can improve new runs while earlier experiments remain reproducible.

Track each observer's trajectory, proper time and received information. Keep coordinate time, biological age and subjective experience distinct. Observers meeting at one event can assign different simultaneous events to Andromeda while receiving light from the same distant emission. In-world map updates must respect signal travel time.

Use established sublight physics in ordinary play. Explore the Wait Calculation by comparing launch dates across otherwise matched histories. In the Observatory, work towards independent numerical checks, scripting, cosmology, parameter sweeps and comparison with observations. Investigations of fundamental constants require a scientific hypothesis, measurable predictions and observational constraints. Branching histories carry no assumption about quantum interpretations. Label speculative physics explicitly.

The proposed next step is a [small Kepler study](RESUME.md#first-session-in-2027). The previous ship designs and engine remain available for evaluation.
