class_name RoadView
extends Node2D
## Pseudo-3D renderer: parallax background, segment road, sprites, player, weather.

var race: Race
var _pts := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
var _cols := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
var _uvs := PackedVector2Array()
var _rain := PackedVector2Array()
var rain_t: float = 0.0
var _font: Font

func _ready() -> void:
	_font = Fonts.pixel()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func set_race(r: Race) -> void:
	race = r
	_rain.clear()
	for i in 90:
		_rain.append(Vector2(randf() * Cfg.W, randf() * Cfg.H))

func _process(delta: float) -> void:
	rain_t += delta
	if race != null and race.env.wet:
		var k: float = 260.0 * (0.8 + race.env.rain * 0.6)
		for i in _rain.size():
			var p: Vector2 = _rain[i]
			p.y += k * delta
			p.x -= 40.0 * delta
			if p.y > Cfg.H:
				p = Vector2(randf() * (Cfg.W + 40.0), -randf() * 20.0)
			_rain[i] = p
	queue_redraw()

func quad(x1: float, y1: float, x2: float, y2: float, x3: float, y3: float, x4: float, y4: float, c: Color) -> void:
	_pts[0] = Vector2(x1, y1)
	_pts[1] = Vector2(x2, y2)
	_pts[2] = Vector2(x3, y3)
	_pts[3] = Vector2(x4, y4)
	_cols.fill(c)
	draw_primitive(_pts, _cols, _uvs)

func _tile(tex: Texture2D, off: float, y: float, mod: Color) -> void:
	var w: float = tex.get_width()
	var x: float = -fposmod(off, w)
	draw_texture(tex, Vector2(roundf(x), y), mod)
	draw_texture(tex, Vector2(roundf(x) + w, y), mod)

func _background(r: Race) -> void:
	var e: Env = r.env
	var hz: float = Cfg.HORIZON
	draw_texture(e.sky_tex, Vector2.ZERO)
	# sun / moon with halo
	var sx: float = e.sun_pos.x + r.bg2 * 0.4
	sx = fposmod(sx + 120.0, 600.0) - 120.0
	var sc: Color = e.sun_col
	if e.time != "night":
		draw_circle(Vector2(sx, e.sun_pos.y), e.sun_r * 2.3, Color(sc.r, sc.g, sc.b, 0.16))
		draw_circle(Vector2(sx, e.sun_pos.y), e.sun_r * 1.6, Color(sc.r, sc.g, sc.b, 0.28))
	draw_circle(Vector2(sx, e.sun_pos.y), e.sun_r, sc)
	if e.moon:
		draw_circle(Vector2(sx + 3, e.sun_pos.y - 2), e.sun_r - 1, Color(0.06, 0.09, 0.24, 0.9))
	if e.cloud_alpha > 0.0:
		_tile(e.cloud_tex, r.bg2 + r.clock * 3.0, 4.0, Color(1, 1, 1, e.cloud_alpha))
	_tile(e.far_tex, r.bg2 * e.far_speed, hz - e.far_h + 1.0, e.tint)
	var sea: float = r.sea_amt
	if sea > 0.02 and e.sea_left:
		var a: float = minf(1.0, sea * 1.3)
		draw_rect(Rect2(0, hz - 7, Cfg.W, 8), Color(0.11, 0.53, 0.79) * e.tint * Color(1, 1, 1, a))
		draw_rect(Rect2(0, hz - 5, Cfg.W, 4), Color(0.16, 0.66, 0.88) * e.tint * Color(1, 1, 1, a))
		draw_rect(Rect2(0, hz - 7, Cfg.W, 1), Color(0.5, 0.86, 0.96) * e.tint * Color(1, 1, 1, a))
		var fr: int = int(r.clock * 2.5)
		for i in 18:
			var xx: int = (i * 53 + fr * 29 * ((i & 1) + 1)) % (Cfg.W - 6)
			draw_rect(Rect2(xx, hz - 6 + ((i * 3 + fr) % 5), 3 + (i & 3), 1), Color(0.91, 0.98, 1.0, a * (0.4 if e.time == "night" else 1.0)))
	var mid_a: float = 1.0 - sea * 0.88
	_tile(e.mid_tex, r.bg1 * e.mid_speed, hz - e.mid_h + 1.0, Color(e.tint.r, e.tint.g, e.tint.b, mid_a))

