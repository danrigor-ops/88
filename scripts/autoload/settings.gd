extends Node
## Persistent settings and progress (user://save.json).

const PATH := "user://save.json"
var music_vol: float = 0.7
var sfx_vol: float = 0.8
var difficulty: String = "normal"
var car_id: String = "kampung"
var station: int = 0
var unlocked_cars: Array = ["kampung"]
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
	for k in ["music_vol", "sfx_vol", "difficulty", "car_id", "paint", "unlocked_paints", "daily", "daily_streak", "daily_last", "endless_best", "ghosts", "crew_id", "unlocked_crews", "station", "unlocked_cars", "seen_stages", "best", "high_scores", "achievements", "stats", "endings", "touch_ui"]:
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
