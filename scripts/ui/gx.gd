class_name Gx
extends RefCounted
## Small pixel-UI drawing helpers (text with shadow, panels, bars).

const C_GOLD := Color("#ffd23a")
const C_RED := Color("#e8392f")
const C_CYAN := Color("#5ee7ff")
const C_WHITE := Color("#fff4e0")
const C_DIM := Color("#8d93b0")
const C_PANEL := Color(0.04, 0.05, 0.12, 0.82)

static func width(s: String, size: int) -> float:
	return Fonts.pixel().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

## align: 0 left, 1 center, 2 right. (x, y) is the top-left of the text box at that anchor.
static func text(ci: CanvasItem, s: String, x: float, y: float, size: int = 8, col: Color = C_WHITE, align: int = 0, shadow: bool = true) -> void:
	var f: Font = Fonts.pixel()
	var w: float = width(s, size)
	var px: float = x
	if align == 1:
		px = x - w / 2.0
	elif align == 2:
		px = x - w
	px = roundf(px)
	var py: float = roundf(y + size)
	if shadow:
		ci.draw_string(f, Vector2(px + 1, py + 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.85))
	ci.draw_string(f, Vector2(px, py), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

static func panel(ci: CanvasItem, r: Rect2, fill: Color = C_PANEL, border: Color = C_WHITE) -> void:
	ci.draw_rect(r, fill)
	ci.draw_rect(r, border, false, 1.0)

static func bar(ci: CanvasItem, r: Rect2, frac: float, col: Color, back: Color = Color(0, 0, 0, 0.55)) -> void:
	ci.draw_rect(r, back)
	ci.draw_rect(Rect2(r.position + Vector2.ONE, Vector2(maxf(0.0, (r.size.x - 2.0) * clampf(frac, 0.0, 1.0)), r.size.y - 2.0)), col)
	ci.draw_rect(r, Color(1, 1, 1, 0.5), false, 1.0)
