extends Node
## Entry point: builds art, then runs a race (headless smoke test supported).

var view: RoadView
var race: Race
var acc: float = 0.0

func _ready() -> void:
	Art.build()
	view = RoadView.new()
	add_child(view)
	var args := OS.get_cmdline_user_args()
	var sid := "s1"
	for a in args:
		if a.begins_with("--stage="):
			sid = a.substr(8)
	race = Race.new(Stages.get_stage(sid), Cars.get_car("kampung"), "normal", "arcade")
	view.set_race(race)
	if "--bot" in args:
		race.bot = true

func _physics_process(dt: float) -> void:
	var inp := {"l": Input.is_key_pressed(KEY_LEFT), "r": Input.is_key_pressed(KEY_RIGHT), "a": Input.is_key_pressed(KEY_UP), "b": Input.is_key_pressed(KEY_DOWN)}
	race.update(dt, inp)
