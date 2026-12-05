extends Node
## Full journey with the bot through the real main controller:
## godot --headless --path . res://tests/flow_test.tscn -- --bot --race
func _ready() -> void:
	Settings.difficulty = "easy"
	var m: Node = load("res://scripts/main.gd").new()
	add_child(m)
	var frames := 0
	var last := ""
	var t0 := Time.get_ticks_msec()
	while frames < 60 * 60 * 40:
		m._physics_process(1.0 / 60.0)
		frames += 1
		var key: String = m.screen + ":" + str(m.race.stage["id"])
		if key != last:
			last = key
			print("f=%d screen=%s stage=%s score=%d t=%ds" % [frames, m.screen, m.race.stage["id"], int(m.journey["score"]), (Time.get_ticks_msec() - t0) / 1000])
		if m.screen == "ending":
			break
	print("ending reached: ", m.screen == "ending", " path=", m.journey["path"], " cars=", Settings.unlocked_cars, " crews=", Settings.unlocked_crews, " ach=", Settings.achievements.size(), " rivals_beaten=", Settings.rivals_beaten, " money=", Settings.money)
	get_tree().quit(0 if m.screen == "ending" else 1)
