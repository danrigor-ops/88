class_name ArtScenery
extends RefCounted
## Procedural roadside sprites (all original). Each returns a Pen whose image is the sprite.

static func h(s: String) -> Color:
	return Color.html(s)

static func palm(variant: int) -> Pen:
	var p := Pen.new(72, 118)
	var dir: int = -1 if variant == 1 else 1
	var tx: int = 34
	var ty: int = 0
	for j in 84:
		var t: float = j / 84.0
		var x: int = 34 + roundi(sin(t * 2.3) * 7.0 * dir)
		var y: int = 117 - j
		var wd: int = maxi(3, roundi(6.0 - t * 3.0))
		p.r(x - (wd >> 1), y, wd, 1, h("#7d4c22") if ((j >> 2) & 1) == 1 else h("#a2662f"))
		p.r(x - (wd >> 1), y, 1, 1, h("#c88a4a"))
		p.r(x + (wd >> 1), y, 1, 1, h("#5b3516"))
		tx = x
		ty = y
	p.r(30, 114, 9, 3, h("#7d4c22"))
	var fronds: Array = [[-175, 30], [-150, 34], [-120, 30], [-90, 18], [-60, 30], [-30, 34], [-5, 30], [-205, 26], [25, 24]]
	for f: Array in fronds:
		var a: float = deg_to_rad(float(f[0]))
		var ln: float = float(f[1])
		var t: float = 0.0
		while t <= 1.0:
			var x: int = roundi(tx + cos(a) * ln * t)
			var y: int = roundi(ty + sin(a) * ln * t * 0.6 + t * t * 20.0)
			p.r(x, y, 3, 2, h("#1b6f2d"))
			p.r(x, y - 1, 2, 1, h("#54c63d"))
			if int(t * 40.0) % 2 == 0:
				p.r(x, y + 2, 1, 3, h("#1b6f2d"))
				p.r(x + 2, y + 1, 1, 3, h("#2f9a35"))
			t += 0.025
	p.r(tx - 3, ty + 1, 4, 4, h("#5a3a1a"))
	p.r(tx + 1, ty + 2, 4, 4, h("#6b4521"))
	p.r(tx - 1, ty + 4, 4, 3, h("#4a2e14"))
	return p

static func bushy(flowers: bool) -> Pen:
	var p := Pen.new(44, 24)
	for b: Array in [[4, 10, 14, 12], [12, 4, 18, 18], [24, 8, 16, 14], [0, 15, 44, 9]]:
		p.r(b[0] + 1, b[1], b[2] - 2, b[3], h("#2c8a2f"))
		p.r(b[0], b[1] + 2, b[2], b[3] - 4, h("#2c8a2f"))
	for i in 26:
		p.r(2 + (i * 7) % 38, 4 + (i * 5) % 16, 3, 2, h("#4cc13a") if i % 3 != 0 else h("#7bdc4f"))
	p.r(0, 21, 44, 3, h("#1f6b2a"))
	if flowers:
		for i in 9:
			var a: int = 4 + (i * 11) % 36
			var b: int = 5 + (i * 7) % 14
			p.r(a, b, 3, 3, h("#ff3b6b") if i % 2 == 1 else h("#ffd23a"))
			p.px(a + 1, b + 1, Color.WHITE)
	return p

static func banana() -> Pen:
	var p := Pen.new(52, 64)
	p.r(24, 30, 4, 34, h("#6b8f2a"))
	p.r(23, 52, 6, 12, h("#4f7a22"))
	for k in 7:
		var dir: int = 1 if k % 2 == 1 else -1
		var y0: int = 30 - (k >> 1) * 5
		for t in 22:
			var x: int = 26 + dir * t
			var y: int = y0 - roundi(sin(t / 22.0 * 2.4) * 10.0) + ((t - 14) * 1.2 if t > 14 else 0)
			p.r(x, y, 2, 4 - (2 if t > 16 else 0), h("#46b53a") if t % 5 != 0 else h("#2f8c2c"))
			p.r(x, y, 2, 1, h("#8ee45a"))
	p.r(23, 36, 7, 5, h("#c2d64a"))
	p.r(24, 41, 5, 4, h("#a9c23b"))
	return p

