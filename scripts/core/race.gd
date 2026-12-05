class_name Race
extends RefCounted
## One run through one stage: physics, traffic, collisions, checkpoints, scoring.
## State machine: ready -> playing -> done | over. (demo = title screen autopilot)

signal checkpoint(index: int, bonus: float)
signal crashed(dir: float)
signal overtake(label: String)
signal finished
signal time_up
signal said(text: String, sub: String)
signal gear_changed

const DIFF := {
	"easy": {"name": "EASY", "time": 1.25, "bonus": 1.2, "traffic": 0.7, "cent": 0.82, "crash": 0.8, "onc": 0.28},
	"normal": {"name": "NORMAL", "time": 1.0, "bonus": 1.0, "traffic": 1.0, "cent": 1.0, "crash": 1.0, "onc": 0.36},
	"hard": {"name": "HARD", "time": 0.85, "bonus": 0.9, "traffic": 1.3, "cent": 1.15, "crash": 1.25, "onc": 0.44},
}
const GEAR_AT := [0.0, 0.14, 0.30, 0.50, 0.72]

var stage: Dictionary
var car: Dictionary
var diff: Dictionary
var diff_id: String = "normal"
var crew_id: String = "locals"
var rival: Rival = null
var rival_beaten: bool = false
var paint: String = ""             # hex colour override, "" = stock
var rec_p: Array = []              # ghost recording (10 Hz)
var rec_x: Array = []
var _rec_t: float = 0.0
var ghost: Dictionary = {}         # playback data {"p": [], "x": []}
var mode: String = "arcade"       # arcade | time_attack | demo
var env: Env
var road: RoadModel
var traffic: Traffic
var fx := Fx.new()

var state: String = "ready"
var clock: float = 0.0
var pos: float = 0.0
var prev_pos: float = 0.0
var speed: float = 0.0
var player_x: float = -0.5
var steer: float = 0.0
var gear: int = 0
var rpm: float = 0.15
var shift_t: float = 0.0
var skid: float = 0.0
var off: bool = false
var braking: bool = false
var throttle: float = 0.0
var crash_t: float = 0.0
var crash_dir: float = 0.0
var invuln: float = 0.0
var shake: float = 0.0
var flash: float = 0.0
var bounce: float = 0.0
var bounce_kick: float = 0.0
var bounce_ph: float = 0.0
var wheel_ph: float = 0.0
var bg0: float = 0.0
var bg1: float = 0.0
var bg2: float = 0.0
var car_sx: float = 240.0
var car_sy: float = 252.0
var player_seg: int = 0
var sea_amt: float = 0.0
var time: float = 100.0           # countdown (arcade)
var elapsed: float = 0.0
var score: float = 0.0
var overtakes: int = 0
var crashes: int = 0
var top_kmh: float = 0.0
var cp_idx: int = 0
var splits: Array = []
var ready_t: float = 3.4
var last_beep: int = 4
var msg_text: String = ""
var msg_sub: String = ""
var msg_t: float = 0.0
var pop_text: String = ""
var pop_t: float = 0.0
var bonus_flash: float = 0.0
var end_t: float = 0.0
var last_sec: int = 99
var choice: int = -1              # junction choice at the finish (0 left, 1 right)
var result: Dictionary = {}
var bot: bool = false
var lightning: float = 0.0
var next_bolt: float = 6.0
var crossed_finish: bool = false

func _init(st: Dictionary, car_def: Dictionary, diff_key: String = "normal", mode_key: String = "arcade", mods: Dictionary = {}) -> void:
	stage = st
	car = car_def
	diff_id = diff_key
	diff = (DIFF[diff_key] as Dictionary).duplicate()
	for k in mods:
		diff[k] = float(diff[k]) * float(mods[k])
	mode = mode_key
	env = Env.make(st)
	road = RoadModel.new()
	road.build(st, env)
	var count: int = maxi(3, roundi(float(st["traffic"]) * float(diff["traffic"])))
	traffic = Traffic.new(road, count, float(diff["onc"]))
	traffic.scored_overtake.connect(_on_overtake)
	reset()