func _draw() -> void:
	if race == null:
		return
	var r: Race = race
	var road: RoadModel = r.road
	var e: Env = r.env
	var n_seg: int = road.n
	var sl: float = Cfg.SEG_LEN
	var base_i: int = road.find(r.pos)
	var base_pct: float = fposmod(r.pos, sl) / sl
	var ps: int = road.find(r.pos + Cfg.PLAYER_Z)
	var p_pct: float = fposmod(r.pos + Cfg.PLAYER_Z, sl) / sl
	var player_y: float = lerpf(road.y1[ps], road.y2[ps], p_pct)
	r.sea_amt = lerpf(road.sea_l[base_i], road.sea_l[(base_i + 1) % n_seg], base_pct)
	var shake_off := Vector2.ZERO
	if r.shake > 0.0:
		var k: float = minf(1.0, r.shake * 3.0)
		shake_off = Vector2(roundf((randf() - 0.5) * 8.0 * k), roundf((randf() - 0.5) * 6.0 * k))
	draw_set_transform(shake_off, 0.0, Vector2.ONE)
	_background(r)
	draw_rect(Rect2(0, Cfg.HORIZON, Cfg.W, Cfg.H - Cfg.HORIZON), e.grass_a)
	var max_y: float = Cfg.H
	var x: float = 0.0
	var dx: float = -(road.curve[base_i] * base_pct)
	var cam_x0: float = r.player_x * Cfg.ROAD_W * Cfg.CAM_FOLLOW
	var cam_y: float = player_y + Cfg.CAM_H
	var hw2: float = Cfg.W / 2.0
	var hh2: float = Cfg.H / 2.0
	var wet: bool = e.wet
	for n in Cfg.DRAW_DIST:
		var i: int = (base_i + n) % n_seg
		var cam_z: float = r.pos - (road.length if i < base_i else 0.0)
		road.clip[i] = max_y
		var q: float = n / float(Cfg.DRAW_DIST)
		road.fogv[i] = maxf(0.0, 1.0 - exp(-q * q * e.fog_k)) * e.haze_amt
		var z1: float = i * sl - cam_z
		var z2: float = z1 + sl
		road.cz1[i] = z1
		var s1: float = Cfg.CAM_DEPTH / maxf(z1, 0.0001)
		var s2: float = Cfg.CAM_DEPTH / maxf(z2, 0.0001)
		var a1: float = roundf(hw2 + s1 * (x - cam_x0) * hw2)
		var a2: float = roundf(hw2 + s2 * (x + dx - cam_x0) * hw2)
		var b1: float = roundf(Cfg.HORIZON - s1 * (road.y1[i] - cam_y) * hh2)
		var b2: float = roundf(Cfg.HORIZON - s2 * (road.y2[i] - cam_y) * hh2)
		var w1: float = roundf(s1 * Cfg.ROAD_W * hw2)
		var w2: float = roundf(s2 * Cfg.ROAD_W * hw2)
		road.sx1[i] = a1
		road.sy1[i] = b1
		road.sw1[i] = w1
		road.ss1[i] = s1
		road.sx2[i] = a2
		road.sy2[i] = b2
		road.sw2[i] = w2
		x += dx
		dx += road.curve[i]
		if z1 <= Cfg.CAM_DEPTH or b2 >= b1 or b2 >= max_y:
			continue
		var alt: bool = ((i / Cfg.RUMBLE) % 2) == 1
		var bq: float = b1 + 1.0
		draw_rect(Rect2(0, b2, Cfg.W, b1 - b2 + 1.0), e.grass_b if alt else e.grass_a)
		var sl_amt: float = road.sea_l[i]
		if sl_amt > 0.05 and e.sea_left:
			var f: float = 1.0 + (1.0 - sl_amt) * 14.0
			var so: float = 1.9 * f
			var se: float = 2.8 * f
			if e.theme == "bridge":
				so = 1.35 * f
				se = 1.35 * f
			if e.theme == "port":
				so = 2.4 * f
				se = 3.0 * f
			var sand: Color = e.sand_b if alt else e.sand_a
			if se > so:
				quad(a1 - w1 * se, bq, a1 - w1 * so, bq, a2 - w2 * so, b2, a2 - w2 * se, b2, sand)
			quad(0, bq, a1 - w1 * se, bq, a2 - w2 * se, b2, 0, b2, e.sea_b if alt else e.sea_a)
			if not alt and e.theme != "bridge":
				quad(a1 - w1 * (se + 0.3 * f), bq, a1 - w1 * se, bq, a2 - w2 * se, b2, a2 - w2 * (se + 0.3 * f), b2, Color(0.85, 0.97, 1.0) * e.tint)
		var sr_amt: float = road.sea_r[i]
		if e.sea_both and sr_amt > 0.05:
			var f2: float = 1.0 + (1.0 - sr_amt) * 14.0
			var se2: float = 1.35 * f2
			quad(a1 + w1 * se2, bq, Cfg.W, bq, Cfg.W, b2, a2 + w2 * se2, b2, e.sea_b if alt else e.sea_a)
		var rc: Color = e.rumble_a if alt else e.rumble_b
		var r1: float = w1 / 10.0
		var r2: float = w2 / 10.0
		quad(a1 - w1 - r1, bq, a1 - w1, bq, a2 - w2, b2, a2 - w2 - r2, b2, rc)
		quad(a1 + w1 + r1, bq, a1 + w1, bq, a2 + w2, b2, a2 + w2 + r2, b2, rc)
		quad(a1 - w1, bq, a1 + w1, bq, a2 + w2, b2, a2 - w2, b2, e.road_a if alt else e.road_b)
		if wet and not alt:
			quad(a1 - w1 * 0.5, bq, a1 + w1 * 0.5, bq, a2 + w2 * 0.5, b2, a2 - w2 * 0.5, b2, Color(0.7, 0.8, 1.0, 0.07))
		var e1: float = w1 * 0.035
		var e2: float = w2 * 0.035
		quad(a1 - w1 * 0.92 - e1, bq, a1 - w1 * 0.92 + e1, bq, a2 - w2 * 0.92 + e2, b2, a2 - w2 * 0.92 - e2, b2, e.lane)
		quad(a1 + w1 * 0.92 - e1, bq, a1 + w1 * 0.92 + e1, bq, a2 + w2 * 0.92 + e2, b2, a2 + w2 * 0.92 - e2, b2, e.lane)
		if alt:
			var c1: float = w1 * 0.025
			var c2: float = w2 * 0.025
			quad(a1 - c1, bq, a1 + c1, bq, a2 + c2, b2, a2 - c2, b2, e.lane)
		var fg: float = road.fogv[i]
		if fg > 0.03:
			draw_rect(Rect2(0, b2, Cfg.W, b1 - b2 + 1.0), Color(e.haze.r, e.haze.g, e.haze.b, fg))
		max_y = b1
	# ---- sprites and traffic, far to near
	var night_k: float = minf(1.0, e.night * 1.2)
	for n in range(Cfg.DRAW_DIST - 1, -1, -1):
		var i: int = (base_i + n) % n_seg
		if road.cz1[i] <= Cfg.CAM_DEPTH:
			continue
		var a1: float = road.sx1[i]
		var b1: float = road.sy1[i]
		var w1: float = road.sw1[i]
		var clip_y: float = road.clip[i]
		var fg: float = road.fogv[i]
		var lst: Variant = road.sprites[i]
		if lst != null:
			for sp: Dictionary in (lst as Array):
				var tex: Texture2D = sp["tex"]
				var dw: float = w1 * float(sp["ww"])
				var dh: float = dw * tex.get_height() / tex.get_width()
				if dw < 2.0 or dw > 1100.0:
					continue
				var em: float = float(sp["em"])
				var c: Color = e.tint if em <= 0.0 else e.tint.lerp(Color.WHITE, em * night_k)
				c.a = 1.0 - fg * 0.4
				_blit(tex, a1 + float(sp["off"]) * w1 - dw / 2.0, b1 - dh, dw, dh, clip_y, c)
		var cl: Variant = road.cars[i]
		if cl != null:
			for car: Traffic.Car in (cl as Array):
				var pc: float = fposmod(car.z, sl) / sl
				var wi: float = lerpf(w1, road.sw2[i], pc)
				var xi: float = lerpf(a1, road.sx2[i], pc)
				var yi: float = lerpf(b1, road.sy2[i], pc)
				var tex2: Texture2D = car.tex_f if car.oncoming else car.tex_r
				var dw2: float = car.ww * wi * tex2.get_width() / car.body_w
				var dh2: float = dw2 * tex2.get_height() / tex2.get_width()
				if dw2 < 2.0 or dw2 > 1100.0:
					continue
				var c2: Color = e.tint.lerp(Color.WHITE, 0.55 * night_k)
				c2.a = 1.0 - fg * 0.4
				_blit(tex2, xi + car.offset * wi - dw2 / 2.0, yi - dh2, dw2, dh2, clip_y, c2)
				if e.night > 0.3 and dw2 > 6.0:
					_car_lights(car, xi + car.offset * wi, yi - dh2 * 0.45, dw2, clip_y)
		if r.rival != null and road.find(r.rival.z) == i:
			var rv: Rival = r.rival
			var rcar: Dictionary = Cars.get_car(String(rv.def["car"]))
			var rset: Array = Art.player_set(String(rv.def["car"]), String(rv.def["crew"]), String(rv.def["color"]))
			var rl: int = int(roundf(rv.lean * 1.0))
			var rtex: Texture2D = ((rset[2 + rl] as Array)[1 if rv.braking else 0] as Array)[int(rv.z / 380.0) & 1]
			var rpc: float = fposmod(rv.z, sl) / sl
			var rwi: float = lerpf(w1, road.sw2[i], rpc)
			var rxi: float = lerpf(a1, road.sx2[i], rpc)
			var ryi: float = lerpf(b1, road.sy2[i], rpc)
			var rdw: float = 0.5 * rwi * rtex.get_width() / float(ArtCars.body_w(String(rcar["type"])))
			var rdh: float = rdw * rtex.get_height() / rtex.get_width()
			if rdw >= 2.0 and rdw < 1100.0:
				var rc: Color = e.tint.lerp(Color.WHITE, 0.55 * night_k)
				rc.a = 1.0 - fg * 0.4
				_blit(rtex, rxi + rv.x * rwi - rdw / 2.0, ryi - rdh, rdw, rdh, clip_y, rc)
		var gs: Vector3 = r.ghost_at()
		if gs.z > 0.0 and road.find(gs.x) == i and r.state == "playing":
			var gset: Array = Art.player_set(r.car["id"], r.crew_id, r.paint)
			var gtex: Texture2D = ((gset[2] as Array)[0] as Array)[0]
			var gdw: float = 0.5 * w1 * gtex.get_width() / 40.0
			var gdh: float = gdw * gtex.get_height() / gtex.get_width()
			if gdw >= 2.0 and gdw < 1100.0:
				var gc: Color = Color(0.55, 0.85, 1.0, 0.5)
				_blit(gtex, a1 + gs.y * w1 - gdw / 2.0, b1 - gdh, gdw, gdh, clip_y, gc)
		if road.gates.has(i):
			_gate(road.gates[i] as Dictionary, a1, b1, w1, clip_y, e)
	_player(r)
	_night_overlay(r)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_weather(r)

