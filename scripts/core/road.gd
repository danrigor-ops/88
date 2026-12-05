class_name RoadModel
extends RefCounted
## Segment-based road: geometry, scenery, gates and per-frame projection scratch space.

var stage: Dictionary
var env: Env
var n: int = 0
var length: float = 0.0
var y1 := PackedFloat32Array()
var y2 := PackedFloat32Array()
var curve := PackedFloat32Array()
var sea_l := PackedFloat32Array()
var sea_r := PackedFloat32Array()
var sprites: Array = []           # per segment: Array of sprite dicts (or null)
var cars: Array = []              # per segment: Array of Car (or null)
var gates: Dictionary = {}        # seg index -> {type, left, right}
var finish_seg: int = 0
var finish_dist: float = 0.0
var checkpoints := PackedFloat32Array()
var fork: bool = false
# projection scratch (filled by the renderer every frame)
var sx1 := PackedFloat32Array()
var sy1 := PackedFloat32Array()
var sw1 := PackedFloat32Array()
var ss1 := PackedFloat32Array()
var cz1 := PackedFloat32Array()
var sx2 := PackedFloat32Array()
var sy2 := PackedFloat32Array()
var sw2 := PackedFloat32Array()
var ss2 := PackedFloat32Array()
var clip := PackedFloat32Array()
var fogv := PackedFloat32Array()

func build(st: Dictionary, e: Env) -> void:
	stage = st
	env = e
	var rows: Array
	if st.has("layout"):
		rows = (st["layout"] as Array).duplicate(true)
	else:
		var g: Dictionary = st["gen"]
		rows = RoadBuilder.gen_rows(int(st["seed"]), int(g["segs"]), float(g["curve"]), float(g["hill"]), float(g["straight"]))
	if st.get("mirror", false):
		var rev: Array = (st["layout"] as Array).duplicate(true)
		rev.reverse()
		for r: Array in rev:
			rows.append([r[0], r[1], r[2], -float(r[3]), -float(r[4])])
	y1.clear()
	curve.clear()
	var y: float = 0.0
	for r: Array in rows:
		var en: int = r[0]
		var ho: int = r[1]
		var le: int = r[2]
		var cv: float = r[3]
		var start_y: float = y
		var end_y: float = start_y + float(r[4]) * Cfg.SEG_LEN
		var total: int = en + ho + le
		for k in total:
			var c: float
			if k < en:
				c = U.ease_in(0.0, cv, k / float(en))
			elif k < en + ho:
				c = cv
			else:
				c = U.ease_in_out(cv, 0.0, (k - en - ho) / float(le))
			y1.append(U.ease_in_out(start_y, end_y, k / float(total)))
			curve.append(c)
		y = end_y
	var back: int = 120
	for k in back:
		y1.append(U.ease_in_out(y, 0.0, k / float(back)))
		curve.append(0.0)
	var end_straight: int = 260
	for k in end_straight:
		y1.append(0.0)
		curve.append(0.0)
	n = y1.size()
	length = n * Cfg.SEG_LEN
	y2.resize(n)
	for i in n:
		y2[i] = y1[i + 1] if i < n - 1 else 0.0
	finish_seg = n - end_straight + 40
	finish_dist = finish_seg * Cfg.SEG_LEN
	checkpoints.clear()
	for f: float in st["cp"]:
		checkpoints.append(roundf(f * finish_seg) * Cfg.SEG_LEN)
	fork = Stages.has_fork(st)
	_alloc()
	gates.clear()
	for d in checkpoints:
		gates[int(d / Cfg.SEG_LEN)] = {"type": 1}
	if fork:
		var nx: Array = st["next"]
		gates[finish_seg] = {"type": 4, "left": Stages.get_stage(nx[0])["short"], "right": Stages.get_stage(nx[1])["short"]}
		gates[finish_seg - 330] = {"type": 3, "left": Stages.get_stage(nx[0])["short"], "right": Stages.get_stage(nx[1])["short"]}
	else:
		gates[finish_seg] = {"type": 2}
	_build_sea()
	Scenery.populate(self)

func _alloc() -> void:
	for a: PackedFloat32Array in [sx1, sy1, sw1, ss1, cz1, sx2, sy2, sw2, ss2, clip, fogv]:
		a.resize(n)
	sprites.clear()
	cars.clear()
	sprites.resize(n)
	cars.resize(n)
	for i in n:
		sprites[i] = null
		cars[i] = null

func _build_sea() -> void:
	sea_l.resize(n)
	sea_r.resize(n)
	var raw_l := PackedFloat32Array()
	raw_l.resize(n)
	var raw_r := PackedFloat32Array()
	raw_r.resize(n)
	for i in n:
		var prof: String = zone_at(i)
		var is_sea: bool = prof == "coast" or prof == "bridge" or prof == "port"
		raw_l[i] = 1.0 if is_sea else 0.0
		raw_r[i] = 1.0 if prof == "bridge" else 0.0
	for i in n:
		var a: float = 0.0
		var b: float = 0.0
		var c: int = 0
		for k in range(-45, 46, 5):
			var idx: int = clampi(i + k, 0, n - 1)
			a += raw_l[idx]
			b += raw_r[idx]
			c += 1
		sea_l[i] = a / c
		sea_r[i] = b / c

func zone_at(i: int) -> String:
	var f: float = i / float(maxi(1, finish_seg))
	for z: Array in stage["zones"]:
		if f >= float(z[0]) and f < float(z[1]):
			return z[2]
	return (stage["zones"] as Array).back()[2]

func find(z: float) -> int:
	return int(fposmod(z, length) / Cfg.SEG_LEN) % n

func add_sprite(i: int, key: String, offset: float) -> void:
	var c: Dictionary = Art.CAT.get(key, {})
	if c.is_empty():
		return
	if sprites[i] == null:
		sprites[i] = []
	(sprites[i] as Array).append({"key": key, "tex": c["tex"], "ww": c["ww"], "hw": c["hw"], "em": c["em"], "off": offset})
