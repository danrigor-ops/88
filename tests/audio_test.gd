extends SceneTree
func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var sfx := Synth.make_sfx()
	print("sfx ", sfx.size(), " in ", Time.get_ticks_msec() - t0, "ms")
	for id in Synth.STATIONS:
		t0 = Time.get_ticks_msec()
		var m := Synth.make_music(id, 8)
		print(id, " len=", m.data.size() / 2.0 / Synth.RATE, "s in ", Time.get_ticks_msec() - t0, "ms")
	quit()
