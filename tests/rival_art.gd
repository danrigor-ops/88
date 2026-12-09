extends Node
## Renders the four rival car sprites side by side: -- --out=/tmp/x.png
func _ready() -> void:
	var out := "/tmp/rival_art.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	var img := Image.create(4 * 64, 40, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.3, 0.3, 0.4))
	var i := 0
	for id in ["rocket", "rani", "tiger", "raja"]:
		var d: Dictionary = Rival.DEFS[id]
		var set: Array = Art.player_set(String(d["car"]), String(d["crew"]), String(d["color"]))
		var tex: Texture2D = ((set[2] as Array)[0] as Array)[0]
		img.blend_rect(tex.get_image(), Rect2i(0, 0, tex.get_width(), tex.get_height()), Vector2i(i * 64 + 2, 4))
		i += 1
	img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
	img.save_png(out)
	get_tree().quit()
