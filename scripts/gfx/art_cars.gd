class_name ArtCars
extends RefCounted
## Rear/front view vehicle sprites for traffic and the six player cars.

const PAD := 4
const DIMS := {
	"sedan": [40, 26], "taxi": [40, 28], "van": [40, 32], "bus": [52, 44], "lorry": [48, 42], "moto": [16, 26],
	"p_sedan": [40, 28], "p_hatch": [36, 27], "p_coupe": [42, 25], "p_jeep": [42, 33], "p_mpv": [40, 32], "p_wedge": [44, 23],
}

static func h(s: String) -> Color:
	return Color.html(s)

static func body_w(type: String) -> int:
	return (DIMS[type] as Array)[0]

const TOP := 10   # extra headroom for open-top occupants and hats
const BELT := {"p_sedan": 13, "p_hatch": 12, "p_coupe": 11, "p_jeep": 8, "p_mpv": 11, "p_wedge": 10}

static func make(type: String, front: bool, col: Color, lean: int = 0, brake: bool = false, frame: int = 0, band: Color = Color.WHITE, crew: String = "") -> Pen:
	var d: Array = DIMS[type]
	var w: int = d[0]
	var ht: int = d[1]
	var top: int = TOP if type.begins_with("p_") else 0
	var p := Pen.new(w + PAD * 2, ht + 2 + top)
	var dk: Color = U.shade(col, 0.7)
	var lt: Color = U.shade(col, 1.2)
	var glass: Color = h("#243f63")
	var glass_hi: Color = h("#7ab4e2")
	var sh: int = lean
	var R := func(x: int, y: int, ww: int, hh: int, c: Color) -> void: p.r(x + PAD, y + top, ww, hh, c)
	var lamp := func(x: int, y: int, ww: int, hh: int) -> void:
		if front:
			R.call(x - 1, y - 1, ww + 2, hh + 2, Color(1, 0.96, 0.75, 0.25))
			R.call(x, y, ww, hh, h("#fff6c0"))
			R.call(x, y, ww, 1, Color.WHITE)
		elif brake:
			R.call(x - 1, y - 1, ww + 2, hh + 2, Color(1, 0.35, 0.35, 0.4))
			R.call(x, y, ww, hh, h("#ff3030"))
			R.call(x + 1, y, ww - 2, 1, h("#ffb0a0"))
		else:
			R.call(x, y, ww, hh, h("#9a1520"))
			R.call(x, y, ww, 1, h("#c8323a"))
	var wheel := func(x: int, y: int, ww: int, hh: int) -> void:
		R.call(x, y, ww, hh, h("#14141b"))
		R.call(x + 1, y, ww - 2, 1, h("#3a3a46"))
		if frame == 1:
			R.call(x + 1, y + 2, ww - 2, 1, h("#2c2c36"))
		else:
			R.call(x + 1, y + 3, ww - 2, 1, h("#2c2c36"))
	var flank := func(y0: int, y1: int, stripe: Color) -> void:
		if lean == 0:
			return
		var side: int = 1 if lean < 0 else -1
		var n: int = absi(lean) * 2
		var bx: int = (w - 2) if side > 0 else (2 - n)
		R.call(bx, y0, n, y1 - y0, dk)
		R.call(bx, y0, n, 1, col)
		R.call(bx, y0 + 5, n, 1, stripe)
	var plate := func(y: int) -> void:
		R.call(w / 2 - 5, y, 10, 4, h("#f4f4f0"))
		R.call(w / 2 - 4, y + 1, 8, 1, h("#222222"))
		R.call(w / 2 - 4, y + 3, 8, 1, h("#999999"))
	R.call(2, ht - 2, w - 4, 2, Color(0, 0, 0, 0.33))
	match type:
		"sedan", "taxi", "p_sedan":
			var is_p: bool = type == "p_sedan"
			wheel.call(3, ht - 8, 6, 7)
			wheel.call(w - 9, ht - 8, 6, 7)
			flank.call(12, 23, h("#ffd23a"))
			R.call(2, 13, w - 4, 11, col)
			R.call(2, 13, w - 4, 1, lt)
			R.call(2, 22, w - 4, 1, dk)
			if is_p:
				R.call(2, 18, w - 4, 1, h("#ffd23a"))
				R.call(2, 19, w - 4, 1, h("#fff4d6"))
				R.call(4, 11, w - 8, 2, dk)
				R.call(6, 10, w - 12, 1, h("#2a2a30"))
			for r in 11:
				var inset: int = roundi(7.0 - r * 0.45)
				R.call(inset + 5 + roundi(sh * (1.0 - r / 14.0)), 2 + r, w - 2 * (inset + 5), 1, col)
			for r in 7:
				var inset2: int = roundi(5.5 - r * 0.35)
				R.call(inset2 + 7 + roundi(sh * (1.0 - r / 14.0)), 4 + r, w - 2 * (inset2 + 7), 1, glass)
			R.call(13 + sh, 5, 5, 1, glass_hi)
			R.call(14 + sh, 6, 3, 1, glass_hi)
			R.call(w - 16 + sh, 8, 2, 1, glass_hi)
			R.call(w / 2 - 1 + sh, 4, 2, 7, col)
			if type == "taxi":
				R.call(13, 12, w - 26, 1, h("#d9262f"))
				R.call(16 + sh, 0, 8, 3, h("#ffd23a"))
				R.call(17 + sh, 1, 6, 1, h("#7a4a00"))
				R.call(2, 19, w - 4, 2, h("#d9262f"))
			R.call(1, 20, w - 2, 3, h("#2b2b33"))
			R.call(1, 20, w - 2, 1, h("#c8ccd6"))
			R.call(1, 23, w - 2, 1, h("#14141b"))
			lamp.call(3, 14, 7, 4)
			lamp.call(w - 10, 14, 7, 4)
			if front:
				R.call(12, 14, w - 24, 5, h("#14141b"))
				R.call(13, 15, w - 26, 1, h("#9aa0aa"))
				R.call(13, 17, w - 26, 1, h("#9aa0aa"))
			plate.call(18)
		"p_hatch":
			wheel.call(3, ht - 8, 6, 7)
			wheel.call(w - 9, ht - 8, 6, 7)
			flank.call(11, 22, h("#ffffff"))
			R.call(2, 12, w - 4, 11, col)
			R.call(2, 12, w - 4, 1, lt)
			for r in 12:
				var inset: int = roundi(5.0 - r * 0.25)
				R.call(inset + 4 + roundi(sh * (1.0 - r / 14.0)), 1 + r, w - 2 * (inset + 4), 1, col)
			for r in 9:
				R.call(7 + roundi(sh * (1.0 - r / 14.0)) + (1 if r < 2 else 0), 3 + r, w - 14 - (2 if r < 2 else 0), 1, glass)
			R.call(10 + sh, 4, 6, 1, glass_hi)
			R.call(w / 2 + sh, 3, 1, 9, h("#14141b"))
			R.call(2, 19, w - 4, 1, h("#fff4d6"))
			R.call(1, 20, w - 2, 3, h("#2b2b33"))
			R.call(1, 20, w - 2, 1, h("#c8ccd6"))
			lamp.call(2, 13, 6, 5)
			lamp.call(w - 8, 13, 6, 5)
			plate.call(17)
		"p_coupe":
			wheel.call(2, ht - 8, 7, 7)
			wheel.call(w - 9, ht - 8, 7, 7)
			flank.call(10, 21, h("#ffffff"))
			R.call(1, 11, w - 2, 11, col)
			R.call(1, 11, w - 2, 1, lt)
			for r in 8:
				var inset: int = roundi(10.0 - r * 0.9)
				R.call(inset + 5 + roundi(sh * (1.0 - r / 12.0)), 3 + r, w - 2 * (inset + 5), 1, col)
			for r in 5:
				var inset2: int = roundi(9.0 - r * 0.9)
				R.call(inset2 + 7 + roundi(sh * (1.0 - r / 12.0)), 5 + r, w - 2 * (inset2 + 7), 1, glass)
			R.call(12 + sh, 6, 6, 1, glass_hi)
			R.call(w / 2 - 2, 11, 4, 9, h("#f4f4f0"))   # racing stripe
			R.call(0, 8, w, 2, dk)                        # wing
			R.call(2, 9, w - 4, 1, h("#2a2a30"))
			R.call(4, 10, 2, 3, h("#2a2a30"))
			R.call(w - 6, 10, 2, 3, h("#2a2a30"))
			R.call(0, 19, w, 3, h("#2b2b33"))
			lamp.call(3, 13, 14, 3)
			lamp.call(w - 17, 13, 14, 3)
			R.call(8, 20, 4, 2, h("#555555"))
			R.call(w - 12, 20, 4, 2, h("#555555"))
			plate.call(16)
		"p_jeep":
			wheel.call(1, ht - 11, 8, 10)
			wheel.call(w - 9, ht - 11, 8, 10)
			flank.call(10, 26, h("#ffd23a"))
			R.call(3, 8, w - 6, 20, col)
			R.call(3, 8, w - 6, 2, lt)
			R.call(3, 25, w - 6, 2, dk)
			R.call(5, 2, w - 10, 7, col)   # cab roof
			R.call(7 + sh, 3, w - 14, 4, glass)
			R.call(8 + sh, 3, 5, 1, glass_hi)
			R.call(w / 2 - 6, 12, 12, 12, h("#14141b"))   # spare tyre
			R.call(w / 2 - 4, 14, 8, 8, h("#2c2c36"))
			R.call(w / 2 - 2, 16, 4, 4, h("#9aa0aa"))
			R.call(2, 26, w - 4, 3, h("#2b2b33"))
			R.call(1, 4, 2, 24, h("#2a2a30"))
			R.call(w - 3, 4, 2, 24, h("#2a2a30"))
			lamp.call(4, 11, 5, 5)
			lamp.call(w - 9, 11, 5, 5)
		"p_mpv":
			wheel.call(3, ht - 8, 6, 7)
			wheel.call(w - 9, ht - 8, 6, 7)
			flank.call(6, 25, h("#e0b52a"))
			R.call(2, 3, w - 4, 24, col)
			R.call(2, 3, w - 4, 2, lt)
			R.call(2, 16, w - 4, 2, h("#e0b52a"))
			R.call(6 + sh, 6, w - 12, 9, glass)
			R.call(8 + sh, 7, 5, 1, glass_hi)
			R.call(w / 2 - 1 + sh, 6, 2, 9, col)
			R.call(1, 25, w - 2, 3, h("#2b2b33"))
			R.call(1, 25, w - 2, 1, h("#c8ccd6"))
			lamp.call(3, 19, 6, 4)
			lamp.call(w - 9, 19, 6, 4)
			plate.call(21)
		"p_wedge":
			wheel.call(1, ht - 8, 8, 8)
			wheel.call(w - 9, ht - 8, 8, 8)
			flank.call(10, 20, h("#ffd23a"))
			R.call(0, 10, w, 11, col)
			R.call(0, 10, w, 1, lt)
			for r in 7:
				var inset: int = roundi(10.0 - r * 1.1)
				R.call(inset + 6 + roundi(sh * (1.0 - r / 10.0)), 3 + r, w - 2 * (inset + 6), 1, col)
			for r in 4:
				var inset2: int = roundi(8.0 - r * 1.1)
				R.call(inset2 + 9 + roundi(sh * (1.0 - r / 10.0)), 5 + r, w - 2 * (inset2 + 9), 1, glass)
			R.call(0, 6, w, 2, h("#f4f4f0"))       # tall wing
			R.call(2, 8, 2, 4, h("#2a2a30"))
			R.call(w - 4, 8, 2, 4, h("#2a2a30"))
			R.call(0, 16, w, 2, h("#f4f4f0"))
			R.call(0, 18, w, 3, h("#14141b"))
			lamp.call(2, 12, 12, 3)
			lamp.call(w - 14, 12, 12, 3)
			R.call(w / 2 - 8, 18, 4, 3, h("#888888"))
			R.call(w / 2 + 4, 18, 4, 3, h("#888888"))
			plate.call(13)
		"van":
			wheel.call(3, ht - 8, 6, 7)
			wheel.call(w - 9, ht - 8, 6, 7)
			R.call(2, 2, w - 4, 26, col)
			R.call(2, 2, w - 4, 2, lt)
			R.call(2, 26, w - 4, 1, dk)
			R.call(2, 17, w - 4, 3, h("#d9262f") if col == h("#f4f4f0") else h("#fff4d6"))
			if front:
				R.call(5, 5, w - 10, 11, glass)
				R.call(7, 6, 6, 1, glass_hi)
				R.call(w / 2 - 1, 5, 2, 11, col)
			else:
				R.call(8, 6, w - 16, 9, glass)
				R.call(10, 7, 5, 1, glass_hi)
				R.call(w / 2 - 1, 6, 2, 9, dk)
				R.call(w / 2, 6, 1, 20, dk)
			R.call(1, 25, w - 2, 3, h("#2b2b33"))
			R.call(1, 25, w - 2, 1, h("#c8ccd6"))
			lamp.call(3, 20, 6, 4)
			lamp.call(w - 9, 20, 6, 4)
			R.call(w / 2 - 5, 22, 10, 3, h("#f4f4f0"))
			R.call(w / 2 - 4, 23, 8, 1, h("#222222"))
		"bus":
			wheel.call(4, ht - 9, 7, 8)
			wheel.call(w - 11, ht - 9, 7, 8)
			R.call(1, 2, w - 2, 36, col)
			R.call(1, 2, w - 2, 2, Color.WHITE)
			R.call(1, 22, w - 2, 5, band)
			R.call(1, 36, w - 2, 1, dk)
			R.call(6, 0, 14, 3, h("#cfd3d8"))
			R.call(24, 0, 14, 3, h("#cfd3d8"))
			if front:
				R.call(5, 6, w - 10, 14, glass)
				R.call(7, 7, 9, 1, glass_hi)
				R.call(w / 2 - 1, 6, 2, 14, col)
				R.call(12, 3, w - 24, 3, h("#222222"))
				R.call(14, 4, w - 28, 1, h("#ffb02e"))
			else:
				for i in 4:
					R.call(5 + i * 11, 6, 9, 10, glass)
				R.call(5, 6, w - 10, 1, h("#14141b"))
				R.call(9, 18, w - 18, 3, dk)
				R.call(w / 2 - 6, 28, 12, 4, h("#f4f4f0"))
				R.call(w / 2 - 5, 29, 10, 1, h("#222222"))
			R.call(0, 37, w, 4, h("#2b2b33"))
			R.call(0, 37, w, 1, h("#c8ccd6"))
			lamp.call(3, 24, 7, 4)
			lamp.call(w - 10, 24, 7, 4)
		"lorry":
			wheel.call(3, ht - 9, 7, 8)
			wheel.call(w - 10, ht - 9, 7, 8)
			wheel.call(12, ht - 9, 5, 8)
			wheel.call(w - 17, ht - 9, 5, 8)
			if front:
				R.call(4, 3, w - 8, 14, h("#cfa14a"))
				R.call(4, 3, w - 8, 1, h("#e9c47a"))
				R.call(5, 14, w - 10, 24, col)
				R.call(5, 14, w - 10, 1, lt)
				R.call(9, 17, w - 18, 11, glass)
				R.call(11, 18, 8, 1, glass_hi)
				R.call(w / 2 - 1, 17, 2, 11, col)
				R.call(8, 30, w - 16, 5, h("#14141b"))
				R.call(9, 31, w - 18, 1, h("#9aa0aa"))
				lamp.call(5, 30, 5, 4)
				lamp.call(w - 10, 30, 5, 4)
				R.call(2, 37, w - 4, 3, h("#2b2b33"))
				R.call(w / 2 - 5, 33, 10, 3, h("#f4f4f0"))
			else:
				R.call(3, 2, w - 6, 32, h("#3a63b8") if col == h("#2f8f6a") else h("#7a5a34"))
				R.call(3, 2, w - 6, 2, Color(1, 1, 1, 0.19))
				for i in 6:
					R.call(5 + i * 7, 4, 1, 28, Color(0, 0, 0, 0.25))
				R.call(3, 30, w - 6, 3, Color(0, 0, 0, 0.3))
				R.call(2, 33, w - 4, 3, h("#2b2b33"))
				R.call(2, 33, w - 4, 1, h("#c8ccd6"))
				lamp.call(4, 34, 6, 3)
				lamp.call(w - 10, 34, 6, 3)
				R.call(w / 2 - 5, 34, 10, 3, h("#f4f4f0"))
				R.call(w / 2 - 4, 35, 8, 1, h("#222222"))
		"moto":
			R.call(5, 15, 6, 10, h("#14141b"))
			R.call(6, 15, 4, 1, h("#3a3a46"))
			if frame == 1:
				R.call(6, 19, 4, 1, h("#2c2c36"))
			else:
				R.call(6, 21, 4, 1, h("#2c2c36"))
			R.call(3, 10, 10, 8, col)
			R.call(3, 10, 10, 1, lt)
			R.call(5, 5, 6, 6, h("#2a2a30"))
			R.call(4, 6, 8, 5, h("#f4f4f0") if col == h("#3a5ad6") else h("#2a2a30"))
			R.call(5, 0, 6, 6, h("#d9262f") if col == h("#3a5ad6") else h("#ffd23a"))
			R.call(5, 1, 6, 1, Color.WHITE)
			if front:
				R.call(6, 9, 4, 3, h("#fff6c0"))
				R.call(5, 18, 6, 1, h("#666666"))
			else:
				R.call(6, 18, 4, 2, h("#ff3030") if brake else h("#9a1520"))
				R.call(5, 21, 6, 3, h("#f4f4f0"))
	if type.begins_with("p_"):
		_open_top(p, R, type, w, col, lean, frame, crew)
	return p

