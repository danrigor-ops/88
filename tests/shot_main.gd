extends Node
## Launches the real main scene, optionally waits N frames and saves a screenshot: -- --out=/tmp/x.png --frames=120 [main args]
func _ready() -> void:
	var out := "/tmp/main.png"; var frames := 120
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--frames="): frames = int(a.substr(9))
	var m: Node = load("res://scripts/main.gd").new()
	add_child(m)
	for i in frames:
		await get_tree().physics_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
