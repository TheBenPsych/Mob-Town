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
const STEEL := Color("#7FA7B8")
const SHADOW := Color(0, 0, 0, 0.55)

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

	# Thin scrollbar so it doesn't cover the menu rows.
	var grabber := _box(GOLD_DIM, GOLD_DIM, 0)
	grabber.set_content_margin_all(0)
	grabber.set_corner_radius_all(3)
	var track := StyleBoxEmpty.new()
	track.content_margin_left = 6
	t.set_stylebox("grabber", "VScrollBar", grabber)
	t.set_stylebox("grabber_highlight", "VScrollBar", grabber)
	t.set_stylebox("grabber_pressed", "VScrollBar", grabber)
	t.set_stylebox("scroll", "VScrollBar", track)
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
	sb.shadow_color = SHADOW
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	sb.anti_aliasing = true
	return sb


## A panel style with custom colors (no shadow), e.g. badges and meters.
static func flat(bg: Color, border: Color = Color(0, 0, 0, 0), border_width: int = 0, radius: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	return sb


## Gold button with dark text, for the main action on a screen ("DO IT").
static func style_gold_button(b: Button) -> void:
	var normal := _box(GOLD, Color("#F0D060"), 2)
	var hover := _box(Color("#DDB53A"), CREAM, 2)
	var pressed := _box(GOLD_DIM, GOLD, 2)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, CHARCOAL)
	b.add_theme_font_override("font", HEADING_FONT)


## A meter bar (Health, Energy, Stamina, XP).
static func meter(fill: Color, height: int = 18) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", flat(Color("#120F0D"), Color("#3A2E24"), 1, height / 2))
	bar.add_theme_stylebox_override("fill", flat(fill, Color(0, 0, 0, 0), 0, height / 2))
	return bar


## An icon from assets/icons, tinted with a color.
static func icon(name: String, px: int, tint: Color = GOLD) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load("res://assets/icons/%s.svg" % name)
	tr.custom_minimum_size = Vector2(px, px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.modulate = tint
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


## A round gold-rimmed medallion with an icon in the middle.
static func medallion(icon_name: String, px: int) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := flat(CHARCOAL, GOLD, max(2, px / 30), px)
	sb.set_content_margin_all(px * 0.2)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(px, px)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(icon(icon_name, int(px * 0.6)))
	return p


## Art Deco divider: gold line, diamond, title, diamond, gold line.
static func deco_divider(title: String = "", size: int = 24) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_line())
	row.add_child(_diamond())
	if title != "":
		var t := heading(title.to_upper(), size, GOLD)
		row.add_child(t)
		row.add_child(_diamond())
	row.add_child(_line())
	return row


static func _line() -> Control:
	var c := ColorRect.new()
	c.color = GOLD_DIM
	c.custom_minimum_size = Vector2(0, 2)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return c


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


## A small gold diamond (a square turned 45 degrees).
static func _diamond() -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(14, 14)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sq := ColorRect.new()
	sq.color = GOLD
	sq.size = Vector2(9, 9)
	sq.position = Vector2(2.5, 2.5)
	sq.pivot_offset = Vector2(4.5, 4.5)
	sq.rotation_degrees = 45
	holder.add_child(sq)
	return holder
