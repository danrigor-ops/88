class_name Env
extends RefCounted
## Per-stage look: time of day, weather, theme colours and background layers.

var stage: Dictionary
var theme: String = "coast"
var time: String = "day"
var weather: String = "clear"
var sky_tex: Texture2D
var cloud_tex: Texture2D
var far_tex: Texture2D
var mid_tex: Texture2D
var tint: Color = Color.WHITE
var haze: Color = Color.html("#ffe6b8")
var haze_amt: float = 0.78
var fog_k: float = 4.2     # fog density: higher = thicker nearer
var fog_amt: float = 0.0   # >0 on foggy stages (mist overlay)
var night: float = 0.0
var rain: float = 0.0
var storm: bool = false
var wet: bool = false
var sun_pos: Vector2 = Vector2(350, 66)
var sun_col: Color = Color.html("#fff8d0")
var sun_r: int = 13
var moon: bool = false
var cloud_alpha: float = 1.0
var grass_a: Color
var grass_b: Color
var sand_a: Color = Color.html("#f2d890")
var sand_b: Color = Color.html("#e8cb7c")
var sea_a: Color = Color.html("#2aa9e0")
var sea_b: Color = Color.html("#36b6ea")
var road_a: Color = Color.html("#6d707c")
var road_b: Color = Color.html("#656874")
var rumble_a: Color = Color.html("#e8392f")
var rumble_b: Color = Color.html("#fff4e0")
var lane: Color = Color.html("#fff4d6")
var sea_both: bool = false
var sea_left: bool = false
var far_speed: float = 1.5
var mid_speed: float = 1.2
var mid_h: int = 33
var far_h: int = 49

const SKY := {
	"day": [[0.0, Color(0.094, 0.36, 0.78)], [0.45, Color(0.27, 0.63, 0.91)], [0.8, Color(0.59, 0.84, 0.96)], [1.0, Color(1.0, 0.886, 0.66)]],
	"dawn": [[0.0, Color(0.22, 0.23, 0.52)], [0.5, Color(0.78, 0.47, 0.63)], [0.85, Color(1.0, 0.67, 0.47)], [1.0, Color(1.0, 0.86, 0.6)]],
	"dusk": [[0.0, Color(0.16, 0.14, 0.46)], [0.4, Color(0.63, 0.27, 0.51)], [0.75, Color(1.0, 0.51, 0.27)], [1.0, Color(1.0, 0.78, 0.4)]],
	"night": [[0.0, Color(0.02, 0.03, 0.12)], [0.5, Color(0.06, 0.09, 0.24)], [1.0, Color(0.16, 0.2, 0.4)]],
}

static func make(st: Dictionary) -> Env:
	var e := Env.new()
	e.stage = st
	e.theme = st["theme"]
	e.time = st["time"]
	e.weather = st["weather"]
	e._setup()
	return e

func _setup() -> void:
	var stops: Array = (SKY[time] as Array).duplicate(true)
	match time:
		"day":
			tint = Color.WHITE
			haze = Color.html("#ffe6b8")
		"dawn":
			tint = Color(1.0, 0.86, 0.9)
			haze = Color.html("#ffc8aa")
			night = 0.15
			sun_pos = Vector2(120, 100)
			sun_col = Color.html("#ffe0c0")
			sun_r = 14
		"dusk":
			tint = Color(1.0, 0.76, 0.66)
			haze = Color.html("#ffaa6e")
			night = 0.35
			sun_pos = Vector2(330, 96)
			sun_col = Color.html("#ffd070")
			sun_r = 18
		"night":
			tint = Color(0.34, 0.38, 0.62)
			haze = Color.html("#1e2850")
			night = 1.0
			moon = true
			sun_pos = Vector2(120, 40)
			sun_col = Color.html("#f4f4ff")
			sun_r = 9
	rain = float(stage.get("rain", 0.0))
	if weather == "rain" and rain == 0.0:
		rain = 0.85
	if weather == "storm":
		rain = 1.0
		storm = true
	wet = rain > 0.0
	if wet:
		tint = tint.lerp(Color(0.55, 0.58, 0.64), 0.35 * minf(1.0, rain + 0.3))
		for s: Array in stops:
			var c: Color = s[1]
			s[1] = c.lerp(Color(0.45, 0.47, 0.52) * (0.5 if time == "night" else 1.0), 0.6)
		haze = haze.lerp(Color(0.5, 0.52, 0.58), 0.5)
		cloud_alpha = 0.0
	var fog: float = float(stage.get("fog", 0.0))
	if fog > 0.0:
		haze = haze.lerp(Color(0.85, 0.88, 0.92) * (0.35 if time == "night" else 1.0), 0.6)
		haze_amt = minf(0.97, 0.85 + fog * 0.3)
		fog_k = 4.2 + fog * 70.0
		fog_amt = fog
	sky_tex = Art.sky_texture(stops, 90 if night > 0.9 else (30 if night > 0.3 else 0))
	var cl: Color = Color.WHITE if time == "day" else (Color(1, 0.8, 0.7) if time != "night" else Color(0.3, 0.34, 0.5))
	cloud_tex = Art.cloud_layer(cl)
	_theme_colors()
	_layers()

