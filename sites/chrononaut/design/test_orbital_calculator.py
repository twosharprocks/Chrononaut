import math
import unittest
from orbital_calculator import hohmann, flyby, RADII


class OrbitalChecks(unittest.TestCase):
    def test_earth_mars_reference(self):
        r = hohmann(RADII['Earth'], RADII['Mars'])
        self.assertAlmostEqual(r['flight_days'], 258.9, delta=.3)
        self.assertAlmostEqual(r['alignment_recurrence_days'], 780, delta=1)
        self.assertAlmostEqual(r['target_ahead_degrees_at_departure'], 44.3, delta=.2)
        self.assertAlmostEqual(r['heliocentric_departure_delta_v_km_s'], 2.945, delta=.01)

    def test_reverse_transfer(self):
        a, b = hohmann(1, 1.524), hohmann(1.524, 1)
        self.assertAlmostEqual(a['flight_days'], b['flight_days'])
        self.assertAlmostEqual(a['heliocentric_arrival_delta_v_km_s'],
                               b['heliocentric_departure_delta_v_km_s'])

    def test_flyby_conservation_and_energy_change(self):
        results = [flyby(1.26686534e8, 80000, (13.06, 0), (0, 5), s) for s in (-1, 1)]
        for r in results:
            self.assertAlmostEqual(r['outgoing_excess_km_s'], 5)
        self.assertGreater(results[0]['heliocentric_specific_energy_change_km2_s2'], 0)
        self.assertLess(results[1]['heliocentric_specific_energy_change_km2_s2'], 0)

    def test_distant_flyby_turns_less(self):
        near = flyby(1e8, 1e5, (10, 0), (0, 5))
        far = flyby(1e8, 1e6, (10, 0), (0, 5))
        self.assertGreater(near['turn_degrees'], far['turn_degrees'])

    def test_invalid_inputs(self):
        for radius in (0, -1, math.nan, math.inf):
            with self.assertRaises(ValueError):
                hohmann(radius, 2)
        with self.assertRaises(ValueError):
            hohmann(1, 1)
        with self.assertRaises(ValueError):
            flyby(1e8, 1e5, (10, 0), (0, 0))


if __name__ == '__main__':
    unittest.main()
