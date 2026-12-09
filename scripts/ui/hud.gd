class_name Hud
extends RefCounted
## In-race HUD, drawn over the road view.

static var _faces: Dictionary = {}

static func _rival_face(id: String) -> Texture2D:
	if not _faces.has(id):
		var path: String = "res://assets/art/rival_%s.png" % id
		_faces[id] = load(path) if ResourceLoader.exists(path) else null
	return _faces[id]

static func draw(ci: CanvasItem, r: Race, station_name: String, station_t: float, tag: String = "") -> void:
	var W: float = Cfg.W
	var arcade: bool = not r.time_attack()
	# top bar
	ci.draw_rect(Rect2(0, 0, W, 24), Color(0, 0, 0, 0.45))
	Gx.text(ci, "SCORE", 8, 3, 8, Gx.C_CYAN)
	Gx.text(ci, str(int(r.score)), 8, 13, 8, Gx.C_WHITE)
	if arcade:
		var low: bool = r.time < 10.0 and r.state == "playing"
		var tc: Color = Gx.C_RED if (low and int(r.clock * 4.0) % 2 == 0) else Gx.C_GOLD
		Gx.text(ci, "TIME", W / 2.0, 2, 8, Gx.C_CYAN, 1)
		Gx.text(ci, "%02d" % maxi(0, ceili(r.time)), W / 2.0, 11, 16, tc, 1)
	else:
		Gx.text(ci, "LAP TIME", W / 2.0, 2, 8, Gx.C_CYAN, 1)
		Gx.text(ci, U.fmt_time(r.elapsed), W / 2.0, 12, 8, Gx.C_GOLD, 1)
		var key: String = "%s|%s" % [r.stage["id"], r.car["id"]]
		if Settings.best.has(key):
			Gx.text(ci, "BEST " + U.fmt_time(float(Settings.best[key])), W / 2.0, 22, 8, Gx.C_DIM, 1)
	Gx.text(ci, String(r.stage["short"]), W - 8, 3, 8, Gx.C_CYAN, 2)
	var km: float = clampf(r.pos / r.road.finish_dist, 0.0, 1.0)
	Gx.bar(ci, Rect2(W - 108, 14, 100, 6), km, Gx.C_GOLD)
	for c in r.road.checkpoints:
		var cx: float = W - 108 + 100.0 * float(c) / r.road.finish_dist
		ci.draw_rect(Rect2(cx, 12, 1, 10), Gx.C_WHITE)
	# speed / gear / rpm (bottom centre, clear of touch pads)
	var cx2: float = W / 2.0
	Gx.text(ci, "%d" % roundi(r.kmh()), cx2 + 24, Cfg.H - 28, 16, Gx.C_WHITE, 2)
	Gx.text(ci, "KM/H", cx2 + 28, Cfg.H - 22, 8, Gx.C_DIM)
	Gx.text(ci, "G%d" % (r.gear + 1), cx2 - 66, Cfg.H - 28, 16, Gx.C_GOLD)
	Gx.bar(ci, Rect2(cx2 - 50, Cfg.H - 9, 100, 5), r.rpm, Gx.C_RED if r.rpm > 0.88 else Gx.C_GOLD)
	# hearts of progress: overtake counter
	Gx.text(ci, "PASS %d" % r.overtakes, 8, 28, 8, Gx.C_WHITE)
	if r.rival != null and r.state == "playing":
		var gap_m: float = (r.rival.z - (r.pos + Cfg.PLAYER_Z)) / 240.0
		var ahead: bool = gap_m > 0.0
		var pt: Texture2D = _rival_face(String(r.rival.def["id"]))
		var tx: float = 8.0
		if pt != null:
			ci.draw_texture_rect(pt, Rect2(8, 46, 14, 14), false, Color.WHITE)
			ci.draw_rect(Rect2(8, 46, 14, 14), Gx.C_RED if ahead else Gx.C_CYAN, false, 1.0)
			tx = 26.0
		Gx.text(ci, "%s %s%dM" % [String(r.rival.def["short"]), "+" if ahead else "-", int(absf(gap_m))], tx, 49, 8, Gx.C_RED if ahead else Gx.C_CYAN)
	if tag != "":
		Gx.text(ci, tag, 8, 38, 8, Gx.C_GOLD)
	if r.pop_t > 0.0:
		Gx.text(ci, r.pop_text, W / 2.0, 54, 8, Gx.C_GOLD, 1)
	# centre messages
	if r.state == "ready":
		var n: int = ceili(r.ready_t - 0.4)
		if n > 0:
			Gx.text(ci, str(n), W / 2.0, 80, 24, Gx.C_GOLD, 1)
		else:
			Gx.text(ci, "GO!", W / 2.0, 80, 24, Gx.C_RED, 1)
		Gx.text(ci, String(r.stage["name"]), W / 2.0, 40, 8, Gx.C_WHITE, 1)
	elif r.msg_t > 0.0 and r.msg_text != "":
		Gx.text(ci, r.msg_text, W / 2.0, 62, 16, Gx.C_GOLD, 1)
		if r.msg_sub != "":
			Gx.text(ci, r.msg_sub, W / 2.0, 84, 8, Gx.C_WHITE, 1)
	if r.bonus_flash > 0.0 and int(r.clock * 8.0) % 2 == 0:
		Gx.text(ci, "EXTENDED TIME", W / 2.0, 96, 8, Gx.C_CYAN, 1)
	if station_t > 0.0:
		Gx.text(ci, "♪ " + station_name, 8, Cfg.H - 40, 8, Gx.C_CYAN)
