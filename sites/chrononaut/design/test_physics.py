import unittest
from physics import Segment, round_trip


class PhysicsChecks(unittest.TestCase):
    def test_reference_round_trip(self):
        a, b = round_trip(4, .8)
        self.assertAlmostEqual(a.duration + b.duration, 10)
        self.assertAlmostEqual(a.proper_time + b.proper_time, 6)
        self.assertAlmostEqual(b.position + b.velocity * b.duration, 0)

    def test_stationary_clock(self):
        self.assertEqual(Segment(0, 0, 0, 10).proper_time, 10)

    def test_moving_recipient(self):
        a, b = round_trip(4, .8)
        self.assertAlmostEqual(a.receive_from_home(.5), 2.5)
        self.assertIsNone(b.receive_from_home(.5))

    def test_signal_crosses_turnaround(self):
        a, b = round_trip(4, .95)
        self.assertIsNone(a.receive_from_home(.5))
        t = b.receive_from_home(.5)
        self.assertAlmostEqual(t, (8 + .5) / 1.95)
        self.assertAlmostEqual(b.position + b.velocity * (t - b.start), t - .5)

    def test_invalid_inputs(self):
        for speed in (0, 1, -1, float('nan')):
            with self.assertRaises(ValueError):
                round_trip(4, speed)
        with self.assertRaises(ValueError):
            Segment(0, 0, 1, 10)


if __name__ == '__main__':
    unittest.main()

