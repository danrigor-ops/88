class_name Meta
extends RefCounted
## Achievements, car unlocks and endings: pure rules, no UI.

const ACH := [
	{"id": "first", "name": "FIRST CHEQUERED FLAG", "desc": "Finish any stage."},
	{"id": "clean", "name": "CLEAN SHEET", "desc": "Finish a stage without a crash."},
	{"id": "pass50", "name": "TRAFFIC WHISPERER", "desc": "Overtake 50 vehicles in one stage."},
	{"id": "top", "name": "TOP OF THE DIAL", "desc": "Reach 180 km/h."},
	{"id": "rain", "name": "MONSOON DRIVER", "desc": "Finish a rain stage."},
	{"id": "night", "name": "NIGHT OWL", "desc": "Finish a night stage."},
	{"id": "fog", "name": "INTO THE MIST", "desc": "Finish a foggy stage."},
	{"id": "journey", "name": "LAND'S END", "desc": "Complete the full journey."},
	{"id": "cars3", "name": "GARAGE PARTY", "desc": "Unlock three cars."},
	{"id": "cars6", "name": "COLLECTOR", "desc": "Unlock all six cars."},
	{"id": "ta", "name": "AGAINST THE CLOCK", "desc": "Set a time attack record."},
	{"id": "hard", "name": "NO MERCY", "desc": "Finish a stage on Hard."},
	{"id": "both", "name": "TWO ROADS", "desc": "Discover both routes at a junction."},
	{"id": "crews5", "name": "FULL HOUSE", "desc": "Unlock five driver crews."},
	{"id": "crews10", "name": "MONSTER MASH", "desc": "Unlock every driver crew."},
	{"id": "daily1", "name": "DAILY DRIVER", "desc": "Finish a daily challenge."},
	{"id": "daily7", "name": "WEEK STREAK", "desc": "Play the daily challenge 7 days in a row."},
	{"id": "endless3", "name": "ENDLESS ROAD", "desc": "Survive 3 stages in Endless."},
	{"id": "ghost", "name": "RACE YOURSELF", "desc": "Beat your own ghost in time attack."},
	{"id": "paints", "name": "FRESH COAT", "desc": "Unlock four paint jobs."},
	{"id": "rival1", "name": "RIVAL DOWN", "desc": "Beat a rival to the finish."},
	{"id": "rivals4", "name": "KING OF THE ROAD", "desc": "Beat all four rivals."},
	{"id": "upg1", "name": "TUNER", "desc": "Buy your first upgrade."},
	{"id": "upgmax", "name": "FULLY LOADED", "desc": "Max out one upgrade."},
	{"id": "ot500", "name": "ROAD HOG", "desc": "Overtake 500 vehicles in total."},
]

const PAINTS := [
	{"id": "stock", "name": "STOCK", "color": "", "unlock": "Default"},
	{"id": "white", "name": "PEARL WHITE", "color": "#f2f0e6", "unlock": "Finish any stage"},
	{"id": "black", "name": "MIDNIGHT", "color": "#25262e", "unlock": "Finish a night stage"},
	{"id": "blue", "name": "KL BLUE", "color": "#2e6bd6", "unlock": "Overtake 150 vehicles in total"},
	{"id": "green", "name": "RIMBA GREEN", "color": "#2f9a4a", "unlock": "Finish the journey"},
	{"id": "pink", "name": "BUNGA PINK", "color": "#f070a8", "unlock": "Finish a daily challenge"},
	{"id": "flame", "name": "FLAME", "color": "#ff6a1a", "unlock": "Survive 3 stages in Endless"},
	{"id": "gold", "name": "GOLD '88", "color": "#e0b52a", "unlock": "Unlock every crew"},
]

static func paint_color(id: String) -> String:
	for p: Dictionary in PAINTS:
		if p["id"] == id:
			return String(p["color"])
	return ""

const ENDINGS := {
	"legend": {"title": "THE LEGEND OF '88", "text": ["You crossed the country without a scratch.", "Kampung elders still tell of the car", "that never touched the brakes."]},
	"urban": {"title": "LIGHTS OF THE CITY", "text": ["Neon and bridges: the fast road through the cities.", "The summit welcomed a driver", "with the city still in their eyes."]},
	"wild": {"title": "THE LONG WAY ROUND", "text": ["Jungle, coast and ridge: the old roads.", "At the top of Sabah the mist", "cleared just for you."]},
	"mixed": {"title": "SUMMIT AT DUSK", "text": ["A bit of everything, all the way up.", "The road is never the same twice.", "Tomorrow, take the other fork."]},
}

static func ending_for(path: Array, crashes: int) -> String:
	if crashes == 0:
		return "legend"
	var a := 0
	var b := 0
	for id: String in path:
		if id.ends_with("a"):
			a += 1
		elif id.ends_with("b"):
			b += 1
	if a >= 3:
		return "urban"
	if b >= 3:
		return "wild"
	return "mixed"

static func _paint_name(id: String) -> String:
	for p: Dictionary in PAINTS:
		if p["id"] == id:
			return String(p["name"])
	return id

static func ach_name(id: String) -> String:
	for a: Dictionary in ACH:
		if a["id"] == id:
			return String(a["name"])
	return id

