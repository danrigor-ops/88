extends Node
## Persistent settings and progress (user://save.json).

const PATH := "user://save.json"
var music_vol: float = 0.7
var sfx_vol: float = 0.8
var difficulty: String = "normal"
var car_id: String = "kampung"
var station: int = 0
var unlocked_cars: Array = ["kampung"]
var money: int = 0
var upgrades: Dictionary = {}       # car_id -> {engine, tires, brakes, charm}
var rivals_beaten: Array = []
var paint: String = "stock"
var unlocked_paints: Array = ["stock"]
var daily: Dictionary = {}          # "YYYY-MM-DD" -> best score
var daily_streak: int = 0
var daily_last: String = ""
var endless_best: Dictionary = {"score": 0, "stages": 0}
var ghosts: Dictionary = {}         # "stage|car" -> {"p": [...], "x": [...]}
var crew_id: String = "locals"
var unlocked_crews: Array = ["locals"]
var seen_stages: Array = []
var best: Dictionary = {}            # "stage|car" -> best time (time attack)
var high_scores: Dictionary = {}     # stage id -> score
var achievements: Array = []
var stats: Dictionary = {"overtakes": 0, "km": 0.0, "crashes": 0, "journeys": 0, "runs": 0}
var endings: Array = []

func _ready() -> void:
	load_save()

func load_save() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		for k in (d as Dictionary):
			if k in self:
				set(k, d[k])

func save() -> void:
	var d := {}
	for k in ["music_vol", "sfx_vol", "difficulty", "car_id", "money", "upgrades", "rivals_beaten", "paint", "unlocked_paints", "daily", "daily_streak", "daily_last", "endless_best", "ghosts", "crew_id", "unlocked_crews", "station", "unlocked_cars", "seen_stages", "best", "high_scores", "achievements", "stats", "endings", "touch_ui", "seen_help", "last_stage"]:
		d[k] = get(k)
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d))

func unlock_car(id: String) -> bool:
	if id in unlocked_cars:
		return false
	unlocked_cars.append(id)
	save()
	return true

func award(id: String) -> bool:
	if id in achievements:
		return false
	achievements.append(id)
	save()
	return true

var touch_ui: bool = false
var seen_help: bool = false
var last_stage: String = "s1"

func unlock_crew(id: String) -> bool:
	if id in unlocked_crews:
		return false
	unlocked_crews.append(id)
	save()
	return true

func unlock_paint(id: String) -> bool:
	if id in unlocked_paints:
		return false
	unlocked_paints.append(id)
	save()
	return true

const UPG := [
	{"id": "engine", "name": "ENGINE", "desc": "+2.5% SPEED +4% ACCEL"},
	{"id": "tires", "name": "TYRES", "desc": "+4% GRIP +3% STEER"},
	{"id": "brakes", "name": "BRAKES", "desc": "+5% BRAKE +3% OFFROAD"},
	{"id": "charm", "name": "LUCKY CHARM", "desc": "+4% CP TIME +2% START"},
]
const UPG_MAX := 5

func upg_level(car: String, id: String) -> int:
	return int((upgrades.get(car, {}) as Dictionary).get(id, 0))

func upg_cost(car: String, id: String) -> int:
	return 250 * (upg_level(car, id) + 1)

func buy_upgrade(car: String, id: String) -> bool:
	var lv: int = upg_level(car, id)
	var cost: int = upg_cost(car, id)
	if lv >= UPG_MAX or money < cost:
		return false
	money -= cost
	if not upgrades.has(car):
		upgrades[car] = {}
	(upgrades[car] as Dictionary)[id] = lv + 1
	save()
	return true

## Car definition with upgrade multipliers applied.
func upgraded_car(base: Dictionary) -> Dictionary:
	var c: Dictionary = base.duplicate()
	var id: String = String(base["id"])
	var e: int = upg_level(id, "engine")
	var t: int = upg_level(id, "tires")
	var b: int = upg_level(id, "brakes")
	c["top"] = float(c["top"]) * (1.0 + 0.025 * e)
	c["acc"] = float(c["acc"]) * (1.0 + 0.04 * e)
	c["grip"] = float(c["grip"]) * (1.0 + 0.04 * t)
	c["steer"] = float(c["steer"]) * (1.0 + 0.03 * t)
	c["brake"] = float(c["brake"]) * (1.0 + 0.05 * b)
	c["off"] = float(c["off"]) * (1.0 + 0.03 * b)
	return c

func charm_mods(car: String) -> Dictionary:
	var l: int = upg_level(car, "charm")
	return {"bonus": 1.0 + 0.04 * l, "time": 1.0 + 0.02 * l}


func _unhandled_key_input(event: InputEvent) -> void:
	# Desktop: F11 or Alt+Enter toggles fullscreen.
	if OS.has_feature("web") or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed):
		var fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fs else DisplayServer.WINDOW_MODE_FULLSCREEN)
		get_viewport().set_input_as_handled()
