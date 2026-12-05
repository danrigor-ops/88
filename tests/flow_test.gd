extends SceneTree
## Full journey with the bot through the real main controller: godot --headless --script tests/flow_test.gd -- --bot --race
func _init() -> void:
	var m: Node = load("res://scripts/main.gd").new()
	root.add_child(m)
	var seen := {}
	var frames := 0
	var last := ""
	while frames < 60 * 60 * 40:
		m._physics_process(1.0 / 60.0)
		frames += 1
		var key: String = m.screen + ":" + str(m.race.stage["id"])
		if key != last:
			last = key
			seen[key] = true
			print("f=%d screen=%s stage=%s score=%d" % [frames, m.screen, m.race.stage["id"], int(m.journey["score"])])
		if m.screen == "ending":
			break
	print("ending reached: ", m.screen == "ending", " path=", m.journey["path"], " cars=", root.get_node("Settings").unlocked_cars, " crews=", root.get_node("Settings").unlocked_crews, " ach=", root.get_node("Settings").achievements.size())
	quit(0 if m.screen == "ending" else 1)
