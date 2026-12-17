class_name NoirTheme
extends RefCounted
## Builds the game's mob noir look (colors, fonts, button styles) in code.

const CHARCOAL := Color("#1C1A18")
const CHARCOAL_LIGHT := Color("#2A2622")
const LEATHER := Color("#4A3020")
const LEATHER_LIGHT := Color("#5E3E2A")
const GOLD := Color("#C9A227")
const GOLD_DIM := Color("#8C7226")
const RED := Color("#B3261E")
const CREAM := Color("#F2E6C9")
const CREAM_DIM := Color("#BFB39A")

const HEADING_FONT := preload("res://assets/fonts/Limelight-Regular.ttf")
const BODY_FONT := preload("res://assets/fonts/Oswald.ttf")


static func build() -> Theme:
	var t := Theme.new()
	t.default_font = BODY_FONT
	t.default_font_size = 30

	t.set_color("font_color", "Label", CREAM)

	# Menu row buttons: leather cards with a gold edge on hover/press.
	t.set_stylebox("normal", "Button", _box(LEATHER, GOLD_DIM, 2))
	t.set_stylebox("hover", "Button", _box(LEATHER_LIGHT, GOLD, 3))
	t.set_stylebox("pressed", "Button", _box(CHARCOAL_LIGHT, GOLD, 3))
	t.set_stylebox("focus", "Button", _box(Color(0, 0, 0, 0), GOLD, 3))
	t.set_stylebox("disabled", "Button", _box(CHARCOAL_LIGHT, CHARCOAL_LIGHT, 2))
	t.set_color("font_color", "Button", CREAM)
	t.set_color("font_hover_color", "Button", GOLD)
	t.set_color("font_pressed_color", "Button", GOLD)
	t.set_color("font_focus_color", "Button", CREAM)

	t.set_stylebox("panel", "PanelContainer", _box(CHARCOAL_LIGHT, GOLD_DIM, 2))
	return t


## A rounded box with a colored border, used for buttons and panels.
static func _box(bg: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


## A label in the Art Deco heading font.
static func heading(text: String, size: int = 56, color: Color = GOLD) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", HEADING_FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## A plain body-text label.
static func text(value: String, size: int = 28, color: Color = CREAM) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l
