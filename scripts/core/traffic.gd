class_name Traffic
extends RefCounted
## Left-hand traffic: same-direction vehicles use the left lane, oncoming use the right lane.

const VT := {
	"sedan": {"ww": 0.50, "half": 90.0, "w": 38, "same": [0.30, 0.52], "onc": [0.28, 0.46]},
	"taxi": {"ww": 0.50, "half": 90.0, "w": 12, "same": [0.28, 0.46], "onc": [0.28, 0.44]},
	"van": {"ww": 0.56, "half": 100.0, "w": 14, "same": [0.26, 0.42], "onc": [0.26, 0.40]},
	"bus": {"ww": 0.74, "half": 150.0, "w": 8, "same": [0.20, 0.30], "onc": [0.24, 0.34]},
	"lorry": {"ww": 0.68, "half": 140.0, "w": 12, "same": [0.18, 0.30], "onc": [0.22, 0.32]},
	"moto": {"ww": 0.24, "half": 50.0, "w": 16, "same": [0.38, 0.60], "onc": [0.34, 0.52]},
}

class Car:
	var z: float = 0.0
	var offset: float = -0.5
	var speed: float = 0.0
	var cruise: float = 0.0
	var oncoming: bool = false
	var type: String = "sedan"
	var ww: float = 0.5
	var half: float = 90.0
	var tex_r: Texture2D
	var tex_f: Texture2D
	var body_w: int = 40
	var scored: bool = false
	var hit: bool = false
	var seg: int = -1
	var dz: float = 0.0
	var prev_dz: float = 0.0
	var active: bool = false

var road: RoadModel
var cars: Array = []
var rng := RandomNumberGenerator.new()
var oncoming_p: float = 0.36
signal scored_overtake(label: String)

func _init(r: RoadModel, count: int, onc: float = 0.36) -> void:
	road = r
	oncoming_p = onc
	rng.randomize()
	for i in count:
		cars.append(Car.new())

func wrap_dz(z: float, pz: float) -> float:
	var d: float = z - pz
	var l: float = road.length
	if d > l / 2.0:
		d -= l
	if d < -l / 2.0:
		d += l
	return d

func pick_type() -> String:
	var t: float = rng.randf() * 100.0
	var acc: float = 0.0
	for k: String in VT:
		acc += float((VT[k] as Dictionary)["w"])
		if t < acc:
			return k
	return "sedan"

func setup(car: Car, pz: float, ahead: float) -> void:
	var type: String = pick_type()
	var v: Dictionary = VT[type]
	var oncoming: bool = rng.randf() < oncoming_p
	car.type = type
	car.ww = v["ww"]
	car.half = v["half"]
	car.oncoming = oncoming
	var lane: float = 0.74 if type == "moto" else 0.5
	car.offset = lane * (1.0 if oncoming else -1.0)
	if type != "moto":
		car.offset += (rng.randf() - 0.5) * 0.06
	var rg: Array = v["onc"] if oncoming else v["same"]
	car.cruise = (float(rg[0]) + rng.randf() * (float(rg[1]) - float(rg[0]))) * Cfg.MAX_SPEED * (-1.0 if oncoming else 1.0)
	car.speed = car.cruise
	var key: String
	match type:
		"sedan":
			key = "sedan%d" % rng.randi_range(0, 5)
		"taxi":
			key = "taxi"
		_:
			key = "%s%d" % [type, rng.randi_range(0, 1)]
	car.tex_r = Art.VEH[key + "_r"]
	car.tex_f = Art.VEH[key + "_f"]
	car.body_w = ArtCars.body_w(type)
	car.scored = false
	car.hit = false
	var z: float = 0.0
	for tries in 8:
		z = U.inc(pz, ahead + rng.randf() * 30000.0 + tries * 4000.0, road.length)
		var ok: bool = true
		for o: Car in cars:
			if o != car and o.active and absf(o.offset - car.offset) < 0.3 and absf(wrap_dz(o.z, z)) < 4200.0:
				ok = false
				break
		if ok:
			break
	place(car, z)
	car.active = true
	car.dz = wrap_dz(car.z, pz)
	car.prev_dz = car.dz

func place(car: Car, z: float) -> void:
	if car.seg >= 0 and road.cars[car.seg] != null:
		(road.cars[car.seg] as Array).erase(car)
	car.z = z
	car.seg = road.find(z)
	if road.cars[car.seg] == null:
		road.cars[car.seg] = []
	(road.cars[car.seg] as Array).append(car)

func clear_all() -> void:
	for c: Car in cars:
		if c.seg >= 0 and road.cars[c.seg] != null:
			(road.cars[c.seg] as Array).erase(c)
		c.seg = -1
		c.active = false

func reset(pz: float) -> void:
	clear_all()
	var n: int = cars.size()
	var window: float = Cfg.DRAW_DIST * Cfg.SEG_LEN + 30000.0
	for i in n:
		setup(cars[i], pz, 7000.0 + (window - 7000.0) * (i / float(n)))

func follow(car: Car) -> void:
	var dir: int = 1 if car.cruise > 0.0 else -1
	var sp: float = car.cruise
	for k in 7:
		var idx: int = posmod(car.seg + dir * k, road.n)
		var lst: Variant = road.cars[idx]
		if lst == null:
			continue
		for o: Car in (lst as Array):
			if o != car and absf(o.offset - car.offset) < 0.3 and o.cruise * dir > 0.0:
				var d: float = wrap_dz(o.z, car.z) * dir
				if d > 0.0 and d < 1600.0 and absf(o.speed) < absf(sp):
					sp = o.speed
	car.speed = sp

## Advance traffic. pz = player world z. scoring = award overtakes this frame.
func update(dt: float, player_x: float, pz: float, scoring: bool) -> void:
	for car: Car in cars:
		if not car.active:
			continue
		follow(car)
		var nz: float = U.inc(car.z, dt * car.speed, road.length)
		var ns: int = road.find(nz)
		car.z = nz
		if ns != car.seg:
			(road.cars[car.seg] as Array).erase(car)
			if road.cars[ns] == null:
				road.cars[ns] = []
			(road.cars[ns] as Array).append(car)
			car.seg = ns
		car.prev_dz = car.dz
		car.dz = wrap_dz(car.z, pz)
		if car.dz < -4500.0 or car.dz > Cfg.DRAW_DIST * Cfg.SEG_LEN + 90000.0:
			setup(car, pz, Cfg.DRAW_DIST * Cfg.SEG_LEN + 2500.0)
			continue
		if scoring and not car.scored and not car.hit and car.prev_dz > 0.0 and car.dz <= 0.0:
			var lat: float = absf(player_x - car.offset)
			if not car.oncoming and lat < 1.3 and lat > 0.2:
				car.scored = true
				scored_overtake.emit("OVERTAKE +200")
			elif car.oncoming and lat < 0.78 and lat > 0.2:
				car.scored = true
				scored_overtake.emit("NEAR MISS +200")
