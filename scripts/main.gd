extends Node
## Game controller: screens, input, race lifecycle, journey.

const W := 480
const H := 270

var view: RoadView
var ui: UiLayer
var race: Race
var screen: String = "title"
var menu: Array = []
var menu_rects: Array = []
var sel: int = 0
var paused: bool = false
var mode: String = "arcade"
var journey: Dictionary = {"path": [], "score": 0, "crashes": 0, "overtakes": 0}
var stage_id: String = "s1"
var notices: Array = []
var garage_i: int = 0
var crew_i: int = 0
var ach_page: int = 0
var mods: Dictionary = {}
var daily_info: Dictionary = {}
var endless: Dictionary = {"stages": 0, "score": 0, "carry": 0.0}
var had_ghost: bool = false
var paint_i: int = 0
var story_t: float = 0.0
var intro_t: float = -1.0
var help_then_start: bool = false
var rival_line: String = ""
var shop_msg: String = ""
var ta_list: Array = []
var title_t: float = 0.0
var credits_t: float = 0.0
var ending_id: String = ""
var station_t: float = 0.0
var touches: Dictionary = {}
var bolt_seen: bool = false
var prev_lightning: float = 0.0
var transition: float = 0.0
var transition_cb: Callable
var new_best: bool = false
var args: PackedStringArray
var auto_quit_frames: int = 0
var fps_i: int = 0

func _ready() -> void:
	args = OS.get_cmdline_user_args()
	Art.build()
	_register_inputs()
	view = RoadView.new()
	add_child(view)
	ui = UiLayer.new()
	ui.drawer = Callable(self, "_draw_ui")
	add_child(ui)
	if DisplayServer.is_touchscreen_available() or "--touch" in args:
		Settings.touch_ui = true
	if "--notouch" in args:
		Settings.touch_ui = false
	Sfx.apply_volumes()
	_start_demo()
	if args.is_empty():
		intro_t = -1.0
		_goto("intro")
	else:
		_goto("title")
	if "--race" in args:
		start_arcade(true)
		for a in args:
			if a.begins_with("--stage="):
				stage_id = a.substr(8)
				_begin_stage()
	for a in args:
		if a.begins_with("--screen="):
			var sc: String = a.substr(9)
			if sc == "ending":
				journey = {"path": ["s1", "s2a", "s3a", "s4a", "s5"], "score": 123456, "crashes": 3, "overtakes": 80}
			_goto(sc)
		if a.begins_with("--intro-t="):
			intro_t = float(a.substr(10))
		if a.begins_with("--money="):
			Settings.money = int(a.substr(8))
		if a.begins_with("--unlock-all"):
			for c: Dictionary in Cars.LIST:
				if not (c["id"] in Settings.unlocked_cars):
					Settings.unlocked_cars.append(c["id"])
			for c: Dictionary in ArtCrew.CREWS:
				if not (c["id"] in Settings.unlocked_crews):
					Settings.unlocked_crews.append(c["id"])

func _register_inputs() -> void:
	var map := {
		"steer_left": [KEY_LEFT, KEY_A], "steer_right": [KEY_RIGHT, KEY_D], "accel": [KEY_UP, KEY_W, KEY_Z],
		"brake": [KEY_DOWN, KEY_S, KEY_X], "accept": [KEY_ENTER, KEY_SPACE, KEY_KP_ENTER], "back": [KEY_ESCAPE, KEY_BACKSPACE],
		"pause": [KEY_P], "radio": [KEY_M, KEY_TAB], "paint": [KEY_C],
	}
	for a in map:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		for k: int in map[a]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k as Key
			InputMap.action_add_event(a, ev)

# ------------------------------------------------------------ race lifecycle
func _make_race(sid: String, car_id: String, m: String) -> Race:
	var rm: String = "time_attack" if m == "time_attack" else "arcade"
	var dk: String = "hard" if m == "daily" else Settings.difficulty
	var m2: Dictionary = mods.duplicate()
	var cm: Dictionary = Settings.charm_mods(car_id)
	for k in cm:
		m2[k] = float(m2.get(k, 1.0)) * float(cm[k])
	var r := Race.new(Stages.get_stage(sid), Settings.upgraded_car(Cars.get_car(car_id)), dk, rm, m2)
	r.crew_id = Settings.crew_id if Settings.crew_id in Settings.unlocked_crews else "locals"
	r.paint = Meta.paint_color(Settings.paint) if Settings.paint in Settings.unlocked_paints else ""
	r.said.connect(_on_said)
	r.checkpoint.connect(func(_i: int, _b: float) -> void: Sfx.play("checkpoint"))
	r.crashed.connect(func(_d: float) -> void: Sfx.play("crash"))
	r.overtake.connect(func(_l: String) -> void: Sfx.play("overtake", 0.7))
	r.finished.connect(_on_finished)
	r.time_up.connect(_on_time_up)
	return r

func _set_race(r: Race) -> void:
	race = r
	view.set_race(r)

func _start_demo() -> void:
	var ids := ["s1", "s2b", "s3a", "s5", "s4b"]
	var sid: String = ids[randi() % ids.size()]
	var r := Race.new(Stages.get_stage(sid), Cars.get_car(Settings.car_id), "normal", "demo")
	r.crew_id = Settings.crew_id if Settings.crew_id in Settings.unlocked_crews else "locals"
	_set_race(r)

func start_arcade(fresh_journey: bool, from_stage: String = "s1") -> void:
	mode = "arcade"
	mods = {}
	if fresh_journey:
		journey = {"path": [], "score": 0, "crashes": 0, "overtakes": 0}
		stage_id = from_stage
	_begin_stage()

func today_num() -> int:
	for a in args:
		if a.begins_with("--day="):
			return int(a.substr(6))
	return int(floor(Time.get_unix_time_from_system() / 86400.0))

const DAILY_MODS := [
	{"name": "RUSH HOUR", "mods": {"traffic": 1.7}, "blurb": "Heavy traffic."},
	{"name": "SPRINT", "mods": {"time": 0.8, "bonus": 1.1}, "blurb": "Less time, a bit more bonus."},
	{"name": "BONUS FEVER", "mods": {"bonus": 1.5, "traffic": 1.2}, "blurb": "Big checkpoint bonuses."},
	{"name": "ONCOMING", "mods": {"onc": 1.8}, "blurb": "More oncoming cars."},
	{"name": "PURE SPEED", "mods": {"time": 0.9}, "blurb": "Tight clock."},
]

func start_daily() -> void:
	var day: int = today_num()
	var ids: Array = Stages.LIST.map(func(s: Dictionary) -> String: return String(s["id"]))
	var d := DAILY_MODS[day % DAILY_MODS.size()] as Dictionary
	mode = "daily"
	stage_id = String(ids[(day * 7 + 3) % ids.size()])
	mods = d["mods"]
	daily_info = {"day": day, "name": d["name"], "blurb": d["blurb"], "date": Time.get_date_string_from_unix_time(day * 86400)}
	seed(day)
	_begin_stage()

func start_endless() -> void:
	mode = "endless"
	endless = {"stages": 0, "score": 0, "carry": 0.0}
	mods = {}
	stage_id = _endless_pick("")
	_begin_stage()

func _endless_pick(prev: String) -> String:
	var ids: Array = Stages.LIST.map(func(s: Dictionary) -> String: return String(s["id"]))
	ids.erase(prev)
	return String(ids[randi() % ids.size()])

func _has_progress() -> bool:
	for sid in Settings.seen_stages:
		if sid != "s1":
			return true
	return false

func _intro_advance() -> void:
	if intro_t < 0.0:
		intro_t = 0.0
		Sfx.play("select")
		Sfx.play_station("title" if Sfx.has_track("title") else Sfx.station_id())
	else:
		_goto("title")

func _close_help() -> void:
	Sfx.play("back")
	Settings.seen_help = true
	Settings.save()
	if help_then_start:
		help_then_start = false
		start_arcade(true)
	else:
		_goto("title")

func _begin_stage(story: bool = true) -> void:
	if mode == "arcade" and not ("--bot" in args):
		Settings.last_stage = stage_id
		Settings.save()
	var cid: String = Settings.car_id
	if not (cid in Settings.unlocked_cars):
		cid = "kampung"
	var r := _make_race(stage_id, cid, mode)
	if "--bot" in args:
		r.bot = true
	had_ghost = false
	if mode == "time_attack":
		var gk := "%s|%s" % [stage_id, cid]
		if Settings.ghosts.has(gk):
			r.ghost = Settings.ghosts[gk]
			had_ghost = true
	if mode == "endless" and float(endless["carry"]) > 0.0:
		r.time = float(endless["carry"])
	if mode == "arcade" or mode == "daily":
		r.attach_rival(Story.rival_for(stage_id))
	rival_line = ""
	_set_race(r)
	if not (stage_id in Settings.seen_stages):
		Settings.seen_stages.append(stage_id)
	if ("s2a" in Settings.seen_stages and "s2b" in Settings.seen_stages) or ("s3a" in Settings.seen_stages and "s3b" in Settings.seen_stages) or ("s4a" in Settings.seen_stages and "s4b" in Settings.seen_stages):
		if Settings.award("both"):
			notices.append({"kind": "ach", "text": Meta.ach_name("both")})
	Settings.save()
	paused = false
	notices.clear()
	new_best = false
	Sfx.play_station(String(race.stage["music"]))
	Sfx.station = Sfx.STATION_IDS.find(String(race.stage["music"]))
	if story and mode == "arcade" and not ("--bot" in args):
		story_t = 0.0
		_goto("story")
	else:
		_goto("race")