## Update stats/unlocks/achievements after a run. Returns a list of {kind, text} notices.
static func after_race(res: Dictionary, stage: Dictionary, car: Dictionary, mode: String) -> Array:
	var notes: Array = []
	var S: Node = Settings
	S.stats["runs"] = int(S.stats.get("runs", 0)) + 1
	S.stats["overtakes"] = int(S.stats.get("overtakes", 0)) + int(res["overtakes"])
	S.stats["km"] = float(S.stats.get("km", 0.0)) + float(res["km"])
	S.stats["crashes"] = int(S.stats.get("crashes", 0)) + int(res["crashes"])
	var done: bool = bool(res["done"])
	var got: Array = []
	var earned: int = int(float(res["score"]) / 40.0)
	S.money = int(S.money) + earned
	res["money"] = earned
	if bool(res.get("rival_beaten", false)):
		got.append("rival1")
		var rid: String = String(res.get("rival", ""))
		if rid != "" and not (rid in S.rivals_beaten):
			S.rivals_beaten.append(rid)
		if (S.rivals_beaten as Array).size() >= 4:
			got.append("rivals4")
	if done:
		got.append("first")
		if int(res["crashes"]) == 0:
			got.append("clean")
		if stage["weather"] == "rain":
			got.append("rain")
		if stage["weather"] == "fog":
			got.append("fog")
		if stage["time"] == "night":
			got.append("night")
		if res["diff"] == "hard":
			got.append("hard")
		if mode == "arcade":
			var hs: Dictionary = S.high_scores
			var sid: String = String(stage["id"])
			if int(res["score"]) > int(hs.get(sid, 0)):
				hs[sid] = int(res["score"])
		if S.unlock_car("cili"):
			notes.append({"kind": "car", "text": "CILI 800"})
		if stage["weather"] == "rain" and S.unlock_car("rimba"):
			notes.append({"kind": "car", "text": "RIMBA 4X4"})
	if int(res["overtakes"]) >= 50:
		got.append("pass50")
	if float(res["top"]) >= 180.0:
		got.append("top")
	var pn: Array = []
	if done:
		pn.append("white")
		if stage["time"] == "night":
			pn.append("black")
	if int(S.stats["overtakes"]) >= 150:
		pn.append("blue")
	if mode == "daily" and done:
		pn.append("pink")
	if mode == "endless" and int(res.get("endless_stages", 0)) >= 3:
		pn.append("flame")
	for pid: String in pn:
		if S.unlock_paint(pid):
			notes.append({"kind": "paint", "text": String(_paint_name(pid))})
	var cn: Array = []
	if done and stage["time"] == "night":
		cn.append("dracula")
	if done and stage["weather"] == "rain":
		cn.append("frank")
	if done and stage["weather"] == "fog":
		cn.append("wolf")
	if done and int(res["crashes"]) == 0:
		cn.append("hantu")
	if float(res["top"]) >= 180.0:
		cn.append("witch")
	if int(S.stats["overtakes"]) >= 100:
		cn.append("mummy")
	if int(S.stats["crashes"]) >= 10:
		cn.append("ghost")
	if mode == "time_attack" and done and bool(res.get("record", false)):
		cn.append("circus")
	for cid: String in cn:
		if S.unlock_crew(cid):
			notes.append({"kind": "crew", "text": String(ArtCrew.get_crew(cid)["name"])})
	if int(S.stats["overtakes"]) >= 60 and S.unlock_car("tauke"):
		notes.append({"kind": "car", "text": "TAUKE EXPRESS"})
	if int(S.stats["overtakes"]) >= 500:
		got.append("ot500")
	if int(stage["level"]) >= 3 and S.unlock_car("harimau"):
		notes.append({"kind": "car", "text": "HARIMAU GT"})
	return _award(got, notes)

static func journey_done() -> Array:
	var notes: Array = []
	var S: Node = Settings
	S.stats["journeys"] = int(S.stats.get("journeys", 0)) + 1
	if S.unlock_car("legenda"):
		notes.append({"kind": "car", "text": "LEGENDA '88"})
	if S.unlock_paint("green"):
		notes.append({"kind": "paint", "text": _paint_name("green")})
	if S.unlock_crew("alien"):
		notes.append({"kind": "crew", "text": "ALIEN ABDUCTORS"})
	return _award(["journey"], notes)

static func _award(got: Array, notes: Array) -> Array:
	var S: Node = Settings
	var n: int = (S.unlocked_cars as Array).size()
	if (S.unlocked_crews as Array).size() >= ArtCrew.CREWS.size() and S.unlock_paint("gold"):
		notes.append({"kind": "paint", "text": _paint_name("gold")})
	if (S.unlocked_paints as Array).size() >= 4:
		got.append("paints")
	var nc: int = (S.unlocked_crews as Array).size()
	if nc >= 5:
		got.append("crews5")
	if nc >= ArtCrew.CREWS.size():
		got.append("crews10")
	if n >= 3:
		got.append("cars3")
	if n >= 6:
		got.append("cars6")
	for id: String in got:
		if S.award(id):
			notes.append({"kind": "ach", "text": ach_name(id)})
	S.save()
	return notes
