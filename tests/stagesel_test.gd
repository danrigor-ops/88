extends Node
## Starting the journey from a chosen stage: prints the resulting screen and stage.
func _ready() -> void:
	var m = load("res://scripts/main.gd").new()
	add_child(m)
	for i in 10:
		await get_tree().physics_frame
	m.activate("go:s3a")
	for i in 30:
		await get_tree().physics_frame
	print("RESULT screen=%s stage=%s mode=%s path=%s" % [m.screen, m.stage_id, m.mode, str(m.journey["path"])])
	get_tree().quit()
