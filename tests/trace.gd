extends SceneTree
func _init() -> void:
	Art.build()
	var r := Race.new(Stages.get_stage("s1"), Cars.get_car("kampung"), "normal", "arcade")
	r.bot = true
	for f in 3600:
		r.update(1.0/60.0, {})
		if f % 120 == 0:
			print("t=%d st=%s pos=%.0f kmh=%.0f x=%.2f gear=%d off=%s time=%.1f" % [f/60, r.state, r.pos, r.kmh(), r.player_x, r.gear, r.off, r.time])
	quit()
