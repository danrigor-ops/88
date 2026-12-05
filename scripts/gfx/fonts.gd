class_name Fonts
extends RefCounted
## Pixel font (Press Start 2P, OFL) loaded once with pixel-friendly settings.

static var _font: FontFile

static func pixel() -> Font:
	if _font == null:
		var f: FontFile = load("res://assets/fonts/PressStart2P-Regular.ttf")
		if f != null:
			f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			f.hinting = TextServer.HINTING_NONE
			f.force_autohinter = false
			_font = f
	if _font == null:
		return ThemeDB.fallback_font
	return _font