func reset() -> void:
	pos = 0.0
	prev_pos = 0.0
	speed = 0.0
	player_x = -0.5
	steer = 0.0
	gear = 0
	rpm = 0.15
	shift_t = 0.0
	skid = 0.0
	crash_t = 0.0
	invuln = 0.0
	shake = 0.0
	flash = 0.0
	bounce = 0.0
	bounce_kick = 0.0
	bg0 = 0.0
	bg1 = 0.0
	bg2 = 0.0
	end_t = 0.0
	choice = -1
	crossed_finish = false
	time = float(stage["start_time"]) * float(diff["time"])
	elapsed = 0.0
	score = 0.0
	overtakes = 0
	crashes = 0
	top_kmh = 0.0
	cp_idx = 0
	rival_beaten = false
	if rival != null:
		rival.reset()
	splits.clear()
	rec_p.clear()
	rec_x.clear()
	_rec_t = 0.0
	ready_t = 3.4
	last_beep = 4
	msg_t = 0.0
	pop_t = 0.0
	bonus_flash = 0.0
	last_sec = 99
	result = {}
	player_seg = road.find(Cfg.PLAYER_Z)
	fx.clear()
	traffic.reset(Cfg.PLAYER_Z)
	state = "demo" if mode == "demo" else "ready"
	if state == "demo":
		speed = Cfg.MAX_SPEED * 0.4

func top_speed() -> float:
	return Cfg.MAX_SPEED * float(car["top"])

func kmh() -> float:
	return speed / Cfg.MAX_SPEED * Cfg.KMH_MAX

func say(t: String, sub: String = "", dur: float = 2.0) -> void:
	msg_text = t
	msg_sub = sub
	msg_t = dur
	said.emit(t, sub)

func add_score(n: float, label: String = "") -> void:
	score += n
	if label != "":
		pop_text = label
		pop_t = 1.3

func _on_overtake(label: String) -> void:
	overtakes += 1
	add_score(200.0, label)
	overtake.emit(label)

func time_attack() -> bool:
	return mode == "time_attack"

# ------------------------------------------------------------------ update
func update(dt: float, inp: Dictionary) -> void:
	clock += dt
	if msg_t > 0.0:
		msg_t -= dt
	if pop_t > 0.0:
		pop_t -= dt
	if bonus_flash > 0.0:
		bonus_flash -= dt
	if flash > 0.0:
		flash -= dt
	if env.storm:
		next_bolt -= dt
		if next_bolt <= 0.0:
			lightning = 0.35
			next_bolt = randf_range(4.0, 11.0)
		lightning = maxf(0.0, lightning - dt)
	var i: Dictionary = inp
	match state:
		"playing":
			if bot:
				i = Bot.read(self, 1.0)
		"demo":
			i = Bot.read(self, 0.58)
		"ready":
			rpm += ((0.8 if inp.get("a", false) else 0.15) - rpm) * minf(1.0, dt * 8.0)
			ready_t -= dt
			var n: int = ceili(ready_t - 0.4)
			if n != last_beep:
				last_beep = n
				said.emit("", "beep%d" % n)
			player_seg = road.find(Cfg.PLAYER_Z)
			traffic.update(0.0, player_x, pos + Cfg.PLAYER_Z, false)
			if ready_t <= 0.0:
				state = "playing"
			return
		_:
			i = {"l": false, "r": false, "a": false, "b": true}
	if state == "demo" and pos > 1500.0 * Cfg.SEG_LEN:
		pos = 0.0
		traffic.reset(Cfg.PLAYER_Z)
	_physics(dt, i)
	var pz: float = pos + Cfg.PLAYER_Z
	traffic.update(dt, player_x, pz, state == "playing")
	if rival != null:
		rival.started = state == "playing" or state == "done" or state == "over"
		rival.update(dt, self)
	fx.update(dt)
	if state == "playing":
		_play_rules(dt, pz)
	elif state == "over" or state == "done":
		end_t += dt