## Turn a closed body into a convertible: cut the cabin away and seat the crew.
static func _open_top(p: Pen, R: Callable, type: String, w: int, col: Color, sh: int, frame: int, crew: String) -> void:
	var belt: int = BELT[type]
	var dk: Color = U.shade(col, 0.7)
	var lt: Color = U.shade(col, 1.2)
	p.img.fill_rect(Rect2i(0, 0, p.img.get_width(), belt + TOP), Color(0, 0, 0, 0))
	if type == "p_mpv":
		R.call(2, belt - 1, w - 4, 2, col)
	# windscreen frame seen above the seats
	R.call(6 + sh, belt - 6, w - 12, 5, h("#243f63"))
	R.call(8 + sh, belt - 5, 6, 1, h("#7ab4e2"))
	R.call(6 + sh, belt - 7, w - 12, 1, h("#2a2a30"))
	R.call(6 + sh, belt - 6, 1, 5, h("#2a2a30"))
	R.call(w - 7 + sh, belt - 6, 1, 5, h("#2a2a30"))
	if type == "p_jeep":
		R.call(4, belt - 14, 2, 14, h("#2a2a30"))      # roll bar
		R.call(w - 6, belt - 14, 2, 14, h("#2a2a30"))
		R.call(4, belt - 14, w - 8, 2, h("#2a2a30"))
	# rear deck and seat backs
	R.call(2, belt - 2, w - 4, 3, col)
	R.call(2, belt - 2, w - 4, 1, lt)
	R.call(w / 2 - 14 + sh, belt - 4, 11, 3, dk)
	R.call(w / 2 + 3 + sh, belt - 4, 11, 3, dk)
	if crew != "":
		ArtCrew.draw(R, crew, w, belt - 1, sh, frame)
