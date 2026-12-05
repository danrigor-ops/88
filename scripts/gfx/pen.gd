class_name Pen
extends RefCounted
## Tiny pixel drawing helper on top of Image, used to generate all sprites in code.

var img: Image

const GLYPHS := {
	"A": [2, 5, 7, 5, 5], "B": [6, 5, 6, 5, 6], "C": [3, 4, 4, 4, 3], "D": [6, 5, 5, 5, 6], "E": [7, 4, 6, 4, 7],
	"F": [7, 4, 6, 4, 4], "G": [3, 4, 5, 5, 3], "H": [5, 5, 7, 5, 5], "I": [7, 2, 2, 2, 7], "J": [1, 1, 1, 5, 2],
	"K": [5, 5, 6, 5, 5], "L": [4, 4, 4, 4, 7], "M": [5, 7, 7, 5, 5], "N": [6, 5, 5, 5, 5], "O": [2, 5, 5, 5, 2],
	"P": [6, 5, 6, 4, 4], "Q": [2, 5, 5, 3, 1], "R": [6, 5, 6, 5, 5], "S": [3, 4, 2, 1, 6], "T": [7, 2, 2, 2, 2],
	"U": [5, 5, 5, 5, 7], "V": [5, 5, 5, 5, 2], "W": [5, 5, 7, 7, 5], "X": [5, 5, 2, 5, 5], "Y": [5, 5, 2, 2, 2],
	"Z": [7, 1, 2, 4, 7], "0": [7, 5, 5, 5, 7], "1": [2, 6, 2, 2, 7], "2": [6, 1, 2, 4, 7], "3": [6, 1, 2, 1, 6],
	"4": [5, 5, 7, 1, 1], "5": [7, 4, 6, 1, 6], "6": [3, 4, 7, 5, 7], "7": [7, 1, 2, 2, 2], "8": [7, 5, 7, 5, 7],
	"9": [7, 5, 7, 1, 6], "-": [0, 0, 7, 0, 0], ".": [0, 0, 0, 0, 2], "!": [2, 2, 2, 0, 2], "'": [2, 2, 0, 0, 0],
	" ": [0, 0, 0, 0, 0], "<": [1, 2, 4, 2, 1], ">": [4, 2, 1, 2, 4], "/": [1, 1, 2, 4, 4], ":": [0, 2, 0, 2, 0],
}

func _init(w: int, h: int) -> void:
	img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

func r(x: int, y: int, w: int, h: int, c: Color) -> void:
	if w <= 0 or h <= 0:
		return
	if c.a >= 0.999:
		img.fill_rect(Rect2i(x, y, w, h), c)
	else:
		# alpha-blend rect over existing pixels
		for yy in range(maxi(0, y), mini(img.get_height(), y + h)):
			for xx in range(maxi(0, x), mini(img.get_width(), x + w)):
				img.set_pixel(xx, yy, img.get_pixel(xx, yy).blend(c))

func px(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)

func circle(cx: int, cy: int, rad: int, c: Color) -> void:
	for dy in range(-rad, rad + 1):
		var half: int = roundi(sqrt(float(rad * rad - dy * dy)))
		r(cx - half, cy + dy, half * 2 + 1, 1, c)

func text(s: String, x: int, y: int, c: Color) -> void:
	var cx: int = x
	for ch in s.to_upper():
		var g: Array = GLYPHS.get(ch, GLYPHS[" "])
		for row in 5:
			var bits: int = g[row]
			for col in 3:
				if bits & (4 >> col):
					px(cx + col, y + row, c)
		cx += 4

func text_w(s: String) -> int:
	return s.length() * 4 - 1

func text_c(s: String, cx: int, y: int, c: Color) -> void:
	text(s, cx - text_w(s) / 2, y, c)

func tex() -> ImageTexture:
	return ImageTexture.create_from_image(img)

static func h(s: String) -> Color:
	return Color.html(s)