static func house(kind: int) -> Pen:
	var p := Pen.new(104, 84)
	var wall: Color = h("#52b8c9") if kind == 2 else (h("#e9d9a6") if kind == 3 else h("#a8703a"))
	var wall2: Color = h("#3b95a6") if kind == 2 else (h("#c9b784") if kind == 3 else h("#845226"))
	for i in 6:
		p.r(12 + i * 15, 56, 4, 24, h("#5b3a1c"))
		p.r(12 + i * 15, 56, 1, 24, h("#7a5128"))
	p.r(8, 78, 88, 2, Color(0, 0, 0, 0.19))
	p.r(8, 52, 88, 5, h("#6e4521"))
	p.r(10, 36, 84, 17, wall)
	for i in range(0, 84, 4):
		p.r(10 + i, 36, 1, 17, wall2)
	p.r(10, 36, 84, 2, wall2)
	p.r(46, 38, 12, 15, h("#3a2210"))
	p.r(48, 40, 8, 13, h("#5b3a1c"))
	for wx in [18, 74]:
		p.r(wx, 40, 12, 9, h("#2b1a0c"))
		p.r(wx + 1, 41, 5, 7, h("#f6d88a"))
		p.r(wx + 7, 41, 4, 7, h("#f6d88a"))
		p.r(wx - 2, 40, 2, 9, wall2)
		p.r(wx + 12, 40, 2, 9, wall2)
	for i in 6:
		p.r(60 + i * 3, 52 + i * 5 - 2, 14 - i * 2, 2, h("#7a5128"))
	if kind == 2:
		for r in 20:
			var inset: int = roundi(r * 0.55)
			p.r(2 + inset, 34 - r, 100 - inset * 2, 1, h("#aeb7c0") if r % 2 == 1 else h("#8e99a4"))
		p.r(36, 14, 32, 2, h("#d9e0e6"))
	else:
		for r in 26:
			var inset: int = roundi(r * 0.9)
			p.r(1 + inset, 35 - r, 102 - inset * 2, 1, h("#8a6a2c") if r % 3 != 0 else h("#6d5120"))
			if r % 4 == 0:
				for k in 20:
					p.px(2 + inset + k * 5 + (r % 8), 35 - r, h("#b99443"))
		p.r(46, 8, 12, 2, h("#4a3516"))
	p.r(2, 34, 100, 3, h("#7c8791") if kind == 2 else h("#5a4318"))
	return p

static func shophouse(n: int) -> Pen:
	var p := Pen.new(96, 92)
	var walls: Array = [[h("#f2d27a"), h("#d9b454")], [h("#f1a9b6"), h("#d98799")], [h("#8fd0d9"), h("#69b3be")]][n - 1]
	var shut: Color = h("#b6382c") if n == 3 else h("#2d7a4a")
	p.r(4, 30, 88, 62, walls[0])
	p.r(4, 30, 88, 3, walls[1])
	p.r(4, 58, 88, 2, walls[1])
	for r in 14:
		var inset: int = roundi(r * 1.1)
		p.r(1 + inset, 30 - r, 94 - inset * 2, 1, h("#b8452c") if r % 2 == 1 else h("#d65a35"))
	p.r(18, 14, 60, 2, h("#8e2f1b"))
	for wx in [12, 40, 68]:
		p.r(wx, 36, 16, 20, h("#2a2a38"))
		p.r(wx + 2, 38, 12, 16, h("#e9e2b8"))
		p.r(wx - 3, 36, 4, 20, shut)
		p.r(wx + 15, 36, 4, 20, shut)
		p.r(wx - 2, 55, 20, 2, walls[1])
		p.r(wx + 7, 38, 1, 16, h("#2a2a38"))
	p.r(4, 62, 88, 30, walls[1])
	for wx in [8, 36, 64]:
		p.r(wx, 68, 22, 24, h("#241a12"))
		p.r(wx + 2, 64, 18, 6, h("#241a12"))
		p.r(wx + 3, 74, 16, 18, h("#6b4a2a"))
		p.r(wx + 8, 78, 6, 14, h("#c9a46a"))
	p.r(30, 60, 36, 5, h("#ffcf3a"))
	p.r(30, 60, 36, 1, h("#fff4d6"))
	return p

