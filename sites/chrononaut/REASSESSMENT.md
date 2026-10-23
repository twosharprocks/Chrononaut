> Historical development record. For current status and priorities, see the repository README and docs/RESUME.md. Earlier style, scope and milestone statements may be superseded.

# Chrononaut: reassessment and prototype direction

The strongest core is choosing when to arrive, as well as where. Travel changes the relationship between the player's personal history and the history of everyone left behind. Keep the orbital and relativistic workbench available as an exploratory sandbox, then build a short narrative mission on the same calculations.

## What this prototype now does

- Searches actual calendar departures using downloaded JPL Horizons planetary states, rather than treating the roughly 26-month Earth–Mars recurrence as a launch-date calculator.
- Compares direct trajectories and Jupiter assists under the same launch-energy and duration limits. It exposes arrival excess speed and any powered flyby burn, so a fast arrival cannot masquerade as a cheap rendezvous.
- Places 1,088 catalogued exoplanet host systems within 100 parsecs in a rotatable 3D neighbourhood, with 1,608 planet records in the downloaded snapshot. The larger Milky Way is explicitly schematic.
- Simulates constant-speed special-relativistic flight or a finite 1 g acceleration/coast/braking profile. Earth-frame duration, traveller proper time, and Earth receipt of arrival news remain separate.

## Reassessing the larger ideas

**Black-hole holidays:** gravitational time dilation is real, but a generic low stable orbit cannot turn one night into years outside. Around a nonrotating black hole, the limiting stable circular orbit gives a time ratio of only sqrt(2) relative to infinity. Extreme ratios require a carefully specified rotating black hole, orbit and environment, or enormous support acceleration for hovering. A future module should expose mass, spin, orbit stability and tidal conditions. Stasis changes biological experience; it does not itself create relativistic time dilation. Keep these separate mechanics.

**Uploads:** model them as an explicit technological assumption. They can change lifespan, copying, risk tolerance and continuity of identity; they do not remove the light-speed limit. A copy sent elsewhere receives information with physical delays unless another fictional rule changes that.

**FTL and hyperspace communications:** make these optional branches with declared rules. Generic controllable FTL conflicts with ordinary relativistic causality. A preferred-frame rule can be an intentional worldbuilding choice, but should not be presented as established physics. The player should see how removing communication delay changes politics and relationships.

**DNA and life seeding:** distinguish sending an encoded description from transporting a viable organism. Encoding requires a receiver capable of reconstructing life, or a physical payload and a viable environment. Outcomes should be scenario branches, not predictions about actual catalogued planets. Known radius, mass or equilibrium temperature does not establish habitability.

**Galaxy accuracy:** a complete measured map of the Milky Way's stars and planets is unavailable. Use measured systems locally, procedural populations elsewhere, and visibly label their provenance. This version uses planet hosts rather than claiming a complete nearby-star census. Static positions are adequate for this educational first version; a long-distance navigation simulator will need stellar velocities and moving-target interception.

## Next playable slice

1. Add a short departure scene in a 32-bit-inspired station, using an original pixel-art palette and sprites.
2. Offer one nearby destination and two flight profiles. Show three clock estimates before the player commits.
3. During travel, deliver timestamped messages according to light travel time. Let the player compare the age of a message with current Earth-frame history.
4. On arrival, show a small branching event log based on elapsed Earth time. Include a return journey and reunion to make clock comparison operationally concrete.
5. Test whether players can predict which clock advances least and distinguish an event happening from news of it arriving. Only then add black holes and speculative technology branches.

The first narrative need not force a single moral lesson. Exploration, curiosity, family, preservation and migration can all motivate time choices. Keep scientific assumptions legible without turning every scene into a lesson.

## Scientific boundaries

The orbital search is an educational, sampled, patched-conic approximation, not a mission design service. It omits launch-site geometry, parking-orbit injection, capture design, perturbations along spacecraft arcs, radiation and navigation margins. Search rankings are conditional and not global optima. Seven-day Horizons samples are interpolated; daily labels do not imply launch-second accuracy. Horizons times are TDB; the date display treats daily bins as calendar labels.

The relativity module uses flat spacetime, stationary endpoints and ideal propulsion. It correctly calculates proper time within that model, but does not model fuel, shielding, gravity, cosmic expansion or stellar motion. Arrival news adds the return light travel time. Neither coordinate time nor received imagery should be called a universal present.

## Sources

- [JPL Horizons manual](https://ssd.jpl.nasa.gov/horizons/manual.html)
- [NASA gravity-assist primer](https://science.nasa.gov/learn/basics-of-space-flight/primer/)
- [NASA Exoplanet Archive](https://exoplanetarchive.ipac.caltech.edu/)
- [Galactic coordinate conventions](https://academic.oup.com/mnras/article/445/1/845/1750016)

Raw downloads retain request URLs and retrieval dates. Three conspicuous catalogue distance discrepancies have explicit, sourced literature overrides in `dist/catalogue-corrections.js`; other catalogue values have not been independently remeasured or exhaustively vetted.
