class_name RoadBuilder
extends RefCounted
## Procedural layout generator: produces [enter, hold, leave, curve, hill] rows.

static func gen_rows(seed_v: int, total_segs: int, curve_max: float, hill_max: float, straight_p: float) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var rows: Array = [[40, 110, 40, 0.0, 0.0]]
	var used: int = 190
	var dir: float = 1.0 if rng.randf() < 0.5 else -1.0
	var hill_sign: float = 1.0
	while used < total_segs - 700:
		var en: int = rng.randi_range(30, 70)
		var ho: int = rng.randi_range(50, 150)
		var le: int = rng.randi_range(30, 70)
		var curve: float = 0.0
		if rng.randf() > straight_p:
			curve = dir * rng.randf_range(curve_max * 0.35, curve_max)
			if rng.randf() < 0.7:
				dir = -dir      # tend to alternate: S-bends
		var hill: float = 0.0
		if hill_max > 0.0 and rng.randf() < 0.75:
			hill = hill_sign * rng.randf_range(hill_max * 0.25, hill_max)
			hill_sign = -hill_sign
		rows.append([en, ho, le, curve, hill])
		used += en + ho + le
	return rows