func _on_said(_t: String, sub: String) -> void:
	if sub.begins_with("beep"):
		Sfx.play("go" if sub == "beep0" else "beep")
	elif sub.begins_with("tick"):
		Sfx.play("tick", 0.8)

func _on_finished() -> void:
	Sfx.play("fanfare")
	var res: Dictionary = race.result
	if mode == "endless":
		res["endless_stages"] = int(endless["stages"]) + 1
	notices = Meta.after_race(res, race.stage, race.car, mode)
	if race.rival != null:
		rival_line = Story.banter(String(race.rival.def["id"]), race.rival_beaten)
	if mode == "daily":
		_record_daily(int(res["score"]))
	elif mode == "endless":
		endless["stages"] = int(endless["stages"]) + 1
		endless["score"] = int(endless["score"]) + int(res["score"])
		endless["carry"] = race.time + 25.0
		mods = {"traffic": 1.0 + 0.12 * int(endless["stages"])}
		_record_endless()
	elif mode == "time_attack":
		var key := "%s|%s" % [race.stage["id"], race.car["id"]]
		var t: float = race.elapsed
		if not Settings.best.has(key) or t < float(Settings.best[key]):
			Settings.best[key] = t
			new_best = true
			Settings.ghosts[key] = {"p": race.rec_p.duplicate(), "x": race.rec_x.duplicate()}
			if had_ghost and Settings.award("ghost"):
				notices.append({"kind": "ach", "text": Meta.ach_name("ghost")})
			if Settings.award("ta"):
				notices.append({"kind": "ach", "text": Meta.ach_name("ta")})
			if Settings.unlock_crew("circus"):
				notices.append({"kind": "crew", "text": String(ArtCrew.get_crew("circus")["name"])})
		Settings.save()
	elif mode == "arcade":
		journey["score"] = int(journey["score"]) + int(res["score"])
		journey["crashes"] = int(journey["crashes"]) + int(res["crashes"])
		(journey["path"] as Array).append(String(race.stage["id"]))
	if not notices.is_empty():
		Sfx.play("unlock")

func _on_time_up() -> void:
	Sfx.play("gameover")
	if mode == "endless":
		race.result["endless_stages"] = int(endless["stages"])
	notices = Meta.after_race(race.result, race.stage, race.car, mode)
	if race.rival != null:
		rival_line = Story.banter(String(race.rival.def["id"]), false)
	if mode == "endless":
		endless["score"] = int(endless["score"]) + int(race.result["score"])
		_record_endless()
	elif mode == "daily":
		_record_daily(int(race.result["score"]))

func _record_daily(score: int) -> void:
	var d: String = String(daily_info["date"])
	var day: int = int(daily_info["day"])
	if not Settings.daily.has(d) or score > int(Settings.daily[d]):
		Settings.daily[d] = score
	if Settings.daily_last != str(day):
		Settings.daily_streak = (Settings.daily_streak + 1) if Settings.daily_last == str(day - 1) else 1
		Settings.daily_last = str(day)
	if race.state == "done":
		if Settings.award("daily1"):
			notices.append({"kind": "ach", "text": Meta.ach_name("daily1")})
	if Settings.daily_streak >= 7 and Settings.award("daily7"):
		notices.append({"kind": "ach", "text": Meta.ach_name("daily7")})
	Settings.save()

func _record_endless() -> void:
	var b: Dictionary = Settings.endless_best
	if int(endless["score"]) > int(b.get("score", 0)):
		b["score"] = int(endless["score"])
	if int(endless["stages"]) > int(b.get("stages", 0)):
		b["stages"] = int(endless["stages"])
	if int(endless["stages"]) >= 3 and Settings.award("endless3"):
		notices.append({"kind": "ach", "text": Meta.ach_name("endless3")})
	Settings.save()

# ------------------------------------------------------------ screens
func _goto(s: String) -> void:
	screen = s
	sel = 0
	match s:
		"title":
			_start_demo_if_needed()
			Sfx.play_station("title" if Sfx.has_track("title") else Sfx.station_id())
			menu = [
				{"id": "start", "label": "START JOURNEY"}, {"id": "continue", "label": "CONTINUE"}, {"id": "daily", "label": "DAILY CHALLENGE"}, {"id": "endless", "label": "ENDLESS RUN"}, {"id": "ta", "label": "TIME ATTACK"}, {"id": "garage", "label": "GARAGE"}, {"id": "shop", "label": "UPGRADES"},
				{"id": "map", "label": "ROUTE MAP"}, {"id": "ach", "label": "TROPHIES"}, {"id": "help", "label": "HOW TO PLAY"}, {"id": "options", "label": "OPTIONS"},
			]
		"options":
			menu = [{"id": "music", "label": "MUSIC"}, {"id": "sfx", "label": "SFX"}, {"id": "radio", "label": "RADIO"}, {"id": "diff", "label": "DIFFICULTY"}, {"id": "touch", "label": "TOUCH PAD"}, {"id": "back", "label": "BACK"}]
		"pause":
			menu = [{"id": "resume", "label": "RESUME"}, {"id": "retry", "label": "RESTART STAGE"}, {"id": "radio", "label": "RADIO"}, {"id": "options", "label": "OPTIONS"}, {"id": "quit", "label": "QUIT TO TITLE"}]
		"result":
			menu = _result_menu()
		"stagesel":
			menu = []
			var best_i: int = 0
			for st: Dictionary in Stages.LIST:
				if st["id"] in Settings.seen_stages or st["id"] == "s1":
					menu.append({"id": "go:" + String(st["id"]), "label": String(st["name"]) if st["id"] != "s1" else "FROM THE START: " + String(st["short"])})
					best_i = menu.size() - 1
			menu.append({"id": "back", "label": "BACK"})
			sel = best_i
		"tasel":
			ta_list = []
			for st: Dictionary in Stages.LIST:
				if st["id"] in Settings.seen_stages or st["id"] == "s1":
					ta_list.append(st)
			menu = []
			for st: Dictionary in ta_list:
				menu.append({"id": "ta:" + String(st["id"]), "label": String(st["name"])})
			menu.append({"id": "back", "label": "BACK"})
		"shop":
			menu = []
			for u: Dictionary in Settings.UPG:
				menu.append({"id": "up:" + String(u["id"]), "label": String(u["name"])})
			menu.append({"id": "back", "label": "BACK"})
		"story":
			menu = []
		"garage":
			garage_i = maxi(0, Cars.LIST.find(Cars.get_car(Settings.car_id)))
			crew_i = maxi(0, ArtCrew.CREWS.find(ArtCrew.get_crew(Settings.crew_id)))
			paint_i = 0
			for i in Meta.PAINTS.size():
				if Meta.PAINTS[i]["id"] == Settings.paint:
					paint_i = i
			menu = []
		"map", "ach":
			menu = []
		"ending":
			if Sfx.has_track("ending"):
				Sfx.play_station("ending")
			ending_id = Meta.ending_for(journey["path"], int(journey["crashes"]))
			if not (ending_id in Settings.endings):
				Settings.endings.append(ending_id)
				Settings.save()
			menu = []
		"credits":
			credits_t = 0.0
			menu = []
	_layout_menu()

func _start_demo_if_needed() -> void:
	if race == null or race.mode != "demo":
		_start_demo()

func _result_menu() -> Array:
	var m: Array = []
	if mode == "daily":
		m = [{"id": "retry", "label": "RETRY"}, {"id": "quit", "label": "TITLE"}]
	elif mode == "endless":
		if race.state == "done":
			m = [{"id": "next_endless", "label": "NEXT STAGE"}, {"id": "quit", "label": "BANK SCORE + TITLE"}]
		else:
			m = [{"id": "endless", "label": "NEW RUN"}, {"id": "quit", "label": "TITLE"}]
	elif race.state == "done":
		if mode == "time_attack":
			m = [{"id": "retry", "label": "RETRY"}, {"id": "ta_back", "label": "STAGE SELECT"}, {"id": "quit", "label": "TITLE"}]
		else:
			var nx: Array = race.stage["next"]
			if nx.is_empty():
				m = [{"id": "ending", "label": "CONTINUE"}]
			else:
				m = [{"id": "next", "label": "CONTINUE"}, {"id": "quit", "label": "TITLE"}]
	else:
		m = [{"id": "retry", "label": "RETRY STAGE"}, {"id": "quit", "label": "TITLE"}]
	return m