static func kopi() -> Pen:
	var p := Pen.new(92, 64)
	p.r(6, 14, 80, 46, h("#e8d9b0"))
	p.r(6, 14, 80, 3, h("#c7b078"))
	for r in 10:
		p.r(2 + r, 14 - r, 88 - r * 2, 1, h("#9c3b2a") if r % 2 == 1 else h("#b94a33"))
	p.r(14, 22, 64, 14, h("#c0262d"))
	p.r(14, 22, 64, 1, h("#fff4d6"))
	p.r(14, 35, 64, 1, h("#fff4d6"))
	p.text_c("KOPITIAM", 46, 27, h("#fff4d6"))
	p.r(12, 40, 26, 20, h("#2a1a10"))
	p.r(54, 40, 26, 20, h("#2a1a10"))
	p.r(14, 42, 22, 18, h("#f0c46a"))
	p.r(56, 42, 22, 18, h("#f0c46a"))
	for tx in [10, 48, 70]:
		p.r(tx, 54, 12, 2, h("#f4f1ea"))
		p.r(tx + 5, 56, 2, 6, h("#555555"))
	return p

static func warung() -> Pen:
	var p := Pen.new(84, 60)
	p.r(8, 20, 4, 38, h("#6b4a2a"))
	p.r(72, 20, 4, 38, h("#6b4a2a"))
	p.r(10, 36, 64, 22, h("#d9b678"))
	for r in 14:
		var inset: int = roundi(r * 0.5)
		p.r(2 + inset, 22 - r, 80 - inset * 2, 1, h("#9aa4ad") if r % 2 == 1 else h("#7f8a94"))
	for i in 10:
		p.r(4 + i * 8, 22, 8, 7, h("#ff4d5e") if i % 2 == 1 else h("#fff4d6"))
	p.r(22, 6, 40, 9, h("#2b6b3a"))
	p.text_c("WARUNG", 42, 8, h("#fff4d6"))
	p.r(14, 38, 56, 3, h("#8a5a2e"))
	var gc: Array = ["#ffcf3a", "#ff7a3a", "#7ad04a", "#f4f1ea", "#ff4d5e", "#5ab8e8"]
	for i in 6:
		p.r(16 + i * 9, 32, 6, 6, h(gc[i]))
	for i in 5:
		p.r(18 + i * 11, 22, 1, 8, h("#333333"))
		p.r(16 + i * 11, 30, 5, 5, h("#e9b52c") if i % 2 == 1 else h("#e3552b"))
	p.r(18, 44, 18, 14, h("#a8703a"))
	p.r(46, 44, 18, 14, h("#a8703a"))
	return p

static func petrol() -> Pen:
	var p := Pen.new(132, 82)
	p.r(4, 16, 124, 10, h("#f4f1ea"))
	for i in 12:
		p.r(4 + i * 10, 16, 5, 10, h("#d9262f"))
	p.r(4, 26, 124, 3, h("#7a1d1d"))
	p.r(14, 29, 6, 46, h("#d9d4c6"))
	p.r(112, 29, 6, 46, h("#d9d4c6"))
	for px in [38, 76]:
		p.r(px, 48, 14, 26, h("#e8392f"))
		p.r(px + 2, 51, 10, 7, h("#222222"))
		p.r(px + 3, 52, 8, 4, h("#9fe8a8"))
		p.r(px, 72, 14, 3, h("#444444"))
	p.r(100, 40, 28, 34, h("#efe6c6"))
	p.r(104, 50, 20, 14, h("#2a3a5a"))
	p.r(106, 52, 7, 10, h("#8fc6ea"))
	p.r(115, 52, 7, 10, h("#8fc6ea"))
	p.r(2, 2, 36, 12, h("#17406b"))
	p.text_c("SERI", 20, 6, h("#ffe27a"))
	p.r(0, 78, 132, 4, h("#8a8a92"))
	return p

