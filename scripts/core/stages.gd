class_name Stages
extends RefCounted
## Data-driven stage definitions. Add a dictionary here to add a stage.
## theme/zones pick scenery; time = day|dawn|dusk|night; weather = clear|rain|storm|fog

const C := {"e": 1.5, "m": 3.0, "h": 4.5, "x": 5.5}
const HL := {"l": 12.0, "m": 26.0, "h": 44.0}

static var LIST: Array = _make()

static func _make() -> Array:
	var s1_layout: Array = [
		[40, 110, 40, 0.0, 0.0], [60, 100, 60, 1.5, 12.0], [40, 80, 40, 0.0, -12.0], [60, 120, 60, -3.0, 26.0],
		[40, 100, 40, 0.0, -13.0], [50, 70, 50, 4.5, 0.0], [30, 120, 30, 0.0, 12.0], [60, 100, 60, -1.5, -12.0],
		[70, 130, 70, 3.0, 44.0], [40, 60, 40, 0.0, -44.0], [50, 80, 50, -4.5, 0.0], [40, 140, 40, 0.0, 26.0],
		[60, 90, 60, 3.0, -26.0], [50, 70, 50, -5.5, 0.0], [40, 130, 40, 0.0, 12.0], [70, 100, 70, 1.5, -12.0],
		[40, 100, 40, -3.0, 26.0], [50, 70, 50, 4.5, -26.0], [40, 110, 40, 0.0, 0.0], [60, 100, 60, -1.5, 12.0]]
	return [
		{"id": "s1", "name": "MELAKA COASTAL RUN", "short": "MELAKA", "level": 1, "theme": "coast", "time": "day", "weather": "clear",
		 "layout": s1_layout, "mirror": true, "seed": 1988, "traffic": 9, "start_time": 100.0, "cp_bonus": 45.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.24, "coast"], [0.24, 0.42, "kampung"], [0.42, 0.58, "coast"], [0.58, 0.72, "town"], [0.72, 0.82, "kampung"], [0.82, 1.0, "coast"]],
		 "next": ["s2a", "s2b"], "map": Vector2(168, 196), "music": "kampung", "blurb": "Sunny coastal highway. Palms, kampung and warung."},
		{"id": "s2a", "name": "CAMERON HIGHLANDS CLIMB", "short": "CAMERON", "level": 2, "theme": "highland", "time": "day", "weather": "fog", "fog": 0.35,
		 "gen": {"segs": 8300, "curve": 3.6, "hill": 36.0, "straight": 0.18}, "seed": 2201, "traffic": 8, "start_time": 100.0, "cp_bonus": 42.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.3, "pine"], [0.3, 0.6, "tea"], [0.6, 0.8, "pine"], [0.8, 1.0, "tea"]],
		 "next": ["s3a", "s3b"], "map": Vector2(186, 108), "music": "pantai", "blurb": "Tight bends, mist and tea terraces."},
		{"id": "s2b", "name": "EAST COAST SUNSET DASH", "short": "KUANTAN", "level": 2, "theme": "coast", "time": "dusk", "weather": "clear",
		 "gen": {"segs": 8800, "curve": 2.4, "hill": 14.0, "straight": 0.5}, "seed": 2202, "traffic": 11, "start_time": 95.0, "cp_bonus": 40.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.35, "coast"], [0.35, 0.5, "kampung"], [0.5, 1.0, "coast"]],
		 "next": ["s3a", "s3b"], "map": Vector2(228, 132), "music": "pantai", "blurb": "Long beach straights under an orange sky."},
		{"id": "s3a", "name": "KLANG HARBOUR NIGHT RUSH", "short": "KLANG", "level": 3, "theme": "city", "time": "night", "weather": "clear",
		 "gen": {"segs": 8600, "curve": 2.8, "hill": 10.0, "straight": 0.4}, "seed": 3301, "traffic": 13, "start_time": 100.0, "cp_bonus": 40.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.3, "city"], [0.3, 0.6, "port"], [0.6, 1.0, "city"]],
		 "next": ["s4a", "s4b"], "map": Vector2(156, 156), "music": "neon", "blurb": "Neon lights, container yards and heavy traffic."},
		{"id": "s3b", "name": "PAHANG MONSOON TRAIL", "short": "PAHANG", "level": 3, "theme": "jungle", "time": "dusk", "weather": "rain",
		 "gen": {"segs": 8300, "curve": 4.2, "hill": 28.0, "straight": 0.15}, "seed": 3302, "traffic": 8, "start_time": 105.0, "cp_bonus": 45.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.5, "jungle"], [0.5, 0.65, "village"], [0.65, 1.0, "jungle"]],
		 "next": ["s4a", "s4b"], "map": Vector2(204, 156), "music": "rimba", "blurb": "Heavy rain on a slick jungle road."},
		{"id": "s4a", "name": "PENANG BRIDGE RUN", "short": "PENANG", "level": 4, "theme": "bridge", "time": "night", "weather": "rain", "rain": 0.55,
		 "gen": {"segs": 9000, "curve": 2.0, "hill": 8.0, "straight": 0.6}, "seed": 4401, "traffic": 12, "start_time": 100.0, "cp_bonus": 40.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.2, "city"], [0.2, 0.85, "bridge"], [0.85, 1.0, "city"]],
		 "next": ["s5"], "map": Vector2(146, 70), "music": "neon", "blurb": "Night crossing in light rain."},
		{"id": "s4b", "name": "TITIWANGSA RIDGE", "short": "TITIWANGSA", "level": 4, "theme": "highland", "time": "dawn", "weather": "fog", "fog": 0.25,
		 "gen": {"segs": 8500, "curve": 4.4, "hill": 44.0, "straight": 0.12}, "seed": 4402, "traffic": 9, "start_time": 105.0, "cp_bonus": 45.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.4, "pine"], [0.4, 0.7, "rocks"], [0.7, 1.0, "pine"]],
		 "next": ["s5"], "map": Vector2(178, 88), "music": "pantai", "blurb": "Dawn on the mountain spine. Fast, steep, sharp."},
		{"id": "s5", "name": "SABAH SUMMIT ROAD", "short": "SABAH", "level": 5, "theme": "mountain", "time": "dusk", "weather": "clear",
		 "gen": {"segs": 9500, "curve": 4.8, "hill": 48.0, "straight": 0.1}, "seed": 5501, "traffic": 10, "start_time": 110.0, "cp_bonus": 40.0, "cp": [0.25, 0.5, 0.75],
		 "zones": [[0.0, 0.3, "jungle"], [0.3, 0.7, "rocks"], [0.7, 1.0, "mountain"]],
		 "next": [], "map": Vector2(392, 104), "music": "sabah", "blurb": "The final climb up the Sabah summit road."},
	]

static func get_stage(id: String) -> Dictionary:
	for s: Dictionary in LIST:
		if s["id"] == id:
			return s
	return LIST[0]

static func has_fork(stage: Dictionary) -> bool:
	return (stage["next"] as Array).size() == 2

## All possible routes through the journey as arrays of stage ids.
static func all_routes() -> Array:
	var out: Array = []
	_walk("s1", [], out)
	return out

static func _walk(id: String, path: Array, out: Array) -> void:
	var p: Array = path.duplicate()
	p.append(id)
	var nx: Array = get_stage(id)["next"]
	if nx.is_empty():
		out.append(p)
		return
	for n: String in nx:
		_walk(n, p, out)
