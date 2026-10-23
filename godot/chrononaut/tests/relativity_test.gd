extends SceneTree
const P = preload("res://scripts/relativity.gd")
var checks := 0

func near(a: float, b: float, tolerance := 1e-8) -> void:
	checks += 1
	if absf(a - b) > tolerance:
		push_error("Mismatch: %.12f versus %.12f" % [a, b])
		quit(1)
		assert(false)

func _initialize() -> void:
	# Independent identities: no-coast symmetric 1 g travel, t=2 sqrt((d/2)^2+d/a).
	var short_leg := P.leg(.01, .99)
	near(short_leg.earth, 2 * sqrt(pow(.01 / 2, 2) + .01 / P.ACCEL))
	near(short_leg.coast, 0)
	for distance in [4.24, 5.96, 10.45]:
		for beta in [.5, .8, .99]:
			for stay in [0.0, 2.0]:
				var m := P.mission(distance, beta, stay)
				near(P.at(m, 0).x, 0)
				near(P.at(m, 0).tau, 0)
				near(P.at(m, m.leg.earth).x, distance)
				near(P.at(m, m.leg.earth + stay).tau, m.leg.ship + stay)
				near(P.at(m, m.total).x, 0)
				near(P.at(m, m.total).tau, m.proper)
				assert(m.total > m.proper)
				near(m.total - P.mission(distance, beta).total, stay)
				near(m.proper - P.mission(distance, beta).proper, stay)
				# Continuous position/proper time across acceleration, coast and turnaround.
				for t in [m.leg.acc_time, m.leg.earth - m.leg.acc_time, m.leg.earth, m.leg.earth + stay]:
					near(P.at(m, t - 1e-7).x, P.at(m, t + 1e-7).x, 3e-7)
					near(P.at(m, t - 1e-7).tau, P.at(m, t + 1e-7).tau, 3e-7)
				# Numerically differentiate worldline and verify d(tau)/dt = sqrt(1-v^2).
				for f in [.03, .17, .38, .65, .91]:
					var t: float = m.total * f
					var before := P.at(m, t - 1e-5)
					var after := P.at(m, t + 1e-5)
					var v: float = (after.x - before.x) / 2e-5
					near((after.tau - before.tau) / 2e-5, sqrt(1 - v * v), 1e-6)
				var previous := 0.0
				for sent in [.5, 2.0, 5.0, 10.0, 15.0, 20.0, 30.0]:
					var received := P.reception(m, sent)
					if sent > m.total:
						assert(is_inf(received))
						continue
					near(received - P.at(m, received).x, sent)
					assert(received >= previous and received >= sent)
					previous = received
	# Numerical fixture independently emitted by the pre-existing browser model.
	var fixtures = JSON.parse_string(FileAccess.get_file_as_string("res://tests/journey-fixtures.json"))
	for fixture in fixtures:
		var m := P.mission(fixture.distance, fixture.beta, fixture.stay)
		near(m.total, fixture.total)
		near(m.proper, fixture.proper)
		for sample in fixture.samples:
			near(P.at(m, sample.t).x, sample.x)
			near(P.at(m, sample.t).tau, sample.tau)
	print("RELATIVITY PASS: %d numerical comparisons, causal intercepts, continuity and browser parity" % checks)
	quit()