func _layout_menu() -> void:
	menu_rects.clear()
	var n: int = menu.size()
	var y0: float = 0.0
	var x0: float = 0.0
	var wd: float = 150.0
	var step: float = 17.0
	match screen:
		"title":
			menu_rects.append(Rect2(294, 99, 170, 22))
			menu_rects.append(Rect2(294, 123, 170, 13))
			for i in 3:
				menu_rects.append(Rect2(294, 152 + i * 15, 170, 13))
			for i in 6:
				menu_rects.append(Rect2(8 + i * 78.0, 238, 74, 18))
			return
		"tasel", "stagesel":
			x0 = 100.0
			y0 = 52.0
			wd = 280.0
			step = 17.0
		"result":
			x0 = 165.0
			y0 = 204.0
			step = 17.0
		"shop":
			x0 = 16.0
			y0 = 64.0
			wd = 276.0
			step = 24.0
		_:
			x0 = W / 2.0 - wd / 2.0
			y0 = 100.0
	for i in n:
		menu_rects.append(Rect2(x0, y0 + i * step, wd, step - 2.0))

func activate(id: String) -> void:
	Sfx.play("select")
	if id.begins_with("go:"):
		start_arcade(true, id.substr(3))
		return
	if id.begins_with("ta:"):
		mode = "time_attack"
		stage_id = id.substr(3)
		_begin_stage()
		return
	match id:
		"continue":
			if _has_progress() or Settings.last_stage != "s1":
				start_arcade(true, Settings.last_stage)
			else:
				Sfx.play("back")
		"help":
			help_then_start = false
			_goto("help")
		"start":
			if not Settings.seen_help:
				help_then_start = true
				_goto("help")
			elif _has_progress():
				_goto("stagesel")
			else:
				start_arcade(true)
		"ta":
			_goto("tasel")
		"shop":
			_goto("shop")
		"daily":
			start_daily()
		"endless":
			start_endless()
		"next_endless":
			stage_id = _endless_pick(String(race.stage["id"]))
			_begin_stage()
		"garage":
			_goto("garage")
		"map":
			_goto("map")
		"ach":
			_goto("ach")
		"options":
			if screen == "pause":
				_prev_screen = "pause"
			else:
				_prev_screen = "title"
			_goto("options")
		"radio":
			Sfx.next_station()
			station_t = 3.0
		"back":
			if screen == "options":
				_goto(_prev_screen)
				if _prev_screen == "pause":
					sel = 3
			else:
				_goto("title")
		"resume":
			paused = false
			_goto("race")
		"retry":
			paused = false
			if mode == "endless":
				start_endless()
			elif mode == "daily":
				seed(int(daily_info["day"]))
				_begin_stage(false)
			else:
				_begin_stage(false)
		"quit":
			paused = false
			mods = {}
			Sfx.engine(0.2, false, 0.0)
			mode = "arcade"
			_start_demo()
			_goto("title")
		"ta_back":
			_goto("tasel")
		"next":
			var nx: Array = race.stage["next"]
			stage_id = String(nx[race.choice if race.choice >= 0 and nx.size() > 1 else 0])
			_begin_stage()
		"ending":
			notices = Meta.journey_done()
			_goto("ending")
		"music", "sfx", "diff", "touch":
			adjust(id, 1)
		_:
			if id.begins_with("up:"):
				_buy(id.substr(3))

var _prev_screen: String = "title"

func _buy(uid: String) -> void:
	var cid: String = Settings.car_id
	if Settings.buy_upgrade(cid, uid):
		shop_msg = "UPGRADED!"
		Sfx.play("unlock")
		Settings.award("upg1")
		if Settings.upg_level(cid, uid) >= Settings.UPG_MAX:
			Settings.award("upgmax")
		Settings.save()
	elif Settings.upg_level(cid, uid) >= Settings.UPG_MAX:
		shop_msg = "ALREADY MAXED"
		Sfx.play("back")
	else:
		shop_msg = "NOT ENOUGH RM"
		Sfx.play("back")

func adjust(id: String, dir: int) -> void:
	if id.begins_with("up:") or (screen == "shop" and id == "back"):
		var ul: Array = Settings.unlocked_cars
		var i: int = ul.find(Settings.car_id)
		Settings.car_id = String(ul[posmod(i + dir, ul.size())])
		Settings.save()
		Sfx.play("move")
		return
	match id:
		"music":
			Settings.music_vol = clampf(snappedf(Settings.music_vol + dir * 0.1, 0.1), 0.0, 1.0)
		"sfx":
			Settings.sfx_vol = clampf(snappedf(Settings.sfx_vol + dir * 0.1, 0.1), 0.0, 1.0)
			Sfx.play("select")
		"diff":
			var ids := ["easy", "normal", "hard"]
			Settings.difficulty = ids[posmod(ids.find(Settings.difficulty) + dir, 3)]
		"touch":
			Settings.touch_ui = not Settings.touch_ui
		"radio":
			Sfx.set_station(Sfx.station + dir)
			station_t = 3.0
	Sfx.apply_volumes()
	Settings.save()

# ------------------------------------------------------------ input
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and screen == "intro":
			_intro_advance()
			return
		if t.pressed:
			touches[t.index] = t.position
			if screen == "race" and not paused:
				_touch_buttons(t.position)
		else:
			touches.erase(t.index)
		return
	if event is InputEventScreenDrag:
		touches[(event as InputEventScreenDrag).index] = (event as InputEventScreenDrag).position
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_click((event as InputEventMouseButton).position)
		return
	if event is InputEventMouseMotion and not menu_rects.is_empty():
		var p: Vector2 = (event as InputEventMouseMotion).position
		for i in menu_rects.size():
			if (menu_rects[i] as Rect2).has_point(p) and sel != i:
				sel = i
	if not event.is_pressed() or event.is_echo():
		return
	if screen == "intro":
		if event is InputEventKey or event is InputEventJoypadButton:
			_intro_advance()
		return
	if screen == "help":
		if event.is_action_pressed("accept") or event.is_action_pressed("back"):
			_close_help()
		return
	if event.is_action_pressed("radio") and screen in ["race", "title", "pause"]:
		Sfx.next_station()
		station_t = 3.0
		Sfx.play("move", 0.5)
		return
	match screen:
		"race":
			if event.is_action_pressed("back") or event.is_action_pressed("pause"):
				if race.state in ["playing", "ready"]:
					paused = true
					_goto("pause")
		"pause":
			if event.is_action_pressed("back") or event.is_action_pressed("pause"):
				activate("resume")
			else:
				_menu_keys(event)
		"garage":
			if event.is_action_pressed("steer_left"):
				garage_i = posmod(garage_i - 1, Cars.LIST.size())
				Sfx.play("move")
			elif event.is_action_pressed("steer_right"):
				garage_i = posmod(garage_i + 1, Cars.LIST.size())
				Sfx.play("move")
			elif event.is_action_pressed("accel"):
				crew_i = posmod(crew_i - 1, ArtCrew.CREWS.size())
				Sfx.play("move")
			elif event.is_action_pressed("brake"):
				crew_i = posmod(crew_i + 1, ArtCrew.CREWS.size())
				Sfx.play("move")
			elif event.is_action_pressed("paint"):
				paint_i = posmod(paint_i + 1, Meta.PAINTS.size())
				Sfx.play("move")
			elif event.is_action_pressed("accept"):
				_garage_pick()
			elif event.is_action_pressed("back"):
				Sfx.play("back")
				_goto("title")
		"story":
			if event.is_action_pressed("accept") or event.is_action_pressed("back"):
				_story_advance()
		"map", "ach":
			if screen == "ach" and event.is_action_pressed("steer_left"):
				ach_page -= 1
			elif screen == "ach" and (event.is_action_pressed("steer_right") or event.is_action_pressed("accept")):
				ach_page += 1
			elif event.is_action_pressed("back") or (screen == "map" and event.is_action_pressed("accept")):
				Sfx.play("back")
				_goto("title")
		"ending":
			if event.is_action_pressed("accept") or event.is_action_pressed("back"):
				Sfx.play("select")
				_goto("credits")
		"credits":
			if event.is_action_pressed("accept") or event.is_action_pressed("back"):
				mode = "arcade"
				_start_demo()
				_goto("title")
		_:
			_menu_keys(event)

