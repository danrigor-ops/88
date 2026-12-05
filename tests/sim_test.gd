extends SceneTree
## Headless bot run of every stage: godot --headless --script tests/sim_test.gd

func _init() -> void:
	Art.build()
	var ok := true
	for st in Stages.LIST:
		var r := Race.new(st, Cars.get_car("kampung"), "normal", "arcade")
		r.bot = true
		var t := 0.0
		while r.state != "done" and r.state != "over" and t < 400.0:
			r.update(1.0 / 60.0, {})
			t += 1.0 / 60.0
		print("%s state=%s t=%.0f km=%.2f/%.2f score=%d ot=%d crash=%d top=%d" % [st["id"], r.state, t, r.result.get("km", r.pos / Cfg.UNITS_PER_KM), r.road.finish_dist / Cfg.UNITS_PER_KM, int(r.score), r.overtakes, r.crashes, int(r.top_kmh)])
		if r.state != "done":
			ok = false
	print("RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