func _theme_colors() -> void:
	match theme:
		"coast":
			grass_a = Color.html("#53c13a")
			grass_b = Color.html("#46ad33")
			sea_left = true
		"highland":
			grass_a = Color.html("#4aa24a")
			grass_b = Color.html("#3f9240")
			far_speed = 1.2
		"city":
			grass_a = Color.html("#7c8590")
			grass_b = Color.html("#727a86")
			sand_a = Color.html("#9aa1ac")
			sand_b = Color.html("#8f96a2")
		"port":
			grass_a = Color.html("#7f838c")
			grass_b = Color.html("#757982")
			sea_left = true
		"jungle":
			grass_a = Color.html("#2f9a3a")
			grass_b = Color.html("#278a32")
		"bridge":
			grass_a = Color.html("#2a8fc8")
			grass_b = Color.html("#319ad2")
			sea_both = true
			sea_left = true
		"mountain":
			grass_a = Color.html("#6f8e4a")
			grass_b = Color.html("#648440")
		_:
			grass_a = Color.html("#53c13a")
			grass_b = Color.html("#46ad33")
	if theme == "port" or theme == "bridge":
		sea_a = Color.html("#1f7fb0")
		sea_b = Color.html("#2a8fc2")
	grass_a *= tint
	grass_b *= tint
	sand_a *= tint
	sand_b *= tint
	sea_a *= tint
	sea_b *= tint
	var rm: Color = tint
	road_a = Color.html("#6d707c") * rm
	road_b = Color.html("#656874") * rm
	if wet:
		road_a = road_a.lerp(Color(0.2, 0.22, 0.3), 0.35)
		road_b = road_b.lerp(Color(0.18, 0.2, 0.28), 0.35)
	rumble_a = Color.html("#e8392f") * rm
	rumble_b = Color.html("#fff4e0") * rm
	lane = Color.html("#fff4d6") * rm
	haze = haze * 1.0
	for c in [grass_a, grass_b, sand_a, sand_b, sea_a, sea_b, road_a, road_b, rumble_a, rumble_b, lane]:
		(c as Color).a = 1.0

func _layers() -> void:
	var d: bool = time == "night"
	match theme:
		"city", "port":
			far_tex = Art.skyline(60, 11, Color.html("#4a5a84"), Color.html("#ffe9a0"), 1.0)
			mid_tex = Art.skyline(34, 23, Color.html("#2c3454"), Color.html("#ffd070"), 0.5)
			far_h = 60
			mid_h = 34
		"highland":
			far_tex = Art.ridge(56, 54.0, 2.1, Color.html("#7f95d6"), Color.html("#b8c8f2"), Color.html("#a0b2e8"))
			mid_tex = Art.ridge(40, 36.0, 4.7, Color.html("#2b8a4e"), Color.html("#58c46a"), Color.html("#1f7040"), 70)
			far_h = 56
			mid_h = 40
		"jungle":
			far_tex = Art.ridge(46, 44.0, 3.3, Color.html("#6f8fa0"), Color.html("#9ab6c6"), Color.html("#86a2b2"))
			mid_tex = Art.ridge(42, 38.0, 6.1, Color.html("#1f6b34"), Color.html("#3fa05a"), Color.html("#17582a"), 90)
			far_h = 46
			mid_h = 42
		"mountain":
			far_tex = Art.peak(88, Color.html("#7a6a8a"), Color.html("#c8bcd4"))
			mid_tex = Art.ridge(38, 34.0, 1.9, Color.html("#3a6a3a"), Color.html("#62a050"), Color.html("#2c5530"), 50, true)
			far_h = 88
			mid_h = 38
			far_speed = 0.6
		"bridge":
			far_tex = Art.skyline(40, 5, Color.html("#46567e"), Color.html("#ffe9a0"), 0.5)
			mid_tex = Art.ridge(18, 14.0, 8.2, Color.html("#2a4a6a"), Color.html("#4a6a8a"), Color.html("#203a58"))
			far_h = 40
			mid_h = 18
		_:
			far_tex = Art.ridge(52, 50.0, 1.3, Color.html("#8c9ee0"), Color.html("#b8c6f2"), Color.html("#a9b8ec"))
			mid_tex = Art.ridge(34, 30.0, 4.1, Color.html("#2f9a52"), Color.html("#5ccf6a"), Color.html("#238444"), 46)
			far_h = 52
			mid_h = 34