func _menu_keys(event: InputEvent) -> void:
	if menu.is_empty():
		return
	if event.is_action_pressed("accel") or event.is_action_pressed("steer_left") and false:
		sel = posmod(sel - 1, menu.size())
		Sfx.play("move", 0.6)
	elif event.is_action_pressed("brake"):
		sel = posmod(sel + 1, menu.size())
		Sfx.play("move", 0.6)
	elif screen == "title" and (event.is_action_pressed("steer_left") or event.is_action_pressed("steer_right")):
		if sel >= 5:
			sel = 5 + posmod(sel - 5 + (-1 if event.is_action_pressed("steer_left") else 1), 6)
			Sfx.play("move", 0.6)
	elif event.is_action_pressed("steer_left"):
		adjust(String(menu[sel]["id"]), -1)
	elif event.is_action_pressed("steer_right"):
		adjust(String(menu[sel]["id"]), 1)
	elif event.is_action_pressed("accept"):
		activate(String(menu[sel]["id"]))
	elif event.is_action_pressed("back"):
		if screen == "options":
			activate("back")
		elif screen in ["tasel", "stagesel"]:
			_goto("title")
		elif screen == "result":
			pass
		elif screen != "title":
			_goto("title")

func _click(p: Vector2) -> void:
	if screen == "intro":
		_intro_advance()
		return
	if screen == "help":
		_close_help()
		return
	if screen == "race":
		_touch_buttons(p)
		return
	if screen == "garage":
		if Rect2(344, 20, 40, 20).has_point(p):
			crew_i = posmod(crew_i - 1, ArtCrew.CREWS.size())
		elif Rect2(432, 20, 40, 20).has_point(p):
			crew_i = posmod(crew_i + 1, ArtCrew.CREWS.size())
		elif Rect2(160, 154, 160, 14).has_point(p):
			paint_i = clampi(int((p.x - 164.0) / 19.0), 0, Meta.PAINTS.size() - 1)
			Sfx.play("move")
		elif Rect2(80, 80, 50, 70).has_point(p):
			garage_i = posmod(garage_i - 1, Cars.LIST.size())
		elif Rect2(330, 80, 40, 70).has_point(p):
			garage_i = posmod(garage_i + 1, Cars.LIST.size())
		elif Rect2(W / 2.0 - 70, 220, 140, 20).has_point(p):
			_garage_pick()
		elif Rect2(W / 2.0 - 40, 246, 80, 18).has_point(p):
			_goto("title")
		return
	if screen == "story":
		_story_advance()
		return
	if screen == "ach":
		if p.y > H - 40:
			_goto("title")
		else:
			ach_page += 1 if p.x > W / 2.0 else -1
		return
	if screen == "map":
		_goto("title")
		return
	if screen == "ending":
		_goto("credits")
		return
	if screen == "credits":
		mode = "arcade"
		_start_demo()
		_goto("title")
		return
	for i in menu_rects.size():
		if (menu_rects[i] as Rect2).has_point(p):
			sel = i
			var id: String = String(menu[i]["id"])
			if id in ["music", "sfx", "diff"]:
				adjust(id, 1 if p.x > (menu_rects[i] as Rect2).get_center().x else -1)
			else:
				activate(id)
			return

func _story_lines() -> Array:
	return Story.beat(String(race.stage["id"]))["lines"]

func _story_total_chars() -> int:
	var n: int = 0
	for ln: Array in _story_lines():
		n += String(ln[1]).length()
	return n

func _story_advance() -> void:
	if story_t * 32.0 < _story_total_chars():
		story_t = 999.0
		Sfx.play("move", 0.5)
	else:
		Sfx.play("select")
		_goto("race")

func _garage_pick() -> void:
	var c: Dictionary = Cars.LIST[garage_i]
	var cr: Dictionary = ArtCrew.CREWS[crew_i]
	var ok: bool = false
	if c["id"] in Settings.unlocked_cars:
		Settings.car_id = String(c["id"])
		ok = true
	if cr["id"] in Settings.unlocked_crews:
		Settings.crew_id = String(cr["id"])
		ok = true
	var pt: Dictionary = Meta.PAINTS[paint_i]
	if pt["id"] in Settings.unlocked_paints:
		Settings.paint = String(pt["id"])
		ok = true
	Settings.save()
	Sfx.play("select" if ok else "back")

func _touch_buttons(p: Vector2) -> void:
	if Rect2(W - 24, 28, 22, 16).has_point(p) and race.state in ["playing", "ready"]:
		paused = true
		_goto("pause")
	elif Rect2(W - 24, 48, 22, 16).has_point(p):
		Sfx.next_station()
		station_t = 3.0

func _pad_rects() -> Dictionary:
	return {"l": Rect2(6, 200, 54, 62), "r": Rect2(64, 200, 54, 62), "b": Rect2(W - 112, 200, 52, 62), "a": Rect2(W - 56, 200, 50, 62)}

func _read_input() -> Dictionary:
	var inp := {
		"l": Input.is_action_pressed("steer_left"), "r": Input.is_action_pressed("steer_right"),
		"a": Input.is_action_pressed("accel"), "b": Input.is_action_pressed("brake"),
	}
	if Settings.touch_ui or not touches.is_empty():
		var pr: Dictionary = _pad_rects()
		for idx in touches:
			var p: Vector2 = touches[idx]
			for k: String in pr:
				if (pr[k] as Rect2).has_point(p):
					inp[k] = true
	# desktop convenience: hold-to-accelerate is not automatic; touch pad A button drives gas.
	return inp

# ------------------------------------------------------------ frame loop
func _physics_process(dt: float) -> void:
	if station_t > 0.0:
		station_t -= dt
	title_t += dt
	if screen == "intro" and intro_t >= 0.0:
		intro_t += dt
		if intro_t > 7.0:
			_goto("title")
	match screen:
		"race":
			if not paused:
				race.update(dt, _read_input())
				Sfx.engine(race.rpm, true, race.skid if race.state != "ready" else 0.0)
				if race.lightning > 0.0 and prev_lightning <= 0.0:
					Sfx.play("thunder", 0.6)
				prev_lightning = race.lightning
				if (race.state == "done" or race.state == "over") and race.end_t > (2.2 if race.state == "done" else 2.0):
					Sfx.engine(0.2, false, 0.0)
					_goto("result")
			else:
				Sfx.engine(0.2, false, 0.0)
		"pause":
			Sfx.engine(0.2, false, 0.0)
		"story":
			story_t += dt
			Sfx.engine(0.2, false, 0.0)
		"credits":
			credits_t += dt
			race.update(dt, {})
			if credits_t > 28.0:
				mode = "arcade"
				_start_demo()
				_goto("title")
		_:
			if race != null:
				race.update(dt, {})
			Sfx.engine(0.2, false, 0.0)
	if "--bot" in args and screen == "result":
		if race.state == "done" and not menu.is_empty():
			activate(String(menu[0]["id"]))
		elif race.state == "over":
			activate("quit")

# ------------------------------------------------------------ drawing
func _draw_ui(ci: CanvasItem) -> void:
	match screen:
		"title":
			_draw_title(ci)
		"race":
			Hud.draw(ci, race, Sfx.station_name(), station_t, _mode_tag())
			_draw_touch(ci)
			if race.state == "over":
				Gx.text(ci, "TIME UP", W / 2.0, 100, 16, Gx.C_RED, 1)
		"pause":
			ci.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.55))
			Gx.text(ci, "PAUSED", W / 2.0, 62, 16, Gx.C_GOLD, 1)
			_draw_menu(ci)
			Gx.text(ci, "RADIO: " + Sfx.station_name(), W / 2.0, 236, 8, Gx.C_CYAN, 1)
		"options":
			ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.92))
			Gx.text(ci, "OPTIONS", W / 2.0, 40, 16, Gx.C_GOLD, 1)
			_draw_options(ci)
		"stagesel":
			ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.92))
			Gx.header(ci, "START JOURNEY")
			Gx.text(ci, "PICK WHERE TO START. THE JOURNEY CONTINUES.", W / 2.0, 34, 8, Gx.C_DIM, 1)
			_draw_menu(ci)
		"tasel":
			ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.92))
			Gx.text(ci, "TIME ATTACK", W / 2.0, 22, 16, Gx.C_GOLD, 1)
			Gx.text(ci, "NO TIMER. NO TRAFFIC MERCY. BEAT YOUR BEST.", W / 2.0, 40, 8, Gx.C_DIM, 1)
			_draw_menu(ci, true)
		"result":
			_draw_result(ci)
		"garage":
			_draw_garage(ci)
		"shop":
			_draw_shop(ci)
		"story":
			_draw_story(ci)
		"map":
			_draw_map(ci)
		"ach":
			_draw_ach(ci)
		"ending":
			_draw_ending(ci)
		"credits":
			_draw_credits(ci)
		"intro":
			_draw_intro(ci)
		"help":
			_draw_help(ci)
	if transition > 0.0:
		ci.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, transition))

func _mode_tag() -> String:
	match mode:
		"daily":
			return "DAILY: " + String(daily_info["name"])
		"endless":
			return "ENDLESS #%d" % (int(endless["stages"]) + 1)
		"time_attack":
			return "GHOST ON" if had_ghost else "NO GHOST YET"
	return ""

