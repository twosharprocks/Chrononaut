extends RefCounted
## Flat spacetime; stationary endpoints; light-years and Julian years, c = 1.
## Ideal 1 g proper acceleration, capped cruise, symmetric braking to rest.
const ACCEL := 9.80665 * 31557600.0 / 299792458.0

static func leg(distance: float, beta: float) -> Dictionary:
	assert(distance > 0 and beta > 0 and beta < 1)
	var eta_cap := .5 * log((1 + beta) / (1 - beta))
	var midpoint_gamma := 1 + ACCEL * distance / 2
	var eta := minf(eta_cap, log(midpoint_gamma + sqrt(midpoint_gamma * midpoint_gamma - 1)))
	var peak := tanh(eta)
	var gamma := cosh(eta)
	var acc_distance := (gamma - 1) / ACCEL
	var acc_time := sinh(eta) / ACCEL
	var acc_proper := eta / ACCEL
	var coast := maxf(0, distance - 2 * acc_distance)
	return {"distance": distance, "beta": peak, "acc_distance": acc_distance,
		"acc_time": acc_time, "acc_proper": acc_proper, "coast": coast,
		"earth": 2 * acc_time + coast / peak,
		"ship": 2 * acc_proper + coast / (peak * gamma)}

static func leg_at(l: Dictionary, time: float) -> Dictionary:
	var t := clampf(time, 0, l.earth)
	if t < l.acc_time:
		var u := ACCEL * t
		return {"x": (sqrt(1 + u * u) - 1) / ACCEL,
			"tau": log(u + sqrt(1 + u * u)) / ACCEL}
	if t > l.earth - l.acc_time:
		var u: float = ACCEL * (l.earth - t)
		return {"x": l.distance - (sqrt(1 + u * u) - 1) / ACCEL,
			"tau": l.ship - log(u + sqrt(1 + u * u)) / ACCEL}
	return {"x": l.acc_distance + l.beta * (t - l.acc_time),
		"tau": l.acc_proper + (t - l.acc_time) * sqrt(1 - l.beta * l.beta)}

static func mission(distance: float, beta: float, stay := 0.0) -> Dictionary:
	var l := leg(distance, beta)
	return {"leg": l, "stay": stay, "total": 2 * l.earth + stay, "proper": 2 * l.ship + stay}

static func at(m: Dictionary, time: float) -> Dictionary:
	var t := clampf(time, 0, m.total)
	if t <= m.leg.earth:
		return leg_at(m.leg, t)
	if t <= m.leg.earth + m.stay:
		return {"x": m.leg.distance, "tau": m.leg.ship + t - m.leg.earth}
	var s := leg_at(m.leg, t - m.leg.earth - m.stay)
	return {"x": m.leg.distance - s.x, "tau": m.leg.ship + m.stay + s.tau}

static func reception(m: Dictionary, sent: float) -> float:
	if sent < 0 or sent > m.total:
		return INF
	# Intercept Earth light ray x = t - sent with the traveller's worldline.
	var low := sent
	var high: float = m.total
	for i in 70:
		var t := (low + high) / 2
		if t - at(m, t).x < sent:
			low = t
		else:
			high = t
	return (low + high) / 2