static func sign_board(a: String, b: String) -> Pen:
	var p := Pen.new(58, 56)
	p.r(12, 28, 3, 28, h("#8e949c"))
	p.r(43, 28, 3, 28, h("#8e949c"))
	p.r(2, 2, 54, 30, h("#f4f1ea"))
	p.r(4, 4, 50, 26, h("#0e5aa8"))
	p.text_c(a, 29, 9, Color.WHITE)
	p.text_c(b, 29, 19, h("#ffe27a"))
	return p

static func sign_speed() -> Pen:
	var p := Pen.new(30, 56)
	p.r(13, 24, 3, 32, h("#8e949c"))
	p.circle(15, 13, 12, h("#d9262f"))
	p.circle(15, 13, 8, Color.WHITE)
	p.text_c("80", 15, 10, h("#111111"))
	return p

static func billboard(n: int) -> Pen:
	var p := Pen.new(110, 78)
	p.r(22, 44, 5, 34, h("#6b6f76"))
	p.r(83, 44, 5, 34, h("#6b6f76"))
	p.r(6, 4, 98, 42, h("#2b2b33"))
	if n == 1:
		p.r(9, 7, 92, 36, h("#ff9d1c"))
		p.r(9, 7, 92, 3, h("#ffd27a"))
		p.text_c("KOPI GAJAH", 55, 14, h("#4a1d00"))
		p.r(40, 26, 30, 12, h("#fff4d6"))
		p.r(42, 28, 26, 8, h("#6b3a1c"))
		p.r(70, 28, 6, 6, h("#fff4d6"))
	else:
		p.r(9, 7, 92, 36, h("#1fa6c8"))
		p.r(9, 7, 92, 3, h("#8be3f2"))
		p.text_c("SELAMAT", 55, 13, Color.WHITE)
		p.text_c("JALAN!", 55, 26, h("#ffe27a"))
	return p

static func boat() -> Pen:
	var p := Pen.new(60, 34)
	p.r(29, 2, 2, 20, h("#5b3a1c"))
	for i in 14:
		p.r(31, 4 + i, 1 + (i >> 1), 1, h("#fff4d6"))
	p.r(6, 22, 48, 6, h("#d9262f"))
	p.r(2, 20, 8, 4, h("#d9262f"))
	p.r(54, 20, 4, 3, h("#d9262f"))
	p.r(8, 28, 44, 2, h("#1d6e8a"))
	p.r(8, 22, 44, 1, h("#fff4d6"))
	return p

# ---------------- new sprites for later stages ----------------

static func pine(big: bool) -> Pen:
	var w: int = 48 if big else 36
	var ht: int = 110 if big else 84
	var p := Pen.new(w, ht)
	var cx: int = w / 2
	p.r(cx - 2, ht - 18, 5, 18, h("#5b3a1c"))
	p.r(cx - 2, ht - 18, 1, 18, h("#7a5128"))
	var tiers: int = 6 if big else 5
	for t in tiers:
		var y0: int = 4 + t * ((ht - 24) / tiers)
		var half: int = 6 + t * (w / 2 - 6) / tiers
		for r in (ht - 24) / tiers + 6:
			var hw: int = mini(half, 2 + r * half / ((ht - 24) / tiers + 6))
			p.r(cx - hw, y0 + r, hw * 2 + 1, 1, h("#1f6b3a") if (r + t) % 3 != 0 else h("#2a8a48"))
			p.px(cx - hw, y0 + r, h("#16502b"))
			p.px(cx + hw, y0 + r, h("#16502b"))
	return p