func _draw_menu(ci: CanvasItem, with_best: bool = false) -> void:
	for i in menu.size():
		var r: Rect2 = menu_rects[i]
		var label: String = String(menu[i]["label"])
		if menu[i]["id"] == "radio":
			label = "RADIO: " + Sfx.station_name()
		var right: String = ""
		if with_best and String(menu[i]["id"]).begins_with("ta:"):
			var key := "%s|%s" % [String(menu[i]["id"]).substr(3), Settings.car_id]
			if Settings.best.has(key):
				right = U.fmt_time(float(Settings.best[key]))
		Gx.button(ci, r, label, i == sel, 8, right)

var _art_cache: Dictionary = {}

func _art(name: String) -> Texture2D:
	if not _art_cache.has(name):
		var path: String = "res://assets/art/%s.png" % name
		_art_cache[name] = load(path) if ResourceLoader.exists(path) else null
	return _art_cache[name]

func _draw_intro(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color.BLACK)
	var key: Texture2D = _art("title")
	if intro_t < 0.0:
		if key != null:
			ci.draw_texture_rect(key, Rect2(0, 0, W, H), false, Color(0.4, 0.4, 0.5))
		Gx.text(ci, "HIGHWAY", W / 2.0, 70, 24, Gx.C_GOLD, 1)
		Gx.text(ci, "LEGENDS '88", W / 2.0, 100, 24, Gx.C_RED, 1)
		if int(Time.get_ticks_msec() / 500) % 2 == 0:
			Gx.text(ci, "TAP OR PRESS ANY KEY", W / 2.0, 190, 8, Gx.C_WHITE, 1)
		Gx.text(ci, "SOUND ON", W / 2.0, 206, 8, Gx.C_DIM, 1)
		return
	var z: float = 1.0 + intro_t * 0.018
	var fade: float = clampf(intro_t / 0.8, 0.0, 1.0) * clampf((7.0 - intro_t) / 0.8, 0.0, 1.0)
	if key != null:
		var rw: float = W * z
		var rh: float = H * z
		ci.draw_texture_rect(key, Rect2((W - rw) / 2.0, (H - rh) / 2.0 - intro_t * 1.5, rw, rh), false, Color(fade, fade, fade))
	ci.draw_rect(Rect2(0, 0, W, 34), Color.BLACK)
	ci.draw_rect(Rect2(0, H - 34, W, 34), Color.BLACK)
	var lines := [[0.6, "1988."], [1.9, "KUALA LUMPUR TO SABAH."], [3.4, "ONE ROAD. FIVE STAGES."], [5.0, "HIGHWAY LEGENDS '88"]]
	var cur: String = ""
	var cur_t: float = 0.0
	for ln: Array in lines:
		if intro_t >= float(ln[0]):
			cur = String(ln[1])
			cur_t = intro_t - float(ln[0])
	if cur != "":
		var a: float = clampf(cur_t / 0.4, 0.0, 1.0) * clampf((1.4 - cur_t) / 0.4 + (1.0 if cur == "HIGHWAY LEGENDS '88" else 0.0), 0.0, 1.0)
		Gx.text(ci, cur, W / 2.0 + 1, H - 27, 16 if cur.length() < 16 else 8, Color(0, 0, 0, a), 1)
		Gx.text(ci, cur, W / 2.0, H - 28, 16 if cur.length() < 16 else 8, Color(1.0, 0.82, 0.23, a), 1)
	Gx.text(ci, "ANY KEY TO SKIP", W - 6, 6, 8, Color(1, 1, 1, 0.35), 2)

func _draw_help(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.95))
	Gx.header(ci, "HOW TO PLAY")
	Gx.panel(ci, Rect2(8, 34, 226, 196), Color(0.05, 0.06, 0.16, 0.9))
	Gx.text(ci, "CONTROLS", 16, 40, 8, Gx.C_CYAN)
	var ctl := [["UP / W / Z", "ACCELERATE"], ["DOWN / S / X", "BRAKE"], ["LEFT / RIGHT", "STEER"], ["P / ESC", "PAUSE"], ["M / TAB", "SWITCH RADIO"], ["C (GARAGE)", "PAINT"]]
	for i in ctl.size():
		Gx.text(ci, String(ctl[i][0]), 16, 56 + i * 14, 8, Gx.C_GOLD)
		Gx.text(ci, String(ctl[i][1]), 226, 56 + i * 14, 8, Gx.C_WHITE, 2)
	Gx.text(ci, "TOUCH", 16, 148, 8, Gx.C_CYAN)
	Gx.text(ci, "< > ON THE LEFT STEERS.", 16, 162, 8, Gx.C_WHITE)
	Gx.text(ci, "BRK / GAS ON THE RIGHT.", 16, 174, 8, Gx.C_WHITE)
	Gx.text(ci, "OPTIONS: TOUCH PAD.", 16, 190, 8, Gx.C_DIM)
	Gx.panel(ci, Rect2(240, 34, 232, 196), Color(0.05, 0.06, 0.16, 0.9))
	Gx.text(ci, "TIPS", 248, 40, 8, Gx.C_CYAN)
	var tips := ["BEAT THE CLOCK. EACH", "CHECKPOINT ADDS TIME.", "", "PASS TRAFFIC FOR POINTS.", "CRASHES COST SPEED.", "", "AT A FORK, STEER TO A", "SIDE AT THE GATE TO", "PICK YOUR ROUTE.", "", "BEAT RIVALS FOR BONUS.", "EARN RM, BUY UPGRADES,", "UNLOCK CARS AND CREWS."]
	for i in tips.size():
		Gx.text(ci, String(tips[i]), 248, 56 + i * 12, 8, Gx.C_WHITE)
	if int(Time.get_ticks_msec() / 500) % 2 == 0:
		Gx.text(ci, "PRESS ENTER OR TAP" if not help_then_start else "TAP TO START RACING", W / 2.0, 244, 8, Gx.C_GOLD, 1)

func _draw_title(ci: CanvasItem) -> void:
	var key: Texture2D = _art("title")
	if key != null:
		ci.draw_texture_rect(key, Rect2(0, 0, W, H), false, Color.WHITE)
	# logo
	ci.draw_rect(Rect2(0, 0, W, 92), Color(0, 0, 0, 0.38))
	ci.draw_rect(Rect2(0, 92, W, 1), Color(1, 0.82, 0.23, 0.6))
	var bob: float = sin(title_t * 2.0) * 1.5
	Gx.text(ci, "HIGHWAY", 22, 12 + bob, 24, Gx.C_GOLD)
	Gx.text(ci, "LEGENDS '88", 22, 40 + bob, 24, Gx.C_RED)
	Gx.text(ci, "A MALAYSIAN ROAD TRIP", 24, 74, 8, Gx.C_WHITE)
	# main menu panel
	Gx.panel(ci, Rect2(286, 94, 186, 136), Color(0.03, 0.04, 0.12, 0.78))
	Gx.text(ci, "RM %d" % Settings.money, 472, 80, 8, Gx.C_GOLD, 2)
	Gx.text(ci, "MODES", 296, 140, 8, Gx.C_CYAN)
	ci.draw_rect(Rect2(336, 144, 136, 1), Color(1, 1, 1, 0.2))
	var labels := ["START JOURNEY", "CONTINUE", "DAILY CHALLENGE", "ENDLESS RUN", "TIME ATTACK", "GARAGE", "UPGRADES", "MAP", "TROPHIES", "HOW TO", "OPTIONS"]
	for i in menu_rects.size():
		var big: bool = i == 0
		var r: Rect2 = menu_rects[i]
		if i == 1:
			var can: bool = _has_progress() or Settings.last_stage != "s1"
			var nm: String = String(Stages.get_stage(Settings.last_stage)["short"])
			Gx.button(ci, r, ("CONTINUE: " + nm) if can else "CONTINUE", i == sel and can, 8)
			if not can:
				ci.draw_rect(r, Color(0, 0, 0, 0.5))
			continue
		if i >= 5:
			var on: bool = i == sel
			Gx.button(ci, r, "", on)
			Gx.text(ci, String(labels[i]), r.get_center().x, r.position.y + 5, 8, Gx.C_GOLD if on else Gx.C_WHITE, 1)
		else:
			Gx.button(ci, r, String(labels[i]), i == sel, 12 if big else 8)
	# crew card
	var crew_id: String = Settings.crew_id
	var cdef: Dictionary = ArtCrew.get_crew(crew_id)
	Gx.panel(ci, Rect2(8, 188, 150, 44), Color(0.03, 0.04, 0.12, 0.78))
	Gx.framed(ci, _art("crew_" + crew_id), Rect2(14, 194, 64, 36))
	Gx.text(ci, "YOUR CREW", 84, 194, 8, Gx.C_CYAN)
	Gx.text(ci, String(cdef["name"]).substr(0, 11), 84, 206, 8, Gx.C_WHITE)
	Gx.text(ci, String(Cars.get_car(Settings.car_id)["name"]).substr(0, 11), 84, 218, 8, Gx.C_DIM)
	var best_total: int = 0
	for k in Settings.high_scores:
		best_total += int(Settings.high_scores[k])
	if best_total > 0:
		Gx.text(ci, "BEST %d" % best_total, 8, 176, 8, Gx.C_GOLD)
	Gx.text(ci, "ARROWS + ENTER   M: RADIO", W / 2.0, H - 12, 8, Gx.C_DIM, 1)