func _physics(dt: float, inp: Dictionary) -> void:
	var m: float = Cfg.MAX_SPEED
	var top: float = top_speed()
	var seg_i: int = road.find(pos + Cfg.PLAYER_Z)
	player_seg = seg_i
	var curve: float = road.curve[seg_i]
	var spn: float = speed / m
	var sp: float = speed / top
	var wet: float = env.rain if env.wet else 0.0
	var wet_grip: float = 1.0 - 0.22 * wet / maxf(0.5, float(car["wet"]))
	var tgt: float = (1.0 if inp.get("r", false) else 0.0) - (1.0 if inp.get("l", false) else 0.0)
	var rate: float = 7.0 if tgt != 0.0 else 9.0
	steer += clampf(tgt - steer, -rate * dt, rate * dt)
	var auth: float = clampf(spn * 2.2, 0.0, 1.0) * (1.9 - 0.35 * spn) * float(car["steer"]) * (0.5 + 0.5 * wet_grip)
	if crash_t > 0.0:
		auth *= 0.25
	player_x += steer * auth * dt
	var cent: float = Cfg.CENTRIFUGAL * float(diff["cent"]) / float(car["grip"]) / wet_grip
	player_x -= (dt * 2.0 * spn) * spn * curve * cent
	if crash_t > 0.0:
		player_x += crash_dir * crash_t * 1.5 * dt
	off = absf(player_x) > 1.08
	var limit: float = top * 0.25 * float(car["off"])
	var a: float = 0.0
	if inp.get("a", false):
		a = (top * 0.27 * (1.03 - sp) + top * 0.10 * pow(maxf(0.0, 1.0 - sp * 2.2), 2.0)) * float(car["acc"])
		if shift_t > 0.0:
			a *= 0.4
	else:
		a = -m * (0.04 + 0.08 * spn)
	if inp.get("b", false):
		a = -m * 0.62 * float(car["brake"]) * (1.0 - 0.18 * wet)
	if off and speed > limit:
		a = -m * 0.5 / float(car["off"])
	if crash_t > 0.0 and a > 0.0:
		a *= 0.5
	speed = clampf(speed + a * dt, 0.0, top)
	braking = bool(inp.get("b", false)) and speed > 400.0
	throttle = 1.0 if inp.get("a", false) else 0.0
	# automatic gearbox with hysteresis
	var g: int = gear
	if g < 4 and sp >= float(GEAR_AT[g + 1]):
		g += 1
	elif g > 0 and sp < float(GEAR_AT[g]) - 0.03:
		g -= 1
	if g != gear:
		if g > gear and inp.get("a", false):
			shift_t = 0.12
		gear = g
		gear_changed.emit()
	if shift_t > 0.0:
		shift_t -= dt
	var lo: float = GEAR_AT[gear]
	var hi: float = GEAR_AT[gear + 1] if gear < 4 else 1.0
	var frac: float = clampf((sp - lo) / (hi - lo), 0.0, 1.0)
	var rpm_t: float = 0.18 + 0.82 * frac * (1.0 if gear == 0 else 0.9 + 0.1 * throttle) - (0.2 if shift_t > 0.0 else 0.0)
	rpm += (clampf(rpm_t, 0.12, 1.0) - rpm) * minf(1.0, dt * 14.0)
	var adv: float = speed * dt
	prev_pos = pos
	pos += adv
	player_x = clampf(player_x, -Cfg.OFF_LIMIT, Cfg.OFF_LIMIT)
	var sk: float = maxf(0.0, (absf(steer) * spn - 0.62) * 3.5) + (0.55 if braking and spn > 0.45 else 0.0) + (0.9 if crash_t > 0.0 else 0.0)
	sk += maxf(0.0, absf(curve) * spn * spn * 0.12 - 0.45) + wet * 0.15 * spn * absf(steer)
	skid = clampf(sk, 0.0, 1.0)
	bounce_ph += dt * (6.0 + spn * 24.0)
	bounce = (sin(bounce_ph) * 0.6 + sin(bounce_ph * 2.3) * 0.4) * spn * (2.6 if off else 0.9) + bounce_kick
	bounce_kick *= pow(0.002, dt)
	wheel_ph += adv
	if crash_t > 0.0:
		crash_t -= dt
	if invuln > 0.0:
		invuln -= dt
	if shake > 0.0:
		shake -= dt
	bg0 += -curve * spn * dt * 6.0
	bg1 += -curve * spn * dt * 14.0
	bg2 += -curve * spn * dt * 3.0
	# particles
	if off and speed > 800.0 and randf() < 0.6:
		fx.spawn(0, car_sx + (randf() - 0.5) * 90.0, car_sy - 4.0, (randf() - 0.5) * 50.0, -20.0 - randf() * 30.0, 0.5, 3 + randi() % 3)
	if skid > 0.25 and randf() < 0.7:
		for sx in [-34.0, 34.0]:
			fx.spawn(1, car_sx + sx, car_sy - 2.0, (randf() - 0.5) * 20.0, -12.0 - randf() * 14.0, 0.45, 3)
	if wet > 0.0 and spn > 0.35 and randf() < 0.5:
		for sx in [-40.0, 40.0]:
			fx.spawn(5, car_sx + sx, car_sy - 6.0, (randf() - 0.5) * 40.0, -30.0 - randf() * 30.0, 0.4, 2)

