class_name Cars
extends RefCounted
## The six player cars. Stats are multipliers on the stock values.

static var LIST: Array = [
	{"id": "kampung", "name": "KAMPUNG 1.3", "type": "p_sedan", "color": "#d8262b", "top": 1.00, "acc": 1.00, "steer": 1.00, "grip": 1.00, "brake": 1.00, "mass": 1.00, "off": 1.00, "wet": 1.00,
	 "unlock": "Starter car", "blurb": "Boxy family sedan. Honest and balanced."},
	{"id": "cili", "name": "CILI 800", "type": "p_hatch", "color": "#e0b52a", "top": 0.86, "acc": 1.35, "steer": 1.20, "grip": 1.05, "brake": 1.10, "mass": 0.70, "off": 0.9, "wet": 1.0,
	 "unlock": "Clear any stage", "blurb": "Tiny hatchback. Quick off the line, light on the road."},
	{"id": "harimau", "name": "HARIMAU GT", "type": "p_coupe", "color": "#2e6bd6", "top": 1.10, "acc": 1.00, "steer": 1.10, "grip": 0.90, "brake": 1.00, "mass": 1.00, "off": 0.9, "wet": 0.85,
	 "unlock": "Reach Stage 3", "blurb": "Fast and edgy. Rewards a clean line."},
	{"id": "rimba", "name": "RIMBA 4X4", "type": "p_jeep", "color": "#3a8f4a", "top": 0.92, "acc": 1.05, "steer": 0.95, "grip": 1.05, "brake": 0.95, "mass": 1.30, "off": 1.70, "wet": 1.30,
	 "unlock": "Finish a rain stage", "blurb": "Muddy-tyre hero. Ignores grass and shrugs off rain."},
	{"id": "tauke", "name": "TAUKE EXPRESS", "type": "p_mpv", "color": "#cfd4da", "top": 1.04, "acc": 0.85, "steer": 0.85, "grip": 1.20, "brake": 1.25, "mass": 1.50, "off": 1.0, "wet": 1.15,
	 "unlock": "Overtake 60 vehicles in total", "blurb": "Heavy and planted. Hard to push around, slow to turn."},
	{"id": "legenda", "name": "LEGENDA '88", "type": "p_wedge", "color": "#f2f0e6", "top": 1.22, "acc": 1.15, "steer": 1.10, "grip": 0.80, "brake": 1.10, "mass": 0.90, "off": 0.8, "wet": 0.75,
	 "unlock": "Finish the journey", "blurb": "The 1988 dream machine. Brutal speed, twitchy grip."},
]

static func get_car(id: String) -> Dictionary:
	for c: Dictionary in LIST:
		if c["id"] == id:
			return c
	return LIST[0]