func _draw_options(ci: CanvasItem) -> void:
	for i in menu.size():
		var r: Rect2 = menu_rects[i]
		var on: bool = i == sel
		var id: String = String(menu[i]["id"])
		if on:
			ci.draw_rect(r, Color(0.9, 0.2, 0.2, 0.35))
		Gx.text(ci, String(menu[i]["label"]), r.position.x + 6, r.position.y + 4, 8, Gx.C_GOLD if on else Gx.C_WHITE)
		match id:
			"music":
				Gx.bar(ci, Rect2(r.end.x - 76, r.position.y + 3, 70, 8), Settings.music_vol, Gx.C_CYAN)
			"sfx":
				Gx.bar(ci, Rect2(r.end.x - 76, r.position.y + 3, 70, 8), Settings.sfx_vol, Gx.C_GOLD)
			"diff":
				Gx.text(ci, Settings.difficulty.to_upper(), r.end.x - 6, r.position.y + 4, 8, Gx.C_CYAN, 2)
			"touch":
				Gx.text(ci, "ON" if Settings.touch_ui else "OFF", r.end.x - 6, r.position.y + 4, 8, Gx.C_CYAN, 2)
			"radio":
				Gx.text(ci, Sfx.station_name(), r.end.x - 6, r.position.y + 4, 8, Gx.C_CYAN, 2)
	Gx.text(ci, "LEFT/RIGHT TO CHANGE", W / 2.0, H - 24, 8, Gx.C_DIM, 1)

func _draw_touch(ci: CanvasItem) -> void:
	if not Settings.touch_ui:
		return
	var pr: Dictionary = _pad_rects()
	var labels := {"l": "<", "r": ">", "b": "BRK", "a": "GAS"}
	for k: String in pr:
		var r: Rect2 = pr[k]
		var down: bool = false
		for idx in touches:
			if r.has_point(touches[idx]):
				down = true
		ci.draw_rect(r, Color(1, 1, 1, 0.28 if down else 0.12))
		ci.draw_rect(r, Color(1, 1, 1, 0.5), false, 1.0)
		Gx.text(ci, labels[k], r.get_center().x, r.get_center().y - 4, 8, Gx.C_WHITE, 1)
	Gx.panel(ci, Rect2(W - 24, 28, 22, 16), Color(0, 0, 0, 0.4))
	Gx.text(ci, "II", W - 13, 32, 8, Gx.C_WHITE, 1)
	Gx.panel(ci, Rect2(W - 24, 48, 22, 16), Color(0, 0, 0, 0.4))
	Gx.text(ci, "FM", W - 13, 52, 8, Gx.C_CYAN, 1)

func _draw_result(ci: CanvasItem) -> void:
	var res: Dictionary = race.result
	var done: bool = race.state == "done"
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.78))
	Gx.text(ci, "STAGE COMPLETE" if done else ("RUN OVER" if mode == "endless" else "GAME OVER"), W / 2.0, 14, 16, Gx.C_GOLD if done else Gx.C_RED, 1)
	Gx.text(ci, String(race.stage["name"]), W / 2.0, 36, 8, Gx.C_WHITE, 1)
	var y: float = 50.0
	var rows: Array = []
	Gx.text(ci, "+RM %d" % int(res.get("money", 0)), W - 10, 14, 8, Gx.C_GOLD, 2)
	if mode == "daily":
		var dbest: int = int(Settings.daily.get(String(daily_info["date"]), 0))
		rows = [["DAILY", String(daily_info["name"])], ["DISTANCE", "%.1f / %.1f KM" % [float(res["km"]), float(res["total"])]], ["OVERTAKES", str(int(res["overtakes"]))],
			["CRASHES", str(int(res["crashes"]))], ["SCORE", str(int(res["score"]))], ["TODAY BEST", str(dbest)], ["STREAK", "%d DAYS" % Settings.daily_streak]]
	elif mode == "endless":
		rows = [["STAGES CLEARED", str(int(endless["stages"]))], ["OVERTAKES", str(int(res["overtakes"]))], ["CRASHES", str(int(res["crashes"]))],
			["RUN SCORE", str(int(endless["score"]) + (0 if not done else 0))], ["BEST RUN", "%d / %d STG" % [int(Settings.endless_best["score"]), int(Settings.endless_best["stages"])]]]
		if done:
			rows.append(["NEXT", "+25 SEC, MORE TRAFFIC"])
	elif mode == "time_attack":
		rows = [["TIME", U.fmt_time(race.elapsed)], ["BEST", U.fmt_time(float(Settings.best.get("%s|%s" % [race.stage["id"], race.car["id"]], race.elapsed)))],
			["OVERTAKES", str(int(res["overtakes"]))], ["CRASHES", str(int(res["crashes"]))], ["TOP SPEED", "%d KM/H" % int(res["top"])]]
		if new_best:
			rows.append(["", "NEW RECORD!"])
	else:
		rows = [["DISTANCE", "%.1f / %.1f KM" % [float(res["km"]), float(res["total"])]], ["OVERTAKES", str(int(res["overtakes"]))],
			["CRASHES", str(int(res["crashes"]))], ["TOP SPEED", "%d KM/H" % int(res["top"])]]
		if done:
			rows.append(["TIME BONUS", "%d x100 = %d" % [int(res["left"]), int(res["bonus"])]])
		rows.append(["STAGE SCORE", str(int(res["score"]))])
		rows.append(["JOURNEY TOTAL", str(int(journey["score"]) + (0 if done else int(res["score"])))])
	for r in rows:
		Gx.text(ci, String(r[0]), 110, y, 8, Gx.C_CYAN)
		Gx.text(ci, String(r[1]), 370, y, 8, Gx.C_WHITE if r[1] != "NEW RECORD!" else Gx.C_GOLD, 2)
		y += 12.0
	if done and mode == "arcade" and Stages.has_fork(race.stage):
		var nx: Array = race.stage["next"]
		var pick: String = String(nx[clampi(race.choice, 0, 1)])
		Gx.text(ci, "JUNCTION: %s" % ("LEFT" if race.choice == 0 else "RIGHT"), W / 2.0, y + 2, 8, Gx.C_GOLD, 1)
		Gx.text(ci, "NEXT: " + String(Stages.get_stage(pick)["name"]), W / 2.0, y + 12, 8, Gx.C_WHITE, 1)
	if race.rival != null:
		var beaten: bool = race.rival_beaten
		Gx.text(ci, "%s: \"%s\"" % [String(race.rival.def["short"]), rival_line], W / 2.0, 168, 8, Gx.C_CYAN if beaten else Gx.C_RED, 1)
		if beaten:
			Gx.text(ci, "RIVAL BEATEN!", W / 2.0, 156, 8, Gx.C_GOLD, 1)
	var ny: float = 182.0
	for n: Dictionary in notices:
		Gx.text(ci, _notice_tag(n) + String(n["text"]), W / 2.0, ny, 8, Gx.C_GOLD, 1)
		ny += 10.0
		if ny > 200.0:
			break
	_draw_menu(ci)

func _notice_tag(n: Dictionary) -> String:
	match String(n["kind"]):
		"car":
			return "NEW CAR: "
		"crew":
			return "NEW CREW: "
		"paint":
			return "NEW PAINT: "
	return "ACHIEVEMENT: "

func _draw_story(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.88))
	var beat: Dictionary = Story.beat(String(race.stage["id"]))
	var crew: String = race.crew_id
	var ctex: Texture2D = _art("crew_" + crew)
	if ctex != null:
		Gx.framed(ci, ctex, Rect2(20, 10, 112, 63))
	else:
		ci.draw_texture_rect(ArtCrew.portrait(crew, int(title_t * 3.0) & 1), Rect2(20, 14, 96, 60), false, Color.WHITE)
	var rv: Dictionary = race.rival.def if race.rival != null else Story.rival_for(String(race.stage["id"]))
	var rtex: Texture2D = _art("rival_" + String(rv["id"]))
	if rtex != null:
		Gx.framed(ci, rtex, Rect2(392, 9, 64, 64))
	else:
		ci.draw_texture_rect(ArtCrew.portrait(String(rv["crew"]), int(title_t * 3.0) & 1), Rect2(364, 14, 96, 60), false, Color.WHITE)
	Gx.text(ci, "VS", W / 2.0, 34, 16, Gx.C_RED, 1)
	Gx.text(ci, "YOU", 76, 80, 8, Gx.C_CYAN, 1)
	Gx.text(ci, String(rv["name"]), 424, 80, 8, Gx.C_GOLD, 1)
	Gx.text(ci, String(beat["title"]), W / 2.0, 92, 16, Gx.C_GOLD, 1)
	var budget: int = int(story_t * 32.0)
	var y: float = 118.0
	for ln: Array in beat["lines"]:
		var txt: String = Story.fill(String(ln[1]), crew)
		var who: String = Story.fill(String(ln[0]), crew)
		var shown: int = clampi(budget, 0, txt.length())
		budget -= txt.length()
		if shown <= 0 and budget < 0:
			break
		if who != "":
			Gx.text(ci, who, 28, y, 8, Gx.C_CYAN)
		Gx.text(ci, txt.substr(0, shown), 28, y + 10, 8, Gx.C_WHITE)
		y += 26.0
	if story_t * 32.0 >= _story_total_chars() and int(title_t * 2.0) % 2 == 0:
		Gx.text(ci, "PRESS ENTER", W / 2.0, H - 14, 8, Gx.C_WHITE, 1)

