extends SceneTree
func _init() -> void:
	Art.build()
	for d: String in ["easy", "normal", "hard"]:
		var line: String = d + ": "
		for sid in ["s1", "s3a", "s5"]:
			var r := Race.new(Stages.get_stage(sid), Cars.get_car("kampung"), d, "arcade")
			r.attach_rival(Story.rival_for(sid))
			r.bot = true
			var t := 0.0
			while r.state != "done" and r.state != "over" and t < 400.0:
				r.update(1.0 / 60.0, {})
				t += 1.0 / 60.0
			line += "%s[%s beaten=%s rival_fin=%s t=%.0f] " % [sid, r.state, r.rival_beaten, r.rival.finished, t]
		print(line)
	quit()
