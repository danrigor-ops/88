extends Node
## Daily, Endless and Time-Attack-ghost flows driven by the bot: res://tests/modes_test.tscn
func _drive(m: Node, max_frames: int) -> int:
	var f := 0
	while f < max_frames and not (m.screen == "result"):
		m._physics_process(1.0 / 60.0)
		f += 1
	return f

func _ready() -> void:
	Settings.difficulty = "easy"
	var m: Node = load("res://scripts/main.gd").new()
	add_child(m)
	m.args = PackedStringArray(["--bot"])
	var ok := true
	# daily
	m.start_daily()
	var f := _drive(m, 60 * 400)
	print("daily stage=", m.stage_id, " mod=", m.daily_info["name"], " state=", m.race.state, " score=", int(m.race.score), " frames=", f, " streak=", Settings.daily_streak, " best=", Settings.daily)
	# endless: chain two stages
	m.start_endless()
	for k in 3:
		f = _drive(m, 60 * 400)
		print("endless k=", k, " stage=", m.stage_id, " state=", m.race.state, " stages=", m.endless["stages"], " score=", m.endless["score"], " carry=", m.endless["carry"])
		if m.race.state == "done":
			m.activate("next_endless")
		else:
			break
	print("endless best=", Settings.endless_best)
	# time attack with ghost
	m.mode = "time_attack"
	m.stage_id = "s1"
	m._begin_stage()
	f = _drive(m, 60 * 400)
	print("ta run1 state=", m.race.state, " ghost saved=", Settings.ghosts.has("s1|kampung"), " samples=", (Settings.ghosts.get("s1|kampung", {"p": []})["p"] as Array).size())
	m._begin_stage()
	print("ta run2 had_ghost=", m.had_ghost, " ghost_at=", m.race.ghost_at())
	for i in 600:
		m._physics_process(1.0 / 60.0)
	print("ghost after 10s=", m.race.ghost_at(), " player pos=", m.race.pos)
	print("paints=", Settings.unlocked_paints, " ach=", Settings.achievements)
	get_tree().quit(0)
