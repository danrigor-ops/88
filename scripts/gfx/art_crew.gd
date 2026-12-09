class_name ArtCrew
extends RefCounted
## Driver + passenger characters seen from behind in the open-top cars.
## Each crew is a unique pair; crews unlock through play for replayability.

const CREWS := [
	{"id": "locals", "name": "THE LOCALS", "driver": "ah_seng", "pass": "mak_cik", "unlock": "Starter crew"},
	{"id": "dracula", "name": "COUNT & COUNTESS", "driver": "dracula", "pass": "bride_v", "unlock": "Finish a night stage"},
	{"id": "frank", "name": "FRANKIE & BRIDE", "driver": "frank", "pass": "bride_f", "unlock": "Finish a rain stage"},
	{"id": "mummy", "name": "MUMMY & MOGGY", "driver": "mummy", "pass": "cat", "unlock": "Overtake 100 vehicles in total"},
	{"id": "wolf", "name": "WOLF & RED HOOD", "driver": "wolf", "pass": "hood", "unlock": "Finish a foggy stage"},
	{"id": "hantu", "name": "PONTIANAK & POCONG", "driver": "pontianak", "pass": "pocong", "unlock": "Finish a stage with no crashes"},
	{"id": "witch", "name": "WITCH & PUMPKIN", "driver": "witch", "pass": "pumpkin", "unlock": "Reach 180 km/h"},
	{"id": "ghost", "name": "GHOST & BONES", "driver": "ghost", "pass": "skeleton", "unlock": "Crash 10 times in total"},
	{"id": "circus", "name": "CLOWN & ROBOT", "driver": "clown", "pass": "robot", "unlock": "Set a time attack record"},
	{"id": "alien", "name": "ALIEN ABDUCTORS", "driver": "alien", "pass": "alien2", "unlock": "Complete the full journey"},
]

## Rival racers' crews (not unlockable; used only for rival cars).
const RIVAL_CREWS := [
	{"id": "rival_rocket", "name": "DATUK ROCKET", "driver": "r_rocket", "pass": "r_aide"},
	{"id": "rival_rani", "name": "RIMBA RANI", "driver": "r_rani", "pass": "r_navigator"},
	{"id": "rival_tiger", "name": "TIGER TOK", "driver": "r_tiger", "pass": "cat"},
	{"id": "rival_raja", "name": "RAJA GUNUNG", "driver": "r_raja", "pass": "r_guard"},
]

static func get_crew(id: String) -> Dictionary:
	for c: Dictionary in RIVAL_CREWS:
		if c["id"] == id:
			return c
	for c: Dictionary in CREWS:
		if c["id"] == id:
			return c
	return CREWS[0]

static func h(s: String) -> Color:
	return Color.html(s)