func _draw_shop(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.04, 0.12))
	Gx.header(ci, "UPGRADES")
	var cid: String = Settings.car_id
	var cdef: Dictionary = Cars.get_car(cid)
	Gx.text(ci, "RM %d" % Settings.money, W - 10, 12, 8, Gx.C_GOLD, 2)
	Gx.text(ci, "< %s >" % String(cdef["name"]), 150, 34, 8, Gx.C_WHITE, 1)
	for i in menu.size():
		var r: Rect2 = menu_rects[i]
		var on: bool = i == sel
		if on:
			ci.draw_rect(r, Color(0.9, 0.2, 0.2, 0.35))
		var id: String = String(menu[i]["id"])
		if id == "back":
			Gx.text(ci, "BACK", r.position.x + 6, r.position.y + 8, 8, Gx.C_GOLD if on else Gx.C_WHITE)
			continue
		var uid: String = id.substr(3)
		var lv: int = Settings.upg_level(cid, uid)
		Gx.text(ci, String(menu[i]["label"]), r.position.x + 6, r.position.y + 2, 8, Gx.C_GOLD if on else Gx.C_WHITE)
		Gx.text(ci, String(Settings.UPG[i]["desc"]), r.position.x + 6, r.position.y + 12, 8, Gx.C_DIM)
		for k in Settings.UPG_MAX:
			ci.draw_rect(Rect2(r.end.x - 84 + k * 14, r.position.y + 4, 11, 8), Gx.C_GOLD if k < lv else Color(0.2, 0.22, 0.32))
		Gx.text(ci, "MAX" if lv >= Settings.UPG_MAX else "RM %d" % Settings.upg_cost(cid, uid), r.end.x - 6, r.position.y + 14, 8, Gx.C_CYAN, 2)
	var set: Array = Art.player_set(cid, Settings.crew_id, Meta.paint_color(Settings.paint) if Settings.paint in Settings.unlocked_paints else "")
	var tex: Texture2D = ((set[2] as Array)[0] as Array)[int(title_t * 4.0) & 1]
	var w: float = tex.get_width() * 2.4
	var h: float = tex.get_height() * 2.4
	ci.draw_texture_rect(tex, Rect2(380 - w / 2.0, 150 - h, w, h), false, Color.WHITE)
	var up: Dictionary = Settings.upgraded_car(cdef)
	var y: float = 168.0
	for st in [["TOP", "top"], ["ACCEL", "acc"], ["STEER", "steer"], ["GRIP", "grip"], ["BRAKE", "brake"]]:
		Gx.text(ci, String(st[0]), 300, y, 8, Gx.C_CYAN)
		Gx.bar(ci, Rect2(356, y + 1, 110, 7), clampf((float(up[st[1]]) - 0.6) / 0.9, 0.05, 1.0), Gx.C_GOLD)
		y += 12.0
	if shop_msg != "":
		Gx.text(ci, shop_msg, 150, 242, 8, Gx.C_RED if shop_msg.begins_with("NOT") or shop_msg.begins_with("ALREADY") else Gx.C_CYAN, 1)
	Gx.text(ci, "UP/DN CHOOSE  ENTER BUY  L/R CAR", W / 2.0, H - 12, 8, Gx.C_DIM, 1)

func _draw_garage(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.04, 0.05, 0.14))
	for i in 12:
		ci.draw_rect(Rect2(0, 160 + i * 9, W, 9), Color(0.08 + i * 0.01, 0.09 + i * 0.01, 0.2 + i * 0.012))
	var c: Dictionary = Cars.LIST[garage_i]
	var unlocked: bool = c["id"] in Settings.unlocked_cars
	var crew: Dictionary = ArtCrew.CREWS[crew_i]
	var crew_ok: bool = crew["id"] in Settings.unlocked_crews
	Gx.header(ci, "GARAGE")
	Gx.text(ci, String(c["name"]), W / 2.0, 28, 8, Gx.C_WHITE if unlocked else Gx.C_DIM, 1)
	Gx.text(ci, "%d / %d" % [garage_i + 1, Cars.LIST.size()], W / 2.0, 38, 8, Gx.C_DIM, 1)
	var pnt: Dictionary = Meta.PAINTS[paint_i]
	var paint_ok: bool = pnt["id"] in Settings.unlocked_paints
	var set: Array = Art.player_set(String(c["id"]), String(crew["id"]) if crew_ok else Settings.crew_id, String(pnt["color"]) if paint_ok else Meta.paint_color(Settings.paint))
	var tex: Texture2D = ((set[2] as Array)[0] as Array)[int(title_t * 4.0) & 1]
	var m: Color = Color.WHITE if unlocked else Color(0.08, 0.08, 0.12)
	var sc: float = 2.0
	var w: float = tex.get_width() * sc
	var h: float = tex.get_height() * sc
	var side: Texture2D = _art("side_" + String(c["id"]))
	if side != null:
		var sw: float = 176.0
		var sh: float = sw * float(side.get_height()) / float(side.get_width())
		ci.draw_rect(Rect2(W / 2.0 - 90, 150, 180, 5), Color(0, 0, 0, 0.45))
		ci.draw_texture_rect(side, Rect2(W / 2.0 - sw / 2.0, 152 - sh, sw, sh), false, m)
		# small in-game rear view (shows paint + crew)
		var rw: float = tex.get_width() * 1.0
		var rh: float = tex.get_height() * 1.0
		Gx.panel(ci, Rect2(8, 52, 62, 44), Color(0, 0, 0, 0.45), Gx.C_DIM)
		ci.draw_texture_rect(tex, Rect2(39.0 - rw / 2.0, 92.0 - rh, rw, rh), false, m)
		Gx.text(ci, "IN-GAME", 39, 55, 8, Gx.C_DIM, 1)
	else:
		ci.draw_rect(Rect2(W / 2.0 - 70, 150 + 2, 140, 6), Color(0, 0, 0, 0.4))
		ci.draw_texture_rect(tex, Rect2(W / 2.0 - w / 2.0, 154 - h, w, h), false, m)
	Gx.text(ci, "<", 100, 100, 24, Gx.C_GOLD)
	Gx.text(ci, ">", 344, 100, 24, Gx.C_GOLD)
	# crew panel (top right)
	Gx.panel(ci, Rect2(344, 24, 128, 92), Color(0, 0, 0, 0.5), Gx.C_DIM)
	var ptex: Texture2D = ArtCrew.portrait(String(crew["id"]), int(title_t * 3.0) & 1)
	var gtex: Texture2D = _art("crew_" + String(crew["id"]))
	if gtex != null:
		ci.draw_texture_rect(gtex, Rect2(352, 38, 112, 63), false, Color.WHITE if crew_ok else Color(0.05, 0.05, 0.09))
	else:
		ci.draw_texture_rect(ptex, Rect2(352, 36, 112, 70), false, Color.WHITE if crew_ok else Color(0.06, 0.06, 0.1))
	Gx.text(ci, "CREW", 408, 27, 8, Gx.C_CYAN, 1)
	Gx.text(ci, "^", 350, 28, 8, Gx.C_GOLD)
	Gx.text(ci, "v", 458, 28, 8, Gx.C_GOLD)
	Gx.text(ci, String(crew["name"]) if crew_ok else "???", 408, 120, 8, Gx.C_WHITE if crew_ok else Gx.C_DIM, 1)
	if not crew_ok:
		Gx.text(ci, String(crew["unlock"]).to_upper(), 408, 131, 8, Gx.C_RED, 1)
	Gx.text(ci, "%d / %d CREWS" % [Settings.unlocked_crews.size(), ArtCrew.CREWS.size()], 408, 142, 8, Gx.C_DIM, 1)
	var stats := [["TOP", "top"], ["ACCEL", "acc"], ["STEER", "steer"], ["GRIP", "grip"]]
	for pi in Meta.PAINTS.size():
		var pr := Rect2(164 + pi * 19, 157, 16, 9)
		var pcol: Color = Color.html(String(Meta.PAINTS[pi]["color"]) if Meta.PAINTS[pi]["color"] != "" else String(c["color"]))
		if not (Meta.PAINTS[pi]["id"] in Settings.unlocked_paints):
			pcol = Color(0.12, 0.12, 0.18)
		ci.draw_rect(pr, pcol)
		ci.draw_rect(pr, Gx.C_GOLD if pi == paint_i else Color(1, 1, 1, 0.35), false, 1.0)
	Gx.text(ci, ("PAINT: " + String(pnt["name"])) if paint_ok else ("LOCKED: " + String(pnt["unlock"]).to_upper()), 240, 169, 8, Gx.C_WHITE if paint_ok else Gx.C_RED, 1)
	var y: float = 180.0
	for i in stats.size():
		var col: int = i % 2
		var row: int = i / 2
		var x: float = 70.0 + col * 180.0
		Gx.text(ci, String(stats[i][0]), x, y + row * 12, 8, Gx.C_CYAN)
		var v: float = float(c[stats[i][1]])
		Gx.bar(ci, Rect2(x + 52, y + row * 12 + 1, 70, 7), clampf((v - 0.6) / 0.8, 0.05, 1.0), Gx.C_GOLD if unlocked else Gx.C_DIM)
	Gx.text(ci, String(c["blurb"]), W / 2.0, 208, 8, Gx.C_WHITE, 1)
	if unlocked:
		var cur: bool = c["id"] == Settings.car_id and (crew["id"] == Settings.crew_id or not crew_ok)
		Gx.panel(ci, Rect2(W / 2.0 - 70, 222, 140, 18), Color(0.9, 0.2, 0.2, 0.6) if not cur else Color(0.1, 0.5, 0.2, 0.7))
		Gx.text(ci, "SELECTED" if cur else "SELECT", W / 2.0, 227, 8, Gx.C_WHITE, 1)
	else:
		Gx.text(ci, "LOCKED: " + String(c["unlock"]).to_upper(), W / 2.0, 227, 8, Gx.C_RED, 1)
	Gx.text(ci, "L/R CAR  UP/DN CREW  C PAINT  ENTER OK", W / 2.0, 250, 8, Gx.C_DIM, 1)

