class_name Art
extends RefCounted
## Sprite catalog + background layer generation. Everything is generated at load time.

# key -> {tex, ww (world width in road half-widths), hw (collision half width, 0 = decoration), em (emissive at night 0..1)}
static var CAT: Dictionary = {}
static var VEH: Dictionary = {}          # traffic vehicle textures: "sedan0_r", ...
static var PLAYER: Dictionary = {}       # car_id -> Array[lean(5)][brake(2)][frame(2)]
static var built: bool = false

static func add(key: String, p: Pen, ww: float, hw: float = 0.0, em: float = 0.0) -> void:
	CAT[key] = {"tex": p.tex(), "ww": ww, "hw": hw, "em": em}

static func build() -> void:
	if built:
		return
	built = true
	add("palmA", ArtScenery.palm(0), 1.25, 0.1)
	add("palmB", ArtScenery.palm(1), 1.1, 0.1)
	add("bush", ArtScenery.bushy(false), 0.8)
	add("flower", ArtScenery.bushy(true), 0.8)
	add("banana", ArtScenery.banana(), 0.9)
	add("house1", ArtScenery.house(1), 2.3, 0.9, 0.7)
	add("house2", ArtScenery.house(2), 2.2, 0.9, 0.7)
	add("house3", ArtScenery.house(3), 2.1, 0.9, 0.7)
	add("shop1", ArtScenery.shophouse(1), 2.2, 0.9, 0.7)
	add("shop2", ArtScenery.shophouse(2), 2.2, 0.9, 0.7)
	add("shop3", ArtScenery.shophouse(3), 2.2, 0.9, 0.7)
	add("kopi", ArtScenery.kopi(), 2.1, 0.9, 0.8)
	add("warung", ArtScenery.warung(), 1.9, 0.8, 0.6)
	add("petrol", ArtScenery.petrol(), 3.2, 1.2, 0.8)
	add("signSpeed", ArtScenery.sign_speed(), 0.5, 0.06)
	add("bill1", ArtScenery.billboard(1), 2.2, 0.5, 0.6)
	add("bill2", ArtScenery.billboard(2), 2.2, 0.5, 0.6)
	add("boat", ArtScenery.boat(), 1.2)
	add("pineA", ArtScenery.pine(true), 1.1, 0.1)
	add("pineB", ArtScenery.pine(false), 0.85, 0.08)
	add("fern", ArtScenery.fern(), 0.7)
	add("tea", ArtScenery.tea(), 1.7)
	add("chalet", ArtScenery.chalet(), 2.3, 0.9, 0.7)
	add("stall", ArtScenery.stall(), 1.5, 0.6, 0.6)
	add("lamp", ArtScenery.lamp(), 0.36, 0.05, 1.0)
	for i in 3:
		add("tower%d" % i, ArtScenery.tower(i), 2.6, 1.0, 0.85)
		add("shopc%d" % i, ArtScenery.shop_city(i), 2.3, 0.9, 0.9)
	for i in 5:
		add("cont%d" % i, ArtScenery.container(i), 2.0, 0.8)
	add("crane", ArtScenery.crane(), 4.0, 0.0, 0.3)
	add("guard", ArtScenery.guard(), 0.9, 0.12)
	add("pylon", ArtScenery.pylon(), 0.6, 0.12, 0.5)
	add("jtreeA", ArtScenery.jtree(0), 1.8, 0.15)
	add("jtreeB", ArtScenery.jtree(1), 1.6, 0.15)
	add("bigleaf", ArtScenery.bigleaf(), 0.9)
	add("hut", ArtScenery.hut(), 2.0, 0.8, 0.6)
	add("rockA", ArtScenery.rock(0), 1.1, 0.35)
	add("rockB", ArtScenery.rock(1), 0.8, 0.3)
	add("cliff", ArtScenery.cliff(), 2.4, 1.0)
	add("medianA", ArtScenery.median(0), 0.5, 0.14)
	add("medianB", ArtScenery.median(1), 0.5, 0.14)
	_build_traffic()