func _play_rules(dt: float, pz: float) -> void:
	elapsed += dt
	_rec_t += dt
	if _rec_t >= 0.1:
		_rec_t -= 0.1
		rec_p.append(int(pos))
		rec_x.append(int(player_x * 100.0))
	if not time_attack():
		time -= dt
	var k: float = kmh()
	if k > top_kmh:
		top_kmh = k
	var dp: float = pos - prev_pos
	if dp > 0.0:
		score += dp / Cfg.UNITS_PER_KM * 500.0
	_collide_cars()
	_rival_rules(pz)
	_collide_roadside(int((prev_pos + Cfg.PLAYER_Z) / Cfg.SEG_LEN), int(pz / Cfg.SEG_LEN))
	while cp_idx < road.checkpoints.size() and pos >= road.checkpoints[cp_idx]:
		var bonus: float = float(stage["cp_bonus"]) * float(diff["bonus"])
		splits.append(elapsed)
		cp_idx += 1
		if time_attack():
			say("CHECKPOINT %d" % cp_idx, U.fmt_time(elapsed), 2.0)
		else:
			time += bonus
			add_score(1000.0, "CHECKPOINT +1000")
			bonus_flash = 2.2
			say("CHECKPOINT!", "+%d SECONDS" % roundi(bonus), 2.2)
		checkpoint.emit(cp_idx, bonus)
	if not time_attack():
		var sec: int = ceili(time)
		if sec <= 10 and sec != last_sec and sec > 0:
			said.emit("", "tick%d" % sec)
		last_sec = sec
	if pos >= road.finish_dist:
		_finish()
	elif not time_attack() and time <= 0.0:
		time = 0.0
		state = "over"
		end_t = 0.0
		result = _stats(false)
		time_up.emit()

func _collide_cars() -> void:
	if invuln > 0.0:
		return
	var pw: float = Cfg.PLAYER_W
	for c: Traffic.Car in traffic.cars:
		if not c.active or c.hit:
			continue
		var lat: float = player_x - c.offset
		var need: float = (pw + c.ww) * 0.5 * 0.88
		if absf(lat) >= need:
			continue
		var closing: float = speed - c.speed
		if closing <= 0.0 and c.dz < 0.0:
			continue
		var near: bool = absf(c.dz) < c.half
		var swept: bool = c.prev_dz > 0.0 and c.dz <= 0.0 and c.dz > -c.half * 3.0
		if not (near or swept):
			continue
		c.hit = true
		var dir: float = signf(lat) if lat != 0.0 else (1.0 if randf() < 0.5 else -1.0)
		var mass: float = float(car["mass"])
		if not c.oncoming:
			pos = U.inc(c.z, -(Cfg.PLAYER_Z + c.half + 180.0), road.length)
			speed = maxf(0.0, minf(speed, absf(c.speed)) * 0.55 / (0.85 + 0.15 * mass) / float(diff["crash"]))
		else:
			speed = minf(speed * 0.3, Cfg.MAX_SPEED * 0.16)
		player_x = clampf(player_x + dir * 0.32 / sqrt(mass), -Cfg.OFF_LIMIT, Cfg.OFF_LIMIT)
		_crash(dir)
		break

