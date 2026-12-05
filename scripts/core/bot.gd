class_name Bot
extends RefCounted
## Autopilot used for the title-screen demo and automated tests.

static func read(r: Race, cap: float) -> Dictionary:
	var road: RoadModel = r.road
	var sp: float = r.speed / Cfg.MAX_SPEED
	var si: int = r.player_seg
	var ac: float = 0.0
	for k in 18:
		ac += road.curve[(si + k) % road.n]
	ac /= 18.0
	var target: float = minf(cap * float(r.car["top"]), 1.0 - minf(0.55, absf(ac) * 0.1))
	var brake: bool = false
	var block: bool = false     # slower same-direction car in or near our lane
	var right_clear: bool = true
	for k in range(-14, 64):
		var lst: Variant = road.cars[posmod(si + k, road.n)]
		if lst == null:
			continue
		for c: Traffic.Car in (lst as Array):
			var inlane: bool = absf(c.offset + 0.5) < 0.35
			if not c.oncoming and inlane and c.dz > -2800.0 and c.dz < 9000.0 and c.speed / Cfg.MAX_SPEED < sp + 0.25:
				block = true
			if absf(c.offset - 0.5) < 0.45 and c.dz > -3200.0 and c.dz < 17000.0:
				right_clear = false
	var want_right: bool = block and right_clear
	var lane: float = 0.5 if want_right else -0.5
	var lane_x: float = lane
	for k in range(1, 16):
		var lst2: Variant = road.cars[(si + k) % road.n]
		if lst2 == null:
			continue
		for c2: Traffic.Car in (lst2 as Array):
			if absf(c2.offset - lane_x) < 0.35 and c2.dz > 0.0 and c2.dz < 5200.0 and not c2.oncoming:
				var cs: float = c2.speed / Cfg.MAX_SPEED
				target = minf(target, cs * 0.92 + (0.12 if c2.dz > 2500.0 else 0.0))
				if c2.dz < 1800.0 and sp > cs:
					brake = true
	var drift: float = 0.44 * road.curve[si] * sp * sp
	var auth: float = clampf(sp * 2.2, 0.0, 1.0) * (1.9 - 0.35 * sp)
	var need: float = drift / maxf(0.3, auth)
	var err: float = lane - r.player_x
	var cmd: float = clampf(need + err * 3.0, -1.0, 1.0)
	return {"l": cmd < -0.15, "r": cmd > 0.15, "a": sp < target, "b": brake or sp > target + 0.1}
