class_name Rival
extends RefCounted
## AI opponent that races the player down the same road, overtaking traffic via the oncoming lane.

const DEFS := {
	"rocket": {"id": "rocket", "name": "DATUK ROCKET", "short": "ROCKET", "car": "harimau", "color": "#e8c75a", "crew": "rival_rocket", "skill": 0.98},
	"rani": {"id": "rani", "name": "RIMBA RANI", "short": "RANI", "car": "rimba", "color": "#2f7a3a", "crew": "rival_rani", "skill": 1.0},
	"tiger": {"id": "tiger", "name": "TIGER TOK", "short": "TIGER", "car": "cili", "color": "#ff7a1a", "crew": "rival_tiger", "skill": 1.02},
	"raja": {"id": "raja", "name": "RAJA GUNUNG", "short": "RAJA", "car": "legenda", "color": "#1c1c22", "crew": "rival_raja", "skill": 1.05},
}
const STAGE_RIVAL := {"s1": "rocket", "s2a": "rocket", "s2b": "rocket", "s3a": "rani", "s3b": "rani", "s4a": "tiger", "s4b": "tiger", "s5": "raja"}
const PACE := {"easy": 0.70, "normal": 0.78, "hard": 0.86}

var def: Dictionary
var road: RoadModel
var z: float = 0.0
var x: float = -0.5
var speed: float = 0.0
var lean: float = 0.0
var braking: bool = false
var finished: bool = false
var pace: float = 0.78
var prev_rel: float = 1.0
var started: bool = false

func _init(d: Dictionary, r: RoadModel, diff_id: String) -> void:
	def = d
	road = r
	pace = float(PACE[diff_id]) * float(d["skill"])
	reset()

func reset() -> void:
	z = Cfg.PLAYER_Z + 2600.0
	x = 0.5
	speed = 0.0
	finished = false
	started = false
	prev_rel = 1.0
	braking = false

func _rel(cz: float) -> float:
	var d: float = cz - z
	var L: float = road.length
	if d > L / 2.0:
		d -= L
	elif d < -L / 2.0:
		d += L
	return d

func update(dt: float, race: Race) -> void:
	var si: int = road.find(z)
	var curve: float = road.curve[si]
	var target: float = pace * (1.0 - minf(0.40, absf(curve) * 0.09))
	var pz: float = race.pos + Cfg.PLAYER_Z
	var gap: float = z - pz
	target *= clampf(1.0 - gap / 500000.0, 0.93, 1.07)
	var block: bool = false
	var right_clear: bool = true
	var brake: bool = false
	for k in range(-10, 70):
		var lst: Variant = road.cars[posmod(si + k, road.n)]
		if lst == null:
			continue
		for c: Traffic.Car in (lst as Array):
			var d: float = _rel(c.z)
			var cs: float = c.speed / Cfg.MAX_SPEED
			if not c.oncoming and absf(c.offset - x) < 0.35 and d > -2800.0 and d < 9000.0 and cs < speed / Cfg.MAX_SPEED + 0.25:
				block = true
			if absf(c.offset - 0.5) < 0.45 and d > -3200.0 and d < 17000.0:
				right_clear = false
			if not c.oncoming and absf(c.offset - x) < 0.35 and d > 0.0 and d < 5200.0:
				target = minf(target, cs * 0.93 + (0.12 if d > 2500.0 else 0.0))
				if d < 1800.0 and speed / Cfg.MAX_SPEED > cs:
					brake = true
	var lane: float = x
	if x < 0.0:
		lane = 0.5 if (block and right_clear) else -0.5
	else:
		lane = 0.5 if block else -0.5
		if not block and not right_clear:
			lane = -0.5
	var old_x: float = x
	x += clampf(lane - x, -0.9 * dt, 0.9 * dt)
	lean = clampf((x - old_x) / maxf(dt, 0.0001) / 0.9, -1.0, 1.0)
	if not started:
		return
	var tgt_speed: float = target * Cfg.MAX_SPEED
	var acc: float = clampf(tgt_speed - speed, -0.62 * Cfg.MAX_SPEED * dt, 0.22 * Cfg.MAX_SPEED * dt)
	braking = acc < -50.0 or brake
	speed = maxf(0.0, speed + acc)
	z += speed * dt
	if z >= road.finish_dist + Cfg.PLAYER_Z:
		finished = true