func _collide_roadside(a: int, b: int) -> void:
	if invuln > 0.0:
		return
	for i in range(a + 1, b + 1):
		var lst: Variant = road.sprites[i % road.n]
		if lst == null:
			continue
		for sp: Dictionary in (lst as Array):
			if float(sp["hw"]) <= 0.0:
				continue
			if absf(player_x - float(sp["off"])) < float(sp["hw"]) + Cfg.PLAYER_W * 0.42:
				speed = minf(speed, Cfg.MAX_SPEED * 0.10)
				player_x = clampf(signf(player_x) * 0.82, -1.0, 1.0)
				_crash(-signf(float(sp["off"])))
				return

func attach_rival(def: Dictionary) -> void:
	rival = Rival.new(def, road, diff_id)

func _rival_rules(pz: float) -> void:
	if rival == null:
		return
	var rel: float = rival.z - pz
	if rival.prev_rel > 0.0 and rel <= 0.0 and absf(player_x - rival.x) < 1.3:
		add_score(500.0, "RIVAL PASSED +500")
		overtake.emit("RIVAL")
	elif rival.prev_rel < 0.0 and rel >= 0.0:
		pop_text = "RIVAL AHEAD!"
		pop_t = 1.2
	rival.prev_rel = rel
	if absf(rel) < 420.0 and absf(player_x - rival.x) < 0.42 and invuln <= 0.0:
		_crash(signf(player_x - rival.x) if player_x != rival.x else 1.0)
		rival.speed *= 0.55

func _crash(dir: float) -> void:
	if invuln > 0.0:
		return
	invuln = 1.0 * float(diff["crash"])
	crash_t = 0.55
	crash_dir = dir
	shake = 0.4
	flash = 0.2
	crashes += 1
	bounce_kick = 6.0
	for k in 14:
		fx.spawn(2, car_sx + (randf() - 0.5) * 60.0, car_sy - 30.0, (randf() - 0.5) * 220.0, -80.0 - randf() * 120.0, 0.5, 2 + randi() % 2)
	crashed.emit(dir)

func _finish() -> void:
	state = "done"
	end_t = 0.0
	crossed_finish = true
	choice = 0 if player_x < 0.0 else 1
	if rival != null and not rival.finished:
		rival_beaten = true
		add_score(2000.0, "RIVAL BEATEN +2000")
	var left: int = 0 if time_attack() else floori(time)
	var bonus: int = left * 100
	add_score(float(bonus))
	result = _stats(true)
	result["bonus"] = bonus
	result["rival"] = rival.def["id"] if rival != null else ""
	result["rival_beaten"] = rival_beaten
	result["left"] = left
	result["score"] = int(score)
	for k in 40:
		fx.spawn(4, 40.0 + randf() * 400.0, 20.0 + randf() * 40.0, (randf() - 0.5) * 60.0, 20.0 + randf() * 60.0, 2.2, 3)
	finished.emit()

func _stats(done: bool) -> Dictionary:
	return {"done": done, "km": minf(pos, road.finish_dist) / Cfg.UNITS_PER_KM, "total": road.finish_dist / Cfg.UNITS_PER_KM,
		"score": int(score), "overtakes": overtakes, "crashes": crashes, "top": roundi(top_kmh), "elapsed": elapsed,
		"left": maxf(0.0, time), "bonus": 0, "choice": choice, "splits": splits.duplicate(), "stage": stage["id"], "car": car["id"],
		"diff": diff_id, "mode": mode, "weather": stage["weather"], "time_of_day": stage["time"]}

## Ghost position for the current elapsed time: Vector3(pos, x, active). active = 0 when there is no ghost.
func ghost_at() -> Vector3:
	if ghost.is_empty():
		return Vector3.ZERO
	var gp: Array = ghost["p"]
	if gp.size() < 2:
		return Vector3.ZERO
	var f: float = elapsed / 0.1
	var i: int = mini(int(f), gp.size() - 2)
	var t: float = clampf(f - i, 0.0, 1.0)
	var gx: Array = ghost["x"]
	return Vector3(lerpf(float(gp[i]), float(gp[i + 1]), t), lerpf(float(gx[i]), float(gx[i + 1]), t) / 100.0, 1.0)