static func fern() -> Pen:
	var p := Pen.new(36, 24)
	for k in 7:
		var dir: int = 1 if k % 2 == 1 else -1
		for t in 14:
			var x: int = 18 + dir * (t + k)
			var y: int = 20 - roundi(sin(t / 14.0 * 2.2) * (8 + k)) + (t / 3)
			p.r(x, y, 2, 2, h("#3fa84a") if t % 3 != 0 else h("#2a7f38"))
	p.r(16, 18, 4, 6, h("#2a7f38"))
	return p

static func tea() -> Pen:
	var p := Pen.new(64, 22)
	for r in 6:
		var y: int = 2 + r * 3
		var inset: int = 3 - r / 2
		p.r(inset, y, 64 - inset * 2, 3, h("#3fae3a") if r % 2 == 0 else h("#2f8f2f"))
		p.r(inset, y, 64 - inset * 2, 1, h("#8be05a"))
	return p

static func chalet() -> Pen:
	var p := Pen.new(100, 80)
	p.r(10, 38, 80, 40, h("#f1e7cf"))
	for i in range(10, 90, 8):
		p.r(i, 38, 1, 40, h("#d9c9a4"))
	p.r(10, 54, 80, 3, h("#7a4a24"))
	for r in 30:
		var half: int = 54 - r
		p.r(50 - half, 38 - r, half * 2, 1, h("#9c3b2a") if r % 4 != 0 else h("#7a2a1e"))
	for wx in [18, 66]:
		p.r(wx, 44, 14, 14, h("#7a4a24"))
		p.r(wx + 2, 46, 10, 10, h("#9bd6f0"))
		p.r(wx + 6, 46, 1, 10, h("#7a4a24"))
	p.r(42, 56, 16, 22, h("#5b3a1c"))
	p.r(44, 58, 12, 20, h("#8a5a2e"))
	p.r(70, 8, 8, 18, h("#a8a0a0"))
	return p

static func stall() -> Pen:
	var p := Pen.new(60, 48)
	p.r(6, 18, 3, 28, h("#6b4a2a"))
	p.r(51, 18, 3, 28, h("#6b4a2a"))
	for i in 8:
		p.r(2 + i * 7, 12, 7, 8, h("#e8392f") if i % 2 == 1 else h("#fff4d6"))
	p.r(8, 34, 44, 4, h("#8a5a2e"))
	for i in 6:
		p.r(10 + i * 7, 28, 5, 6, h("#e8392f"))
		p.px(11 + i * 7, 29, h("#ffd2d2"))
	p.text_c("STROBERI", 30, 3, h("#e8392f"))
	return p

static func lamp() -> Pen:
	var p := Pen.new(30, 96)
	p.r(13, 14, 3, 82, h("#7d838c"))
	p.r(13, 14, 1, 82, h("#a3a9b2"))
	p.r(6, 10, 20, 3, h("#7d838c"))
	p.r(4, 12, 8, 4, h("#fff2b0"))
	p.r(5, 13, 6, 2, Color.WHITE)
	return p

static func tower(n: int) -> Pen:
	var w: int = 60
	var ht: int = 150 + n * 20
	var p := Pen.new(w, ht)
	var col: Color = [h("#3b4a6b"), h("#4a3b6b"), h("#2f5a6b")][n % 3]
	p.r(4, 0, w - 8, ht, col)
	p.r(4, 0, 3, ht, U.shade(col, 1.25))
	p.r(w - 7, 0, 3, ht, U.shade(col, 0.7))
	p.r(20, -0 + 0, 20, 4, U.shade(col, 0.8))
	for y in range(8, ht - 10, 8):
		for x in range(10, w - 12, 8):
			var on: bool = ((x * 7 + y * 13 + n * 5) % 5) < 3
			p.r(x, y, 5, 4, h("#ffe9a0") if on else h("#1b2338"))
	return p

