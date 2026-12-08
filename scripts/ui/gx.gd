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
	ci.draw_rect(Rect2(r.position.x + 1, r.position.y + 1, r.size.x - 2, 1), Color(1, 1, 1, 0.10))
	ci.draw_rect(r, Color(border.r, border.g, border.b, 0.55), false, 1.0)
	var c: Color = C_GOLD
	for k in [Vector2(r.position.x, r.position.y), Vector2(r.end.x - 2, r.position.y), Vector2(r.position.x, r.end.y - 2), Vector2(r.end.x - 2, r.end.y - 2)]:
		ci.draw_rect(Rect2(k, Vector2(2, 2)), c)

## Screen title banner with a gold underline.
static func header(ci: CanvasItem, title: String, right: String = "") -> void:
	ci.draw_rect(Rect2(0, 0, 480, 26), Color(0.02, 0.03, 0.1, 0.92))
	ci.draw_rect(Rect2(0, 24, 480, 2), C_GOLD)
	ci.draw_rect(Rect2(0, 22, 480, 2), Color(0.9, 0.2, 0.2, 0.8))
	text(ci, title, 240, 3, 16, C_GOLD, 1)
	if right != "":
		text(ci, right, 472, 8, 8, C_GOLD, 2)

## A menu button: highlighted when selected.
static func button(ci: CanvasItem, r: Rect2, label: String, on: bool, size: int = 8, right: String = "") -> void:
	if on:
		ci.draw_rect(r, Color(0.85, 0.18, 0.18, 0.55))
		ci.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1), Color(1, 0.85, 0.3, 0.9))
		ci.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), Color(1, 0.85, 0.3, 0.9))
		ci.draw_rect(Rect2(r.position.x, r.position.y, 3, r.size.y), C_GOLD)
	else:
		ci.draw_rect(r, Color(0.05, 0.06, 0.16, 0.7))
		ci.draw_rect(r, Color(1, 1, 1, 0.18), false, 1.0)
	text(ci, label, r.position.x + 10, r.position.y + (r.size.y - size) / 2.0 - 1, size, C_GOLD if on else C_WHITE)
	if right != "":
		text(ci, right, r.end.x - 6, r.position.y + (r.size.y - size) / 2.0 - 1, 8, C_CYAN, 2)

## Framed picture; locked shows a silhouette.
static func framed(ci: CanvasItem, tex: Texture2D, r: Rect2, locked: bool = false) -> void:
	ci.draw_rect(r.grow(2), Color(0, 0, 0, 0.6))
	if tex != null:
		ci.draw_texture_rect(tex, r, false, Color(0.05, 0.05, 0.09) if locked else Color.WHITE)
	else:
		ci.draw_rect(r, Color(0.1, 0.1, 0.16))
	ci.draw_rect(r.grow(1), C_GOLD, false, 1.0)

static func bar(ci: CanvasItem, r: Rect2, frac: float, col: Color, back: Color = Color(0, 0, 0, 0.55)) -> void:
	ci.draw_rect(r, back)
	ci.draw_rect(Rect2(r.position + Vector2.ONE, Vector2(maxf(0.0, (r.size.x - 2.0) * clampf(frac, 0.0, 1.0)), r.size.y - 2.0)), col)
	ci.draw_rect(r, Color(1, 1, 1, 0.5), false, 1.0)
