extends Node
## Screenshot harness: godot --rendering-driver opengl3 --path . res://tests/shot.tscn -- --stage=s1 --out=/tmp/x.png --frames=300
func _ready() -> void:
	Art.build()
	var car := "kampung"; var crew := "locals"; var sid := "s1"; var out := "/tmp/shot.png"; var frames := 300
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--stage="): sid = a.substr(8)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--car="): car = a.substr(6)
		if a.begins_with("--crew="): crew = a.substr(7)
		if a.begins_with("--frames="): frames = int(a.substr(9))
	var v := RoadView.new(); add_child(v)
	var r := Race.new(Stages.get_stage(sid), Cars.get_car(car), "normal", "arcade")
	r.crew_id = crew
	r.bot = true
	v.set_race(r)
	for i in frames:
		r.update(1.0/60.0, {})
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