static func shop_city(n: int) -> Pen:
	var p := Pen.new(100, 80)
	var col: Color = [h("#6a5acd"), h("#c04a6a"), h("#2f8f9a")][n % 3]
	p.r(4, 16, 92, 64, col)
	p.r(4, 16, 92, 3, U.shade(col, 1.3))
	p.r(10, 6, 80, 12, h("#1a1a2a"))
	var neon: Color = [h("#33e6ff"), h("#ff3b6b"), h("#ffe27a")][n % 3]
	p.text_c(["MAMAK 24H", "KARAOKE", "PASAR MALAM"][n % 3], 50, 10, neon)
	for wx in [10, 38, 66]:
		p.r(wx, 26, 22, 16, h("#1a1a2a"))
		p.r(wx + 2, 28, 18, 12, h("#ffe9a0"))
		p.r(wx, 52, 22, 28, h("#241a2a"))
		p.r(wx + 2, 54, 18, 26, h("#f2c46a"))
	return p

static func container(n: int) -> Pen:
	var p := Pen.new(80, 70)
	var cols: Array = [h("#d9262f"), h("#2e6bd6"), h("#e0b52a"), h("#2f8f6a"), h("#c7782b")]
	for row in 3:
		for col in 2:
			var c: Color = cols[(n + row * 2 + col) % 5]
			var x: int = 2 + col * 38
			var y: int = 46 - row * 22
			p.r(x, y, 36, 22, c)
			for k in range(2, 36, 4):
				p.r(x + k, y + 1, 1, 20, U.shade(c, 0.78))
			p.r(x, y, 36, 2, U.shade(c, 1.25))
			p.r(x, y + 20, 36, 2, U.shade(c, 0.6))
		if n % 2 == 0 and row == 1:
			break
	p.r(0, 68, 80, 2, Color(0, 0, 0, 0.3))
	return p

static func crane() -> Pen:
	var p := Pen.new(140, 140)
	var steel: Color = h("#e0b52a")
	p.r(20, 40, 5, 100, steel)
	p.r(60, 40, 5, 100, steel)
	for y in range(46, 138, 12):
		p.r(20, y, 45, 2, steel)
		p.r(22 + ((y / 12) % 2) * 20, y, 3, 12, steel)
	p.r(0, 30, 140, 8, steel)
	p.r(0, 30, 140, 2, h("#fff2b0"))
	p.r(100, 38, 2, 40, h("#333333"))
	p.r(96, 76, 10, 8, h("#d9262f"))
	return p

static func guard() -> Pen:
	var p := Pen.new(40, 20)
	p.r(0, 6, 40, 4, h("#c9ccd2"))
	p.r(0, 6, 40, 1, Color.WHITE)
	p.r(0, 12, 40, 3, h("#9aa0aa"))
	p.r(4, 6, 3, 14, h("#6b6f76"))
	p.r(32, 6, 3, 14, h("#6b6f76"))
	for i in 5:
		p.r(2 + i * 8, 7, 3, 2, h("#d9262f"))
	return p

static func pylon() -> Pen:
	var p := Pen.new(60, 140)
	p.r(24, 10, 4, 130, h("#d9d4c6"))
	p.r(32, 10, 4, 130, h("#d9d4c6"))
	p.r(22, 60, 16, 3, h("#d9d4c6"))
	for k in 5:
		p.r(0, 14 + k * 4, 24 - k * 3, 1, h("#bfc4cc"))
		p.r(36 + k * 3, 14 + k * 4, 24 - k * 3, 1, h("#bfc4cc"))
	p.r(26, 0, 8, 10, h("#ff3b6b"))
	return p

