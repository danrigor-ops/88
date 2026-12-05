class_name U
extends RefCounted
## Small math and formatting helpers.

static func ease_in(a: float, b: float, p: float) -> float:
	return a + (b - a) * p * p

static func ease_in_out(a: float, b: float, p: float) -> float:
	return a + (b - a) * ((-cos(p * PI) / 2.0) + 0.5)

static func inc(s: float, d: float, m: float) -> float:
	return fposmod(s + d, m)

static func pad(n: float, l: int) -> String:
	return str(maxi(0, int(n))).pad_zeros(l)

static func fmt_time(sec: float) -> String:
	var m: int = int(sec) / 60
	var s: float = fmod(sec, 60.0)
	return "%d:%05.2f" % [m, s]

static func shade(c: Color, k: float) -> Color:
	return Color(clampf(c.r * k, 0, 1), clampf(c.g * k, 0, 1), clampf(c.b * k, 0, 1), c.a)

static func hex(s: String) -> Color:
	return Color.html(s)
