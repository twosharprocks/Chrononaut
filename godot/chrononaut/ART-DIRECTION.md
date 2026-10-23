# Chrononaut spacecraft direction

Research and proposal, 19 October 2026. This is a design recommendation, not a completed redesign. Humour is deferred. Establish mechanics, architecture and the visual treatment before more content production.

Latest preference: the user is no longer committed to 32-bit styling. Quake II is a closer quality/style reference than the initial flat prototype, and a richer modern treatment is also under consideration. The retro prescription below is now an option, not a requirement. Two generated comparison sheets and their prompts are saved in `art/style-studies/`. Await style selection before implementing a rendering overhaul.

## Reference findings

### Interstellar: expedition equipment

Steve Burg's original production concept gallery documents Endurance's modular ring, central Ranger docking hub, connectors, engines, cockpit and cryogenic facilities. Visually, the exterior contrasts pale panelled modules with dark recesses and exposed connecting structures. The smaller craft has a compact, enclosed silhouette against the carrier's open structure. These are observations of the concept artwork; individual concepts need not exactly match the final film. [Steve Burg, original Interstellar designs](https://steveburg.artstation.com/projects/96GNQ).

Application: make a civilian expedition carrier whose major parts are legible: occupied modules, docking equipment, structural connections and propulsion. Use human-scale hatches and service hardware to establish the carrier's size. Keep the exploration craft visually distinct in function while sharing fittings and materials.

### The Expanse: architecture dictated by operation

Concept artists Ryan Dening and Tim Warnock describe decks stacked like a high-rise in response to thrust gravity. They distinguish advanced Martian vessels, boxier UN ships and older working Belter craft. Their Rocinante workflow progressed from elevations to a blockout and surface graphics, with interior fit and atmospheric requirements influencing the exterior. They also acknowledge cinematic compromises. [Interview with the concept artists](https://magazine.artstation.com/2016/02/scenes-concept-art-expanse/).

Application: decide what each vessel does and how its occupants experience acceleration before drawing decorative hull plating. Let equipment age and institutional purpose affect construction and finish. For Chrononaut, favour a maintained civil research vessel over a heavily armed military silhouette.

## Recommended direction: a working deep-space expedition

| Element | Proposed rule |
|---|---|
| Carrier silhouette | Long service spine, clearly separated habitation structure, protected docking hub and aft propulsion assembly |
| Scout silhouette | Compact pressure cabin, visible docking collar, clustered manoeuvring thrusters, restrained glazing, accessible equipment bays |
| Construction | Pressure vessels inside protective panels; visible interfaces and repairable modules |
| Materials | Warm off-white coating, graphite insulation, dull metal, limited thermal foil; restrained wear at contact points |
| Colour | Mostly neutral; muted blue-grey identifies systems, amber marks hazards, green indicates confirmed operational states |
| Lighting | Local task lights and readable instruments; avoid making every structural edge emissive |
| Interiors | Secured equipment, handholds, restraints, hatches and storage; a clear route through actual pressure compartments |
| Navigation | Protected workstation with instrumentation and external camera feeds; observation windows are optional architectural choices |

Suggested palette, to test in-engine: off-white #C8C4B8, graphite #252C31, metal #717C80, blue-grey #516978, hazard amber #C99542. These colours are our proposal, not sampled or official production palettes.

Keep the 32-bit-inspired presentation through strong silhouettes, selective faceting, small texture atlases, restrained colour ramps and crisp scaling. Avoid reducing the interface resolution or adding vertex jitter until we know it improves readability. At approach distance the dock must read first; nearby, panel scale and hatches should communicate size. Detail that becomes pixel noise should be simplified.

## Architecture that the mechanics must support

Recommended starting configuration: a non-rotating docking/service spine with a rotating habitation assembly for coasting periods. This preserves the carrier-and-small-craft concept and gives the habitat a functional reason to exist.

- The coasting hub is in microgravity. Magnetic boots can attach the player to a deck but cannot make loose objects fall. Use handholds, restraints and explicit locomotion states.
- A rotating habitat's floor lies toward the outer rim. Transfer from the hub needs a designed mechanism and reference-frame transition; a straight corridor cannot silently preserve one universal down direction. NASA discusses both the rotating-frame behaviour and central transfer location. [NASA: rotating frames](https://spdf.gsfc.nasa.gov/pub/documents/archived_websites/pwg.gsfc.nasa.gov/stargaze/Srotfram.htm).
- Under axial thrust, effective down points aft. That differs from radial spin gravity. Initially restrict ordinary walking in the rotating habitat to coast phases, and use secured acceleration stations during burns. Do not commit to gimballed rooms until required. The spin radius and rate must be selected with human factors in mind, not appearance alone. [NASA: artificial gravity discussion](https://www.nasa.gov/podcasts/houston-we-have-a-podcast/artificial-gravity/).
- Give the scout a sealed docking collar. If we keep fly-in docking, use an unpressurised capture bay followed by a sealed transfer vestibule. A whole-bay pressurisation system is an alternative, with explicit doors and pressure interlocks.
- Place radiator area, tanks, sensors and thrusters where their function is credible. Thermal-control surfaces need a role in the design: NASA describes insulation, coatings and heat rejection as spacecraft subsystems. Their required size for our ship remains uncalculated. [NASA: onboard systems](https://science.nasa.gov/learn/basics-of-space-flight/chapter11-4/).
- Relativistic propulsion, energy supply and shielding remain unresolved engineering assumptions. A convincing outer shape does not establish their feasibility. Reserve space and record assumptions rather than assigning invented performance to decorative components.

The scout's first role should be orbital survey and docking. Atmospheric entry and landing need a separate decision about heat protection, propulsion, landing attitude and crew orientation before an aerodynamic shape is finalised.

## Changes suggested by the current prototype

The existing model is a useful mechanics blockout. Its large open bay, universal downward gravity, decorative habitat ring, mostly blank hull slabs and bright emissive accents should not become fixed design commitments.

Keep the current playable route as a regression reference. Next, produce three original carrier silhouettes against the same functional diagram, one scout study, and one docking-to-navigation cutaway. Compare them at actual game resolution. Build a single material-and-lighting test compartment before remodelling the whole ship.

Acceptance questions: Can we identify the dock from approach range? Does each floor have a defined gravity regime? Does the interior fit inside the exterior? Can crew transfer without exposing a pressurised compartment? Are thrust/plume clearances and major thermal surfaces shown? Is the craft still legible as a small retro image? These questions should guide the next art review.

## Reference viewing list

1. [Steve Burg — Interstellar production concepts](https://steveburg.artstation.com/projects/96GNQ): study the exterior, docking hub, collar and cockpit as a connected design.
2. [North Front artists — The Expanse concept-art interview and gallery](https://magazine.artstation.com/2016/02/scenes-concept-art-expanse/): study elevations, blockouts and functional constraints.
3. [Anthony Ianni — production design interview](https://thewiderlens.ca/series/member-x-member/interview-with-production-designer-anthony-ianni/): further reference for physical ship interiors and production workflow.

Use these as reference sources. The next concept sheets should be original Chrononaut designs, with proposed features distinguished from demonstrated engineering.