static func jtree(n: int) -> Pen:
	var p := Pen.new(90, 140)
	p.r(40, 50, 8, 90, h("#5b3a1c"))
	p.r(40, 50, 2, 90, h("#7a5128"))
	p.r(32, 128, 24, 12, h("#4a2e14"))
	var gr: Array = [h("#1f6b2a"), h("#2c8a2f"), h("#3fa63a")]
	var blobs: Array = [[45, 30, 34], [22, 44, 24], [68, 44, 24], [45, 56, 22]]
	for b: Array in blobs:
		p.circle(b[0], b[1], b[2] / 2 + 6, gr[0])
	for b: Array in blobs:
		p.circle(b[0] - 2, b[1] - 3, b[2] / 2 + 2, gr[1])
	for i in 24:
		p.r(14 + (i * 11 + n * 7) % 62, 8 + (i * 13) % 50, 4, 3, gr[2])
	for i in 4:
		p.r(36 + i * 4, 60 + (i * 9) % 40, 1, 30 + (i * 5) % 20, h("#2c8a2f"))
	return p

static func bigleaf() -> Pen:
	var p := Pen.new(50, 40)
	for k in 6:
		var dir: int = 1 if k % 2 == 1 else -1
		for t in 18:
			var x: int = 25 + dir * (t + k * 2)
			var y: int = 36 - roundi(sin(t / 18.0 * 2.2) * (14 + k * 2)) + t / 2
			p.r(x, y, 4, 3, h("#2c9a3a") if t % 4 != 0 else h("#1f7a2a"))
			p.r(x, y, 4, 1, h("#79d65a"))
	return p

static func hut() -> Pen:
	var p := Pen.new(90, 70)
	for i in 4:
		p.r(14 + i * 18, 40, 3, 28, h("#5b3a1c"))
	p.r(10, 36, 70, 5, h("#6e4521"))
	p.r(14, 20, 62, 17, h("#b88a4e"))
	for i in range(14, 76, 4):
		p.r(i, 20, 1, 17, h("#8a6430"))
	for r in 20:
		var half: int = 44 - r * 2 / 1
		p.r(45 - mini(half, 44), 20 - r, mini(half, 44) * 2, 1, h("#8a6a2c") if r % 3 != 0 else h("#6d5120"))
	p.r(38, 24, 14, 13, h("#2b1a0c"))
	p.r(40, 26, 10, 11, h("#e0a64a"))
	return p

static func rock(n: int) -> Pen:
	var w: int = 56 if n == 0 else 40
	var ht: int = 44 if n == 0 else 30
	var p := Pen.new(w, ht)
	for y in ht:
		var t: float = y / float(ht)
		var half: int = roundi((w / 2.0) * (0.35 + 0.65 * sqrt(t)))
		p.r(w / 2 - half, y, half * 2, 1, h("#8a8a96") if y % 5 != 0 else h("#767684"))
		p.px(w / 2 - half, y, h("#5a5a66"))
	p.r(w / 2 - 10, 3, 14, 4, h("#b4b4c0"))
	p.r(w / 2 + 6, 14, 10, 3, h("#6a6a76"))
	return p

static func cliff() -> Pen:
	var p := Pen.new(110, 120)
	for y in 120:
		var left: int = roundi(sin(y * 0.17) * 4.0 + sin(y * 0.41) * 2.0) + 6
		p.r(left, y, 110 - left, 1, h("#7a6a5a") if (y / 6) % 2 == 0 else h("#6a5a4a"))
		p.r(left, y, 3, 1, h("#a89a88"))
	for i in 10:
		p.r(20 + (i * 17) % 80, 10 + (i * 29) % 100, 14, 2, h("#4a3c30"))
	p.r(8, 0, 100, 5, h("#3a8f3a"))
	return p

static func median(n: int) -> Pen:
	var p := Pen.new(36, 30)
	p.r(4, 10, 28, 20, h("#e8e4da"))
	p.r(4, 10, 28, 2, Color.WHITE)
	for i in 4:
		p.r(4 + i * 8, 14, 4, 16, h("#222222") if (i + n) % 2 == 0 else h("#ffcf3a"))
	p.r(14, 0, 8, 12, h("#6b6f76"))
	return p
