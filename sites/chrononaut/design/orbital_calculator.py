"""Educational estimates; not a dated mission optimiser.
Run: python orbital_calculator.py --target Mars
     python orbital_calculator.py --flyby-demo
Internal units: km, seconds, km/s. No dependencies.
"""
import argparse
import json
import math

AU = 149597870.7
MU_SUN = 1.32712440018e11
DAY = 86400
# Fixed J2000 semimajor axes from JPL approximate-position table.
RADII = {'Venus': .72333566, 'Earth': 1.00000261, 'Mars': 1.52371034,
         'Jupiter': 5.202887, 'Saturn': 9.53667594,
         'Uranus': 19.18916464, 'Neptune': 30.06992276}


def positive(*values):
    if any(not math.isfinite(v) or v <= 0 for v in values):
        raise ValueError('Require finite positive values')


def hohmann(origin_au, destination_au):
    positive(origin_au, destination_au)
    if origin_au == destination_au:
        raise ValueError('Choose distinct orbit radii')
    r1, r2 = origin_au * AU, destination_au * AU
    a = (r1 + r2) / 2
    flight = math.pi * math.sqrt(a**3 / MU_SUN)
    n1, n2 = math.sqrt(MU_SUN / r1**3), math.sqrt(MU_SUN / r2**3)
    dv1 = math.sqrt(MU_SUN * (2/r1 - 1/a)) - math.sqrt(MU_SUN/r1)
    dv2 = math.sqrt(MU_SUN/r2) - math.sqrt(MU_SUN * (2/r2 - 1/a))
    phase = (math.degrees(math.pi - n2 * flight) + 180) % 360 - 180
    return {'flight_days': flight / DAY,
            'target_ahead_degrees_at_departure': phase,
            'alignment_recurrence_days': 2*math.pi/abs(n1-n2)/DAY,
            'heliocentric_departure_delta_v_km_s': abs(dv1),
            'heliocentric_arrival_delta_v_km_s': abs(dv2),
            'departure_C3_km2_s2_approx': dv1**2,
            'model': 'Circular coplanar Hohmann; no calendar dates or launch/capture model'}


def flyby(mu_planet, periapsis_km, planet_velocity, incoming_excess, turn_sign=1):
    """2D unpowered flyby. Periapsis is centre distance, not altitude.
    User supplies geometry. No encounter-date or planetary-clearance search.
    """
    positive(mu_planet, periapsis_km)
    if len(planet_velocity) != 2 or len(incoming_excess) != 2:
        raise ValueError('Require two-dimensional vectors')
    if not all(math.isfinite(v) for v in (*planet_velocity, *incoming_excess)):
        raise ValueError('Vectors must be finite')
    if turn_sign not in (-1, 1):
        raise ValueError('Turn sign must be +1 or -1')
    vinf = math.hypot(*incoming_excess)
    positive(vinf)
    eccentricity = 1 + periapsis_km * vinf**2 / mu_planet
    turn = turn_sign * 2 * math.asin(1 / eccentricity)
    x, y = incoming_excess
    outgoing = (x*math.cos(turn)-y*math.sin(turn), x*math.sin(turn)+y*math.cos(turn))
    before = tuple(a+b for a, b in zip(planet_velocity, incoming_excess))
    after = tuple(a+b for a, b in zip(planet_velocity, outgoing))
    return {'turn_degrees': math.degrees(turn),
            'incoming_excess_km_s': vinf, 'outgoing_excess_km_s': math.hypot(*outgoing),
            'heliocentric_speed_before_km_s': math.hypot(*before),
            'heliocentric_speed_after_km_s': math.hypot(*after),
            'heliocentric_specific_energy_change_km2_s2':
                (sum(v*v for v in after)-sum(v*v for v in before))/2,
            'model': 'Isolated patched-conic flyby; no route, epoch or safety validation'}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--origin', choices=RADII, default='Earth')
    parser.add_argument('--target', choices=RADII, default='Mars')
    parser.add_argument('--flyby-demo', action='store_true')
    args = parser.parse_args()
    if args.flyby_demo:
        # Rounded Jupiter parameters; illustrative vectors, not a mission.
        result = {str(s): flyby(1.26686534e8, 80000, (13.06, 0), (0, 5), s)
                  for s in (-1, 1)}
    else:
        if args.origin == args.target:
            parser.error('Origin and target must differ')
        result = hohmann(RADII[args.origin], RADII[args.target])
    print(json.dumps(result, indent=2))