## Draw one occupant. R(x, y, w, h, colour) draws in car space; (cx, base) = centre x, shoulder-bottom y.
static func occupant(R: Callable, kind: String, cx: int, base: int, flap: int) -> void:
	var skin: Color = h("#e0a878")
	var cloth: Color = h("#3a5a8a")
	var y0: int = base - 11   # top of head
	match kind:
		"ah_seng":
			R.call(cx - 5, base - 3, 10, 4, h("#d8d2c0"))
			R.call(cx - 4, y0 + 1, 8, 8, skin)
			R.call(cx - 4, y0, 8, 6, h("#17171c"))
			R.call(cx - 5, y0 + 2, 1, 3, h("#17171c"))
			R.call(cx + 4, y0 + 2, 1, 3, h("#17171c"))
			R.call(cx - 4, y0 + 9, 8, 1, h("#8a6a48"))
		"mak_cik":
			R.call(cx - 5, base - 3, 10, 4, h("#e66a9a"))
			R.call(cx - 5, y0, 10, 8, h("#f08fb4"))
			R.call(cx - 4, y0 - 1, 8, 1, h("#f08fb4"))
			R.call(cx - 6, y0 + 6, 12, 5 + flap, h("#e66a9a"))
			R.call(cx - 3, y0 + 3, 6, 1, h("#fbc6d8"))
		"dracula":
			R.call(cx - 5, base - 3, 10, 4, h("#17171c"))
			R.call(cx - 7, base - 8, 3, 7, h("#7a0f1a"))       # cape collar
			R.call(cx + 4, base - 8, 3, 7, h("#7a0f1a"))
			R.call(cx - 7, base - 8, 3, 1, h("#17171c"))
			R.call(cx + 4, base - 8, 3, 1, h("#17171c"))
			R.call(cx - 4, y0 + 1, 8, 8, h("#d8d4de"))
			R.call(cx - 4, y0, 8, 7, h("#111116"))
			R.call(cx - 5, y0 + 1, 1, 4, h("#111116"))
			R.call(cx + 4, y0 + 1, 1, 4, h("#111116"))
		"bride_v":
			R.call(cx - 5, base - 3, 10, 4, h("#5a1030"))
			R.call(cx - 4, y0 + 1, 8, 8, h("#d8d4de"))
			R.call(cx - 5, y0, 10, 6, h("#2a1030"))
			R.call(cx - 5, y0 + 5, 2, 7 + flap, h("#2a1030"))
			R.call(cx + 3, y0 + 5, 2, 7 + flap, h("#2a1030"))
			R.call(cx - 3, y0 - 1, 6, 1, h("#e8e0ff"))
		"frank":
			R.call(cx - 5, base - 3, 10, 4, h("#2a2a3a"))
			R.call(cx - 5, y0, 10, 9, h("#7fb069"))
			R.call(cx - 5, y0 - 1, 10, 3, h("#111116"))
			R.call(cx - 7, y0 + 5, 2, 3, h("#9aa0aa"))          # neck bolts
			R.call(cx + 5, y0 + 5, 2, 3, h("#9aa0aa"))
			R.call(cx - 4, y0 + 4, 8, 1, h("#5f9050"))
		"bride_f":
			R.call(cx - 5, base - 3, 10, 4, h("#f4f4f8"))
			R.call(cx - 4, y0 + 1, 8, 8, h("#a8c898"))
			R.call(cx - 4, y0 - 4, 8, 6, h("#17171c"))           # tall hair
			R.call(cx - 5, y0 - 2, 2, 3, h("#17171c"))
			R.call(cx + 3, y0 - 2, 2, 3, h("#17171c"))
			R.call(cx - 1, y0 - 4, 2, 4, h("#f4f4f8"))           # white streak
		"mummy":
			R.call(cx - 5, base - 3, 10, 4, h("#e8dfc0"))
			R.call(cx - 5, y0, 10, 10, h("#efe6c8"))
			for i in 5:
				R.call(cx - 5, y0 + 1 + i * 2, 10, 1, h("#c9bf9c"))
			R.call(cx + 2, y0 + 4, 4, 1 + flap, h("#efe6c8"))   # loose bandage
		"cat":
			R.call(cx - 3, base - 6, 7, 6, h("#17171c"))
			R.call(cx - 3, base - 9, 2, 3, h("#17171c"))
			R.call(cx + 2, base - 9, 2, 3, h("#17171c"))
			R.call(cx + 4, base - 3 - flap, 2, 5, h("#17171c"))  # tail
			R.call(cx - 2, base - 7, 1, 1, h("#ffd23a"))
		"wolf":
			R.call(cx - 5, base - 3, 10, 4, h("#7a5a3a"))
			R.call(cx - 5, y0, 10, 9, h("#6b4a2f"))
			R.call(cx - 5, y0 - 3, 3, 4, h("#6b4a2f"))           # pointy ears
			R.call(cx + 2, y0 - 3, 3, 4, h("#6b4a2f"))
			R.call(cx - 4, y0 - 2, 1, 2, h("#d08a8a"))
			R.call(cx + 3, y0 - 2, 1, 2, h("#d08a8a"))
			R.call(cx - 6, y0 + 7, 12, 3, h("#8a6a48"))
		"hood":
			R.call(cx - 5, base - 3, 10, 4, h("#d02a30"))
			R.call(cx - 5, y0 - 1, 10, 10, h("#d02a30"))
			R.call(cx - 4, y0 - 2, 8, 1, h("#d02a30"))
			R.call(cx - 3, y0 + 2, 6, 1, h("#9a1c22"))
			R.call(cx - 1, y0 + 8, 2, 3, h("#e8b890"))
		"pontianak":
			R.call(cx - 5, base - 3, 10, 4, h("#f2f2ee"))
			R.call(cx - 5, y0 - 1, 10, 9, h("#0b0b0f"))
			R.call(cx - 6, y0 + 3, 12, 10 + flap, h("#0b0b0f"))   # very long hair
			R.call(cx - 2, y0 + 12, 4, 1, h("#f2f2ee"))
		"pocong":
			R.call(cx - 5, base - 3, 10, 4, h("#ecece6"))
			R.call(cx - 4, y0 - 1, 8, 10, h("#f6f6f0"))
			R.call(cx - 1, y0 - 4, 2, 3, h("#f6f6f0"))           # knot
			R.call(cx - 4, y0 + 7, 8, 1, h("#9a9a90"))
			R.call(cx - 1, y0 - 2, 2, 1, h("#9a9a90"))
		"witch":
			R.call(cx - 5, base - 3, 10, 4, h("#3a1f5a"))
			R.call(cx - 4, y0 + 1, 8, 8, h("#6fae45"))
			R.call(cx - 5, y0 + 3, 2, 8 + flap, h("#2f7a2a"))     # green hair
			R.call(cx + 3, y0 + 3, 2, 8 + flap, h("#2f7a2a"))
			R.call(cx - 7, y0, 14, 2, h("#2a1b3d"))               # brim
			R.call(cx - 3, y0 - 4, 6, 4, h("#2a1b3d"))
			R.call(cx - 1, y0 - 7, 3, 3, h("#2a1b3d"))
			R.call(cx - 3, y0 - 1, 6, 1, h("#ffd23a"))
		"r_rocket":
			R.call(cx - 5, base - 3, 10, 4, h("#f4f2ea"))
			R.call(cx - 5, base - 3, 10, 1, h("#e0b52a"))
			R.call(cx - 4, y0 + 1, 8, 8, skin)
			R.call(cx - 4, y0, 8, 4, h("#15151a"))              # slicked hair
			R.call(cx - 4, y0 + 4, 8, 2, h("#e0b52a"))          # gold shades
		"r_aide":
			R.call(cx - 5, base - 3, 10, 4, h("#f4f2ea"))
			R.call(cx - 4, y0 + 1, 8, 8, skin)
			R.call(cx - 4, y0, 8, 3, h("#2a2118"))
			R.call(cx - 4, y0 + 4, 8, 2, h("#111116"))
		"r_rani":
			R.call(cx - 5, base - 3, 10, 4, h("#2f6a3a"))
			R.call(cx - 5, base - 3, 10, 1, h("#4a8a4a"))
			R.call(cx - 4, y0 + 1, 8, 8, skin)
			R.call(cx - 5, y0, 10, 4, h("#1a1410"))              # short windswept hair
			R.call(cx + 3, y0 + 1 + flap, 3, 3, h("#1a1410"))
			R.call(cx - 4, y0 - 1, 8, 1, h("#9ad0e0"))          # goggles on forehead
		"r_navigator":
			R.call(cx - 5, base - 3, 10, 4, h("#6a7a3a"))
			R.call(cx - 4, y0 + 1, 8, 8, skin)
			R.call(cx - 4, y0, 8, 3, h("#3a2a1a"))
			R.call(cx - 5, y0 - 1, 10, 2, h("#6a7a3a"))
		"r_tiger":
			R.call(cx - 5, base - 3, 10, 4, h("#ff7a1a"))       # tiger scarf
			R.call(cx - 5, base - 2, 10, 1, h("#1a1410"))
			R.call(cx - 4, y0 + 2, 8, 7, skin)
			R.call(cx - 5, y0, 10, 3, h("#ff7a1a"))             # tiger cap
			R.call(cx - 4, y0, 2, 3, h("#1a1410"))
			R.call(cx - 3, y0 + 7, 6, 2, h("#f4f2ea"))          # white moustache
		"r_raja":
			R.call(cx - 5, base - 3, 10, 4, h("#4a5a74"))
			R.call(cx - 5, y0, 10, 9, h("#17171c"))             # black helmet
			R.call(cx - 3, y0 - 3, 6, 3, h("#c8ccd4"))          # silver crown crest
			R.call(cx - 3, y0 - 4, 1, 2, h("#c8ccd4"))
			R.call(cx + 2, y0 - 4, 1, 2, h("#c8ccd4"))
			R.call(cx - 4, y0 + 4, 8, 2, h("#2a3a6a"))          # visor
		"r_guard":
			R.call(cx - 5, base - 3, 10, 4, h("#4a5a74"))
			R.call(cx - 5, y0 + 1, 10, 8, h("#2a2a34"))
			R.call(cx - 4, y0 + 4, 8, 2, h("#7a8aa8"))
		"pumpkin":
			R.call(cx - 5, base - 3, 10, 4, h("#4a8a3a"))
			R.call(cx - 5, y0 + 1, 10, 8, h("#f08a1c"))
			R.call(cx - 3, y0, 6, 1, h("#f08a1c"))
			R.call(cx - 1, y0 + 1, 1, 8, h("#c8680e"))
			R.call(cx + 2, y0 + 1, 1, 8, h("#c8680e"))
			R.call(cx - 1, y0 - 2, 2, 2, h("#3f7a2a"))
		"ghost":
			R.call(cx - 6, base - 4, 12, 5, h("#f4f4ff"))
			R.call(cx - 5, y0 - 1, 10, 9, h("#f4f4ff"))
			R.call(cx - 4, y0 - 2, 8, 1, h("#f4f4ff"))
			R.call(cx - 5, y0 + 5, 1, 4, h("#c8c8e0"))
			R.call(cx + 4, y0 + 5, 1, 4, h("#c8c8e0"))
		"skeleton":
			R.call(cx - 4, base - 3, 8, 4, h("#d8d8d0"))
			for i in 3:
				R.call(cx - 3, base - 3 + i, 6, 1, h("#2a2a30") if i == 1 else h("#d8d8d0"))
			R.call(cx - 4, y0 + 1, 8, 8, h("#eeeeea"))
			R.call(cx - 4, y0 + 4, 8, 1, h("#c8c8c0"))
			R.call(cx, y0 + 9, 1, 3, h("#cfcfc6"))
		"clown":
			R.call(cx - 5, base - 3, 10, 4, h("#e8392f"))
			R.call(cx - 3, base - 3, 2, 4, h("#fff4e0"))
			R.call(cx - 4, y0 + 2, 8, 7, h("#f4e4d4"))
			R.call(cx - 6, y0, 12, 7, h("#ff6a1a"))             # rainbow wig
			R.call(cx - 5, y0 - 2, 10, 3, h("#39b54a"))
			R.call(cx - 3, y0 - 3, 6, 2, h("#4aa0ff"))
			R.call(cx - 7, y0 + 2, 3, 4, h("#d02a9a"))
			R.call(cx + 4, y0 + 2, 3, 4, h("#d02a9a"))
		"robot":
			R.call(cx - 5, base - 4, 10, 5, h("#9aa0aa"))
			R.call(cx - 4, base - 3, 8, 1, h("#5e646e"))
			R.call(cx - 5, y0 + 1, 10, 8, h("#c8ccd6"))
			R.call(cx - 5, y0 + 1, 10, 1, h("#e8ecf4"))
			R.call(cx, y0 - 3, 1, 4, h("#5e646e"))
			R.call(cx - 1, y0 - 4, 3, 2, h("#e8392f") if flap == 0 else h("#ffd23a"))
			R.call(cx - 6, y0 + 4, 1, 3, h("#5e646e"))
			R.call(cx + 5, y0 + 4, 1, 3, h("#5e646e"))
		"alien":
			R.call(cx - 5, base - 3, 10, 4, h("#9a4aff"))
			R.call(cx - 5, y0 - 1, 10, 10, h("#6fd07a"))
			R.call(cx - 4, y0 - 2, 8, 1, h("#6fd07a"))
			R.call(cx - 4, y0 - 5, 1, 3, h("#6fd07a"))
			R.call(cx + 3, y0 - 5, 1, 3, h("#6fd07a"))
			R.call(cx - 5, y0 - 7 + flap, 3, 2, h("#ffd23a"))
			R.call(cx + 3, y0 - 7 + flap, 3, 2, h("#ffd23a"))
		"alien2":
			R.call(cx - 5, base - 3, 10, 4, h("#ff4a9a"))
			R.call(cx - 4, y0, 8, 9, h("#8fe0e8"))
			R.call(cx - 3, y0 - 5, 1, 5, h("#8fe0e8"))
			R.call(cx + 2, y0 - 5, 1, 5, h("#8fe0e8"))
			R.call(cx - 4, y0 - 7 + flap, 3, 2, h("#ff4a9a"))
			R.call(cx + 1, y0 - 7 + flap, 3, 2, h("#ff4a9a"))
		_:
			R.call(cx - 5, base - 3, 10, 4, cloth)
			R.call(cx - 4, y0 + 1, 8, 8, skin)

## Passenger on the left, driver on the right (left-hand traffic, right-hand drive).
static func draw(R: Callable, crew_id: String, w: int, base: int, shift: int, frame: int) -> void:
	var c: Dictionary = get_crew(crew_id)
	occupant.call(R, String(c["pass"]), w / 2 - 8 + shift, base + frame, 1 - frame)
	occupant.call(R, String(c["driver"]), w / 2 + 8 + shift, base, frame)

## Small standalone portrait for the garage (both occupants on a seat).
static var _portraits: Dictionary = {}

static func portrait(crew_id: String, frame: int = 0) -> ImageTexture:
	var key: String = "%s/%d" % [crew_id, frame]
	if _portraits.has(key):
		return _portraits[key]
	var p := Pen.new(48, 30)
	var R := func(x: int, y: int, ww: int, hh: int, c: Color) -> void: p.r(x + 4, y + 10, ww, hh, c)
	R.call(-2, 11, 40, 4, h("#2a2a34"))
	draw(R, crew_id, 40, 11, 0, frame)
	R.call(-2, 11, 40, 4, h("#2a2a34"))
	R.call(-2, 11, 40, 1, h("#5a5a6a"))
	var t: ImageTexture = p.tex()
	_portraits[key] = t
	return t