static func _build_traffic() -> void:
	var cols: Array = ["#2e6bd6", "#f2f0e6", "#2a2f38", "#e0b52a", "#1f9a6b", "#9aa0aa"]
	for i in 6:
		_veh("sedan%d" % i, "sedan", Color.html(cols[i]))
	_veh("taxi", "taxi", Color.html("#f2f0e0"))
	for i in 2:
		_veh("van%d" % i, "van", Color.html(["#f4f4f0", "#2e6bd6"][i]))
		_veh("bus%d" % i, "bus", Color.html(["#e9e2c0", "#f4f4f0"][i]), Color.html(["#d9262f", "#2e6bd6"][i]))
		_veh("lorry%d" % i, "lorry", Color.html(["#2f8f6a", "#c7782b"][i]))
		_veh("moto%d" % i, "moto", Color.html(["#3a5ad6", "#ff7a2a"][i]))

static func _veh(key: String, type: String, col: Color, band: Color = Color.WHITE) -> void:
	VEH[key + "_r"] = ArtCars.make(type, false, col, 0, false, 0, band).tex()
	VEH[key + "_f"] = ArtCars.make(type, true, col, 0, false, 0, band).tex()

static func player_set(car_id: String, crew_id: String = "locals", paint: String = "") -> Array:
	var ck: String = car_id + "/" + crew_id + "/" + paint
	if PLAYER.has(ck):
		return PLAYER[ck]
	var c: Dictionary = Cars.get_car(car_id)
	var out: Array = []
	for l in range(-2, 3):
		var a: Array = []
		for b in 2:
			var f: Array = []
			for fr in 2:
				f.append(ArtCars.make(c["type"], false, Color.html(paint if paint != "" else String(c["color"])), l, b == 1, fr, Color.WHITE, crew_id).tex())
			a.append(f)
		out.append(a)
	PLAYER[ck] = out
	return out

## One-off sign sprite (e.g. "MELAKA" / "24 KM")
static func make_sign(key: String, a: String, b: String) -> void:
	add(key, ArtScenery.sign_board(a, b), 1.0, 0.1)

# ---------------- backgrounds ----------------

static func sky_texture(stops: Array, stars: int = 0) -> ImageTexture:
	var hz: int = Cfg.HORIZON + 2
	var img := Image.create(Cfg.W, hz, false, Image.FORMAT_RGBA8)
	var y: int = 0
	while y < hz:
		var t: float = minf(1.0, y / float(Cfg.HORIZON))
		var a: Array = stops[0]
		var b: Array = stops[1]
		for i in stops.size() - 1:
			if t >= float((stops[i] as Array)[0]):
				a = stops[i]
				b = stops[i + 1]
		var u: float = clampf((t - float(a[0])) / maxf(0.0001, float(b[0]) - float(a[0])), 0.0, 1.0)
		var q: float = roundf(u * 7.0) / 7.0
		var c: Color = (a[1] as Color).lerp(b[1] as Color, q)
		img.fill_rect(Rect2i(0, y, Cfg.W, 3), c)
		y += 3
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in stars:
		var sx: int = rng.randi_range(0, Cfg.W - 1)
		var sy: int = rng.randi_range(0, int(Cfg.HORIZON * 0.7))
		img.set_pixel(sx, sy, Color(1, 1, 0.9, rng.randf_range(0.5, 1.0)))
		if rng.randf() < 0.15:
			img.set_pixel(mini(Cfg.W - 1, sx + 1), sy, Color(1, 1, 0.9, 0.5))
	return ImageTexture.create_from_image(img)

