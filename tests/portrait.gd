extends SceneTree
func _init() -> void:
	var t: ImageTexture = ArtCrew.portrait("dracula")
	var im: Image = t.get_image()
	print(im.get_size(), " ", im.get_pixel(0,0), " ", im.get_pixel(20,10))
	im.save_png("/tmp/portrait.png")
	quit()