func _blit(tex: Texture2D, dx: float, dy: float, dw: float, dh: float, clip_y: float, mod: Color) -> void:
	var ch: float = maxf(0.0, dy + dh - clip_y) if clip_y > 0.0 else 0.0
	if ch >= dh:
		return
	var th: float = tex.get_height()
	var sh: float = th - th * ch / dh
	draw_texture_rect_region(tex, Rect2(roundf(dx), roundf(dy), roundf(dw), maxf(1.0, roundf(dh - ch))), Rect2(0, 0, tex.get_width(), sh), mod)

func _car_lights(car: Traffic.Car, cx: float, cy: float, dw: float, clip_y: float) -> void:
	var col: Color = Color(1, 0.95, 0.7, 0.35) if car.oncoming else Color(1, 0.15, 0.1, 0.4)
	var sp: float = dw * 0.32
	var rad: float = maxf(2.0, dw * 0.12)
	draw_circle(Vector2(cx - sp, cy), rad, col)
	draw_circle(Vector2(cx + sp, cy), rad, col)

func _gate(g: Dictionary, a1: float, b1: float, w1: float, clip_y: float, e: Env) -> void:
	if w1 < 4.0:
		return
	var t: int = g["type"]
	var top: float = b1 - w1 * 0.95
	var bh: float = w1 * 0.3
	var left: float = a1 - w1 * 1.22
	var tint: Color = e.tint if e.night < 0.9 else e.tint.lerp(Color.WHITE, 0.6)
	draw_rect(Rect2(left, top, w1 * 0.07, b1 - top), Color(0.85, 0.83, 0.78) * tint)
	draw_rect(Rect2(a1 + w1 * 1.15, top, w1 * 0.07, b1 - top), Color(0.85, 0.83, 0.78) * tint)
	var fs: int = maxi(3, int(w1 * 0.14))
	if t == 2:      # finish: chequered
		var cw: float = maxf(2.0, w1 * 0.1)
		var cols: int = ceili(w1 * 2.44 / cw)
		for ci in cols:
			for cj in 3:
				draw_rect(Rect2(left + ci * cw, top + cj * bh / 3.0, cw + 1, bh / 3.0 + 1), (Color(0.07, 0.07, 0.07) if (ci + cj) % 2 == 0 else Color.WHITE) * tint)
		if w1 > 18.0:
			draw_rect(Rect2(a1 - w1 * 0.6, top + bh * 0.2, w1 * 1.2, bh * 0.6), Color.WHITE * tint)
			_str("FINISH", a1, top + bh * 0.5 + fs * 0.4, fs, Color(0.85, 0.15, 0.18))
	elif t == 1:    # checkpoint
		draw_rect(Rect2(left, top, w1 * 2.44, bh), Color(1, 0.81, 0.23) * tint)
		draw_rect(Rect2(left, top, w1 * 2.44, bh * 0.14), Color(0.85, 0.15, 0.18) * tint)
		draw_rect(Rect2(left, top + bh * 0.86, w1 * 2.44, bh * 0.14), Color(0.85, 0.15, 0.18) * tint)
		if w1 > 18.0:
			_str("CHECKPOINT", a1, top + bh * 0.5 + fs * 0.4, fs, Color(0.29, 0.11, 0))
	else:           # junction signs (3 = advance warning, 4 = final fork gate)
		draw_rect(Rect2(left, top, w1 * 2.44, bh), Color(0.05, 0.35, 0.65) * tint)
		draw_rect(Rect2(left, top, w1 * 2.44, bh * 0.1), Color.WHITE * tint)
		draw_rect(Rect2(a1 - w1 * 0.02, top, w1 * 0.04, bh), Color.WHITE * tint)
		if w1 > 18.0:
			var fs2: int = maxi(3, int(w1 * 0.1))
			_str("< " + String(g["left"]), a1 - w1 * 0.6, top + bh * 0.5 + fs2 * 0.4, fs2, Color(1, 0.89, 0.4))
			_str(String(g["right"]) + " >", a1 + w1 * 0.6, top + bh * 0.5 + fs2 * 0.4, fs2, Color(1, 0.89, 0.4))