static func cloud_layer(tint: Color) -> ImageTexture:
	var p := Pen.new(960, 90)
	var spots: Array = [[60, 22, 1.4], [190, 50, 1.0], [300, 16, 1.1], [430, 40, 1.6], [560, 24, 1.0], [690, 56, 1.2], [800, 14, 1.3], [900, 44, 1.0]]
	for s: Array in spots:
		for k in [-1, 0, 1]:
			var ox: int = int(s[0]) + k * 960
			var cy: int = int(s[1])
			var sc: float = float(s[2])
			p.circle(ox - int(12 * sc), cy + int(4 * sc), int(7 * sc), tint)
			p.circle(ox, cy, int(10 * sc), tint)
			p.circle(ox + int(14 * sc), cy + int(3 * sc), int(8 * sc), tint)
			p.circle(ox + int(26 * sc), cy + int(6 * sc), int(5 * sc), tint)
			p.r(ox - int(20 * sc), cy + int(9 * sc), int(52 * sc), int(2 * sc), U.shade(tint, 0.82))
	return p.tex()

static func ridge(hh: int, amp: float, seed_v: float, col: Color, hi: Color, lo: Color, trees: int = 0, jag: bool = false) -> ImageTexture:
	var p := Pen.new(960, hh + 2)
	for x in 960:
		var t: float = x / 960.0 * TAU
		var v: float = amp * (0.55 + 0.25 * sin(t * 2.0 + seed_v) + 0.14 * sin(t * 5.0 + seed_v * 2.0) + 0.07 * sin(t * 13.0 + seed_v * 3.0))
		if jag:
			v += amp * 0.12 * absf(sin(t * 31.0 + seed_v))
		var ht: int = maxi(4, roundi(v / 2.0) * 2)
		p.r(x, hh - ht, 1, ht, col)
		p.r(x, hh - ht, 1, 2, hi)
		p.r(x, hh - roundi(ht * 0.35), 1, roundi(ht * 0.35), lo)
	if trees > 0:
		var rng := RandomNumberGenerator.new()
		rng.seed = int(seed_v * 100)
		for i in trees:
			var x: int = rng.randi_range(0, 959)
			p.r(x, 2, 1, 6, Color.html("#1c6b36"))
			p.r(x - 3, 0, 7, 2, Color.html("#1c6b36"))
			p.r(x - 2, 2, 5, 1, Color.html("#1c6b36"))
	return p.tex()

static func skyline(hh: int, seed_v: int, col: Color, win: Color, density: float = 1.0) -> ImageTexture:
	var p := Pen.new(960, hh)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var x: int = 0
	while x < 960:
		var w: int = rng.randi_range(10, 26)
		var ht: int = rng.randi_range(int(hh * 0.25), int(hh * 0.95))
		var c: Color = col.lerp(Color(0.1, 0.1, 0.2), rng.randf() * 0.3)
		p.r(x, hh - ht, w, ht, c)
		p.r(x, hh - ht, w, 1, U.shade(c, 1.4))
		if rng.randf() < 0.25 * density:
			p.r(x + w / 2, hh - ht - 6, 1, 6, c)
		for yy in range(hh - ht + 3, hh - 2, 4):
			for xx in range(x + 2, x + w - 2, 4):
				if rng.randf() < 0.45:
					p.r(xx, yy, 2, 2, win)
		x += w + rng.randi_range(0, 3)
	return p.tex()

static func peak(hh: int, col: Color, hi: Color) -> ImageTexture:
	## Jagged granite massif (Kinabalu-like), tiled over 960px with one dominant summit.
	var p := Pen.new(960, hh)
	for x in 960:
		var t: float = x / 960.0
		var d: float = absf(t - 0.5)
		var base: float = hh * (0.95 - d * 1.4)
		var spikes: float = absf(sin(x * 0.21)) * 8.0 + absf(sin(x * 0.53)) * 4.0
		var ht: int = clampi(roundi(base + spikes * (1.0 - d * 1.6)), 8, hh)
		p.r(x, hh - ht, 1, ht, col)
		p.r(x, hh - ht, 1, 2, hi)
		if (x / 6) % 3 == 0:
			p.r(x, hh - ht + 6, 1, ht / 2, U.shade(col, 0.82))
	return p.tex()
