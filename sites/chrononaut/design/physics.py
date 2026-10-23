"""Prototype reference model. Units: light-years and years; c=1."""
from dataclasses import dataclass
from math import isfinite, sqrt


@dataclass(frozen=True)
class Segment:
    start: float
    position: float
    velocity: float
    duration: float

    def __post_init__(self):
        if not all(map(isfinite, (self.start, self.position, self.velocity, self.duration))):
            raise ValueError('Values must be finite')
        if abs(self.velocity) >= 1 or self.duration < 0 or self.start < 0:
            raise ValueError('Require |velocity| < c and nonnegative time')

    @property
    def proper_time(self):
        return self.duration * sqrt(1 - self.velocity ** 2)

    def receive_from_home(self, sent):
        """Earliest interception on this segment, or None. Home is x=0."""
        if not isfinite(sent) or sent < 0:
            raise ValueError('Invalid emission time')
        hits = []
        for direction in (-1, 1):
            t = (self.position - self.velocity * self.start + direction * sent) / (direction - self.velocity)
            if t >= sent and self.start <= t <= self.start + self.duration:
                hits.append(t)
        return min(hits) if hits else None


def round_trip(distance, speed):
    if not isfinite(distance) or distance <= 0 or not isfinite(speed) or not 0 < speed < 1:
        raise ValueError('Require positive distance and 0 < speed < c')
    leg = distance / speed
    return (Segment(0, 0, speed, leg), Segment(leg, distance, -speed, leg))


if __name__ == '__main__':
    for speed in (.6, .8, .95):
        legs = round_trip(4, speed)
        receptions = [t for leg in legs if (t := leg.receive_from_home(.5)) is not None]
        print(f'{speed:.2f}c: home={sum(s.duration for s in legs):.6f}y '
              f'ship={sum(s.proper_time for s in legs):.6f}y '
              f'invitation received home-year={min(receptions):.6f}')