func _draw_map(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.14, 0.3))
	var land := Color(0.12, 0.3, 0.2)
	var pen := PackedVector2Array([Vector2(120, 30), Vector2(160, 34), Vector2(176, 70), Vector2(204, 100), Vector2(236, 120), Vector2(246, 150), Vector2(238, 190), Vector2(210, 216), Vector2(176, 232), Vector2(150, 226), Vector2(142, 190), Vector2(150, 150), Vector2(136, 110), Vector2(118, 70)])
	ci.draw_colored_polygon(pen, land)
	var bor := PackedVector2Array([Vector2(330, 90), Vector2(380, 70), Vector2(440, 70), Vector2(462, 110), Vector2(440, 160), Vector2(400, 200), Vector2(350, 190), Vector2(330, 140)])
	ci.draw_colored_polygon(bor, land)
	Gx.header(ci, "ROUTE MAP")
	for st: Dictionary in Stages.LIST:
		var seen: bool = st["id"] in Settings.seen_stages
		for nid: String in st["next"]:
			var a: Vector2 = st["map"]
			var b: Vector2 = Stages.get_stage(nid)["map"]
			var tr: bool = seen and (nid in Settings.seen_stages)
			ci.draw_line(a, b, Gx.C_GOLD if tr else Color(1, 1, 1, 0.18), 2.0 if tr else 1.0)
	for st: Dictionary in Stages.LIST:
		var seen2: bool = st["id"] in Settings.seen_stages
		var p: Vector2 = st["map"]
		ci.draw_circle(p, 5.0, Gx.C_GOLD if seen2 else Color(0.4, 0.45, 0.6))
		ci.draw_circle(p, 2.5, Color(0.1, 0.1, 0.2))
		var lab: String = String(st["short"]) if seen2 else "???"
		var lx: float = p.x + (-8.0 if p.x > 300.0 else 9.0)
		Gx.text(ci, lab, lx, p.y - 4, 8, Gx.C_WHITE if seen2 else Gx.C_DIM, 2 if p.x > 300.0 else 0)
	Gx.text(ci, "ROUTES DISCOVERED %d / %d" % [_routes_seen(), Stages.all_routes().size()], W / 2.0, H - 24, 8, Gx.C_CYAN, 1)
	Gx.text(ci, "ESC BACK", W / 2.0, H - 12, 8, Gx.C_DIM, 1)

func _routes_seen() -> int:
	var n: int = 0
	for route: Array in Stages.all_routes():
		var ok: bool = true
		for id: String in route:
			if not (id in Settings.seen_stages):
				ok = false
		if ok:
			n += 1
	return n

func _draw_ach(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.04, 0.12))
	Gx.header(ci, "ACHIEVEMENTS")
	Gx.text(ci, "%d / %d" % [Settings.achievements.size(), Meta.ACH.size()], W / 2.0, 26, 8, Gx.C_CYAN, 1)
	var per: int = 8
	var pages: int = ceili(Meta.ACH.size() / float(per))
	ach_page = posmod(ach_page, pages)
	var y: float = 44.0
	for i in range(ach_page * per, mini(Meta.ACH.size(), (ach_page + 1) * per)):
		var a: Dictionary = Meta.ACH[i]
		var got: bool = a["id"] in Settings.achievements
		Gx.text(ci, "*" if got else "-", 24, y, 8, Gx.C_GOLD if got else Gx.C_DIM)
		Gx.text(ci, String(a["name"]), 40, y, 8, Gx.C_WHITE if got else Gx.C_DIM)
		Gx.text(ci, String(a["desc"]), 40, y + 10, 8, Gx.C_CYAN if got else Color(0.4, 0.43, 0.56))
		y += 24.0
	Gx.text(ci, "< PAGE %d/%d >" % [ach_page + 1, pages], W / 2.0, H - 24, 8, Gx.C_GOLD, 1)
	Gx.text(ci, "L/R PAGE   ESC BACK", W / 2.0, H - 12, 8, Gx.C_DIM, 1)

func _draw_ending(ci: CanvasItem) -> void:
	var bg: Texture2D = _art("ending_" + ending_id)
	if bg != null:
		ci.draw_texture_rect(bg, Rect2(0, 0, W, H), false, Color.WHITE)
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.03, 0.1, 0.62 if bg != null else 0.8))
	var e: Dictionary = Meta.ENDINGS[ending_id]
	Gx.text(ci, "JOURNEY COMPLETE", W / 2.0, 20, 16, Gx.C_GOLD, 1)
	Gx.text(ci, String(e["title"]), W / 2.0, 52, 8, Gx.C_RED, 1)
	var y: float = 80.0
	for line: String in e["text"]:
		Gx.text(ci, line, W / 2.0, y, 8, Gx.C_WHITE, 1)
		y += 14.0
	Gx.text(ci, "RIVALS BEATEN %d / 4" % Settings.rivals_beaten.size(), W / 2.0, 134, 8, Gx.C_GOLD, 1)
	Gx.text(ci, "FINAL SCORE %d" % int(journey["score"]), W / 2.0, 150, 16, Gx.C_CYAN, 1)
	Gx.text(ci, "CRASHES %d   ROUTE %s" % [int(journey["crashes"]), " > ".join(journey["path"]).to_upper()], W / 2.0, 176, 8, Gx.C_DIM, 1)
	var ny: float = 194.0
	for n: Dictionary in notices:
		Gx.text(ci, _notice_tag(n) + String(n["text"]), W / 2.0, ny, 8, Gx.C_GOLD, 1)
		ny += 10.0
	if int(title_t * 2.0) % 2 == 0:
		Gx.text(ci, "PRESS ENTER", W / 2.0, H - 14, 8, Gx.C_WHITE, 1)

const CREDITS := [
	"HIGHWAY LEGENDS '88", "", "A MALAYSIAN ROAD TRIP", "", "DESIGN AND CODE", "BUILT WITH CLAUDE", "",
	"ENGINE", "GODOT 4", "", "FONT", "PRESS START 2P BY CODEMAN38", "", "MUSIC AND SOUND", "SYNTHESISED IN CODE", "",
	"STAGES", "MELAKA COASTAL RUN", "CAMERON HIGHLANDS", "EAST COAST SUNSET", "KLANG HARBOUR", "PAHANG MONSOON", "PENANG BRIDGE", "TITIWANGSA RIDGE", "SABAH SUMMIT ROAD", "",
	"THANK YOU FOR DRIVING", "", "SELAMAT JALAN!",
]

func _draw_credits(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 0.55))
	var y: float = H - credits_t * 18.0
	for line: String in CREDITS:
		if y > -10 and y < H:
			var big: bool = line == "HIGHWAY LEGENDS '88" or line == "SELAMAT JALAN!"
			Gx.text(ci, line, W / 2.0, y, 16 if big else 8, Gx.C_GOLD if big else (Gx.C_CYAN if line.to_upper() == line and line.length() < 16 and line != "" else Gx.C_WHITE), 1)
		y += 22.0 if line == "HIGHWAY LEGENDS '88" else 14.0