func _str(s: String, cx: float, base_y: float, size: int, c: Color) -> void:
	var w: float = _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(_font, Vector2(roundf(cx - w / 2.0), roundf(base_y)), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

func _player(r: Race) -> void:
	var sc: float = 3.0
	var cx: float = roundf(Cfg.W / 2.0 + r.player_x * (1.0 - Cfg.CAM_FOLLOW) * (Cfg.ROAD_W / Cfg.CAM_H) * (Cfg.W / 2.0))
	var road_y: float = roundf(Cfg.HORIZON + Cfg.H / 2.0)
	var cy: float = roundf(road_y + 5.0 + r.bounce)
	r.car_sx = cx
	r.car_sy = road_y + 5.0
	var lean0: int = 0 if absf(r.steer) < 0.22 else (1 if absf(r.steer) < 0.7 else 2)
	var lean: int = int(signf(r.steer)) * lean0
	var set: Array = Art.player_set(r.car["id"], r.crew_id, r.paint)
	var tex: Texture2D = ((set[lean + 2] as Array)[1 if (r.braking or r.state == "over") else 0] as Array)[int(r.wheel_ph / 380.0) & 1]
	var nt: Color = r.env.tint
	if r.env.night > 0.3:
		nt = nt.lerp(Color.WHITE, 0.55 * minf(1.0, r.env.night * 1.2))
	draw_rect(Rect2(cx - 62, road_y + 1, 124, 6), Color(0, 0, 0, 0.38))
	draw_rect(Rect2(cx - 54, road_y + 7, 108, 2), Color(0, 0, 0, 0.25))
	var wob: float = roundf(sin(r.clock * 60.0) * 2.0) if r.crash_t > 0.0 else 0.0
	var w: float = tex.get_width() * sc
	var hgt: float = tex.get_height() * sc
	draw_texture_rect(tex, Rect2(cx - w / 2.0 + wob, cy - hgt + 1.0, w, hgt), false, nt)
	if r.braking or r.state == "over":
		draw_circle(Vector2(cx - 40, cy - 52), 7.0, Color(1, 0.15, 0.1, 0.22))
		draw_circle(Vector2(cx + 40, cy - 52), 7.0, Color(1, 0.15, 0.1, 0.22))
	var f: Fx = r.fx
	for i in Fx.N:
		if f.life[i] <= 0.0:
			continue
		var k: int = f.kind[i]
		var t: float = f.life[i] / f.maxlife[i]
		var c: Color
		match k:
			0:
				c = Color(0.85, 0.72, 0.47, t * 0.8)
			1:
				c = Color(0.93, 0.93, 0.96, t * 0.8)
			2:
				c = Color(1, 0.82, 0.23, 1.0)
			5:
				c = Color(0.85, 0.9, 1.0, t * 0.55)
			_:
				c = Color(1, 0.54, 0.24, 1.0)
		var s: float = float(f.size[i]) * ((1.6 - t * 0.6) if (k == 0 or k == 1 or k == 5) else 1.0)
		draw_rect(Rect2(roundf(f.x[i]), roundf(f.y[i]), s, s), c)

func _night_overlay(r: Race) -> void:
	var e: Env = r.env
	if e.night < 0.5:
		return
	# headlight pool on the road ahead of the player
	var cx: float = r.car_sx
	var y0: float = r.car_sy - 40.0
	var beam: Color = Color(1.0, 0.95, 0.7, 0.13)
	var pts := PackedVector2Array([Vector2(cx - 40, y0), Vector2(cx + 40, y0), Vector2(cx + 14, Cfg.HORIZON + 34), Vector2(cx - 14, Cfg.HORIZON + 34)])
	draw_colored_polygon(pts, beam)
	var pts2 := PackedVector2Array([Vector2(cx - 24, y0), Vector2(cx + 24, y0), Vector2(cx + 8, Cfg.HORIZON + 50), Vector2(cx - 8, Cfg.HORIZON + 50)])
	draw_colored_polygon(pts2, Color(1.0, 0.95, 0.7, 0.10))

func _weather(r: Race) -> void:
	var e: Env = r.env
	if e.fog_amt > 0.0:
		# drifting mist banks across the lower half of the screen
		var hz: Color = Color(e.haze.r, e.haze.g, e.haze.b)
		for b in 6:
			var yy: float = Cfg.HORIZON - 14.0 + b * 22.0
			var drift: float = sin(rain_t * (0.25 + b * 0.07) + b * 1.7) * 60.0
			var a: float = (0.10 + e.fog_amt * 0.22) * (1.0 - b * 0.08)
			for k in 3:
				var xx: float = -80.0 + k * 220.0 + drift
				draw_rect(Rect2(xx, yy, 260.0, 14.0 + b * 3.0), Color(hz.r, hz.g, hz.b, a * 0.6))
		draw_rect(Rect2(0, 0, Cfg.W, Cfg.H), Color(hz.r, hz.g, hz.b, 0.10 + e.fog_amt * 0.18))
	if e.wet and _rain.size() > 0:
		var pts := PackedVector2Array()
		var len: float = 5.0 + e.rain * 4.0
		for p: Vector2 in _rain:
			pts.append(p)
			pts.append(p + Vector2(-1.0, len))
		draw_multiline(pts, Color(0.8, 0.88, 1.0, 0.45), 1.0)
		# splashes where drops hit the road surface
		for j in 24:
			var sx: float = fposmod(float(j) * 61.7 + rain_t * 90.0 * (1.0 + float(j % 3)), Cfg.W)
			var sy: float = Cfg.HORIZON + 26.0 + fposmod(float(j) * 37.3 + floorf(rain_t * 6.0 + j) * 23.1, Cfg.H - Cfg.HORIZON - 30.0)
			var sa: float = 0.5 - fposmod(rain_t * 6.0 + j, 1.0) * 0.5
			draw_rect(Rect2(sx - 2, sy, 4, 1), Color(0.85, 0.92, 1.0, sa * e.rain))
			draw_rect(Rect2(sx - 1, sy - 1, 2, 1), Color(0.85, 0.92, 1.0, sa * e.rain))
		draw_rect(Rect2(0, 0, Cfg.W, Cfg.H), Color(0.05, 0.08, 0.15, 0.10 * e.rain))
	if r.lightning > 0.0:
		draw_rect(Rect2(0, 0, Cfg.W, Cfg.H), Color(0.9, 0.93, 1.0, minf(0.5, r.lightning * 1.6)))
	if r.flash > 0.0:
		draw_rect(Rect2(0, 0, Cfg.W, Cfg.H), Color(1, 1, 1, minf(0.5, r.flash * 2.5)))
