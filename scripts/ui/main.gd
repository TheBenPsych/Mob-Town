extends Control
## Main screen: title and rank, status panel with meter bars, a scrolling
## content area (Home or a tab), and a bottom navigation bar.
## Stage 1: every tab except Home is a "coming soon" screen.

## Stage the game is at. Tabs from later stages show a "SOON" tag.
const CURRENT_STAGE := 1

## Space between the screen edge and the menu rows.
const CONTENT_SIDE_MARGIN := 20

## Every tab. "key" is the keyboard shortcut on Windows.
const TABS := {
	"home": {"title": "Home", "sub": "Your turf at a glance", "icon": "home", "key": KEY_1, "stage": 1,
		"flavor": ""},
	"missions": {"title": "Missions", "sub": "Run jobs for cash and XP", "icon": "missions", "key": KEY_2, "stage": 3,
		"flavor": "Every empire starts with a fish vendor."},
	"fight": {"title": "Fight", "sub": "Rough up rival mobsters", "icon": "fight", "key": KEY_3, "stage": 5,
		"flavor": "Bring friends. Bring brass knuckles. Bring both."},
	"hitlist": {"title": "Hit List", "sub": "Put a price on a head", "icon": "hitlist", "key": KEY_4, "stage": 6,
		"flavor": "Nothing personal. Strictly a cash transaction."},
	"mob": {"title": "Mob", "sub": "Your crew, your family", "icon": "mob", "key": KEY_5, "stage": 5,
		"flavor": "A man is only as tough as the guys behind him."},
	"stockpile": {"title": "Stockpile", "sub": "Weapons, armor and wheels", "icon": "stockpile", "key": KEY_6, "stage": 4,
		"flavor": "Fell off a truck. Several trucks, actually."},
	"rackets": {"title": "Rackets", "sub": "Businesses that pay by the hour", "icon": "rackets", "key": KEY_7, "stage": 4,
		"flavor": "Legitimate businessmen. Mostly."},
	"bank": {"title": "Bank", "sub": "Keep cash where rivals can't reach", "icon": "bank", "key": KEY_8, "stage": 4,
		"flavor": "The vault doesn't ask questions. The fee does."},
	"hospital": {"title": "Hospital", "sub": "Patch up, no questions asked", "icon": "hospital", "key": KEY_9, "stage": 5,
		"flavor": "You fell down some stairs. Onto a fist."},
	"godfather": {"title": "Godfather", "sub": "Trade Favors for perks", "icon": "godfather", "key": KEY_0, "stage": 6,
		"flavor": "Someday he may ask a favor of you."},
	"profile": {"title": "Profile", "sub": "Your record and reputation", "icon": "profile", "key": KEY_P, "stage": 7,
		"flavor": "Clean record. On paper."},
}

## Home screen menu, grouped into sections.
const SECTIONS := [
	{"title": "The Streets", "tabs": ["missions", "fight", "hitlist"]},
	{"title": "The Family", "tabs": ["mob", "stockpile", "rackets"]},
	{"title": "The City", "tabs": ["bank", "hospital", "godfather", "profile"]},
]

## Bottom navigation bar.
const NAV := ["home", "missions", "fight", "mob", "profile"]

const HOME_QUOTES := [
	"\"Keep your friends close and your cash in the bank.\"",
	"\"Omertà is golden.\"",
	"\"It's not personal. It's hourly income.\"",
	"\"A wise guy always has a getaway car.\"",
]

var _status := {}
var _rank_label: Label
var _scroll: ScrollContainer
var _content: VBoxContainer
var _nav_buttons := {}
var _toast: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _current_tab := ""


func _ready() -> void:
	theme = NoirTheme.build()
	_build_layout()
	GameState.stats_changed.connect(_refresh_status)
	_refresh_status()
	show_tab("home")
	# For testing/screenshots: `godot -- --tab=fight` opens a tab at start.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tab="):
			show_tab(arg.trim_prefix("--tab="))


# ---------------------------------------------------------------- layout

func _build_layout() -> void:
	# Background: a soft spotlight fading to near-black at the edges.
	var bg := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color("#2E2721"))
	grad.set_color(1, Color("#0E0C0B"))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.25)
	gt.fill_to = Vector2(1.1, 1.0)
	gt.width = 256
	gt.height = 256
	bg.texture = gt
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)

	var top := MarginContainer.new()
	_margins(top, 20, 18, 20, 10)
	root.add_child(top)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 10)
	top.add_child(top_box)
	top_box.add_child(_build_header())
	top_box.add_child(_build_status_panel())

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_margins(pad, CONTENT_SIDE_MARGIN, 6, CONTENT_SIDE_MARGIN + 6, 20)
	_scroll.add_child(pad)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 12)
	pad.add_child(_content)

	root.add_child(_build_nav_bar())
	_build_toast()


func _build_header() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 14)
	title_row.add_child(NoirTheme._line())
	title_row.add_child(NoirTheme.heading("MOB TOWN", 60))
	title_row.add_child(NoirTheme._line())
	box.add_child(title_row)
	_rank_label = NoirTheme.text("", 24, NoirTheme.CREAM_DIM)
	_rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_rank_label)
	return box


## Status panel: cash and favors on top, then Health/Energy/Stamina/XP bars.
func _build_status_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := NoirTheme.flat(Color(0.09, 0.08, 0.07, 0.92), NoirTheme.GOLD_DIM, 2, 14)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 12
	sb.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", sb)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	# Cash (big) on the left, bank and favors on the right.
	var money := HBoxContainer.new()
	box.add_child(money)
	var cash_box := VBoxContainer.new()
	cash_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cash_box.add_theme_constant_override("separation", -4)
	cash_box.add_child(NoirTheme.text("CASH", 18, NoirTheme.CREAM_DIM))
	_status["cash"] = NoirTheme.heading("", 44, NoirTheme.GOLD)
	_status["cash"].horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	cash_box.add_child(_status["cash"])
	money.add_child(cash_box)
	var side := VBoxContainer.new()
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	side.add_theme_constant_override("separation", 0)
	_status["bank"] = NoirTheme.text("", 22, NoirTheme.CREAM_DIM)
	_status["favors"] = NoirTheme.text("", 22, NoirTheme.CREAM_DIM)
	for l in [_status["bank"], _status["favors"]]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		side.add_child(l)
	money.add_child(side)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	for m in [["health", "Health", NoirTheme.RED], ["energy", "Energy", NoirTheme.GOLD],
			["stamina", "Stamina", NoirTheme.STEEL], ["xp", "XP", NoirTheme.CREAM_DIM]]:
		var label := NoirTheme.text(m[1], 24, NoirTheme.CREAM)
		label.custom_minimum_size = Vector2(96, 0)
		grid.add_child(label)
		var bar := NoirTheme.meter(m[2], 16)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(bar)
		var value := NoirTheme.text("", 24, NoirTheme.CREAM)
		value.custom_minimum_size = Vector2(110, 0)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(value)
		var timer := NoirTheme.text("", 20, NoirTheme.CREAM_DIM)
		timer.custom_minimum_size = Vector2(70, 0)
		timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(timer)
		_status[m[0]] = {"bar": bar, "value": value, "timer": timer}
	return panel


func _build_nav_bar() -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := NoirTheme.flat(Color("#120F0D"), NoirTheme.GOLD_DIM, 0, 0)
	sb.border_width_top = 2
	sb.content_margin_top = 6
	sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	panel.add_child(row)
	for id in NAV:
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 92)
		b.pressed.connect(show_tab.bind(id))
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(v)
		var ic := NoirTheme.icon(TABS[id].icon, 40, NoirTheme.CREAM_DIM)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(ic)
		var lbl := NoirTheme.text(TABS[id].title, 20, NoirTheme.CREAM_DIM)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(lbl)
		_nav_buttons[id] = {"icon": ic, "label": lbl}
		row.add_child(b)
	return panel


## Small message that pops up above the nav bar.
func _build_toast() -> void:
	_toast = PanelContainer.new()
	var sb := NoirTheme.flat(Color(0.07, 0.06, 0.05, 0.95), NoirTheme.GOLD, 2, 24)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	_toast.add_theme_stylebox_override("panel", sb)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label = NoirTheme.text("", 26, NoirTheme.GOLD)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_child(_toast_label)
	_toast.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_toast.offset_bottom = -130
	_toast.modulate.a = 0.0
	add_child(_toast)


func _margins(m: MarginContainer, l: int, t: int, r: int, b: int) -> void:
	m.add_theme_constant_override("margin_left", l)
	m.add_theme_constant_override("margin_top", t)
	m.add_theme_constant_override("margin_right", r)
	m.add_theme_constant_override("margin_bottom", b)


# ---------------------------------------------------------------- status

func _refresh_status() -> void:
	var gs := GameState
	_rank_label.text = "%s  ·  Level %d" % [gs.rank_title(), gs.level]
	_status["cash"].text = Economy.format_cash(gs.cash)
	_status["bank"].text = "Bank  " + Economy.format_cash(gs.bank)
	_status["favors"].text = "Favors  %d" % gs.favors
	_set_meter("health", gs.health, gs.max_health)
	_set_meter("energy", gs.energy, gs.max_energy)
	_set_meter("stamina", gs.stamina, gs.max_stamina)
	_set_meter("xp", gs.xp, Economy.xp_to_next(gs.level))
	_status["xp"].timer.text = ""


## Timers arrive in Stage 2; until then a full meter just says "Full".
func _set_meter(id: String, value: int, max_value: int) -> void:
	var m: Dictionary = _status[id]
	m.bar.max_value = max(1, max_value)
	m.bar.value = value
	m.value.text = "%d/%d" % [value, max_value]
	m.timer.text = "Full" if value >= max_value else ""


# ---------------------------------------------------------------- screens

## Swaps the content area to the given tab.
func show_tab(id: String) -> void:
	if id == _current_tab:
		return
	_current_tab = id
	for child in _content.get_children():
		child.queue_free()
	if id == "home":
		_build_home()
	else:
		_build_placeholder(id)
	_scroll.scroll_vertical = 0
	_update_nav()
	# Slide in from the right and fade in.
	_content.modulate.a = 0.0
	var home_x := float(CONTENT_SIDE_MARGIN)
	_content.position.x = home_x + 40
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_content, "modulate:a", 1.0, 0.2)
	tw.tween_property(_content, "position:x", home_x, 0.25)


func _update_nav() -> void:
	for id in _nav_buttons:
		var on: bool = id == _current_tab
		var col := NoirTheme.GOLD if on else NoirTheme.CREAM_DIM
		_nav_buttons[id].icon.modulate = col
		_nav_buttons[id].label.add_theme_color_override("font_color", col)


func _build_home() -> void:
	_content.add_child(_build_orders_card())
	for section in SECTIONS:
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(0, 4)
		_content.add_child(spacer)
		_content.add_child(NoirTheme.deco_divider(section.title, 24))
		for id in section.tabs:
			_content.add_child(_menu_row(id))
	var quote := NoirTheme.text(HOME_QUOTES.pick_random(), 22, NoirTheme.GOLD_DIM)
	quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(quote)


## "Boss's Orders": a featured card suggesting the next mission.
func _build_orders_card() -> PanelContainer:
	var m: Dictionary = GameState.missions[0] if GameState.missions.size() > 0 else {}
	var card := PanelContainer.new()
	var sb := NoirTheme.flat(NoirTheme.LEATHER, NoirTheme.GOLD, 3, 14)
	sb.set_content_margin_all(18)
	sb.shadow_color = NoirTheme.SHADOW
	sb.shadow_size = 8
	card.add_theme_stylebox_override("panel", sb)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	row.add_child(NoirTheme.medallion("missions", 84))

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)
	texts.add_child(NoirTheme.text("BOSS'S ORDERS", 18, NoirTheme.GOLD))
	var name_label := NoirTheme.text(m.get("name", "Lie low"), 30, NoirTheme.CREAM)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(name_label)
	if m:
		texts.add_child(NoirTheme.text("%d Energy  ·  $%d-%d  ·  %d XP" % [m.energy, m.cash[0], m.cash[1], m.xp], 22, NoirTheme.CREAM_DIM))

	var go := Button.new()
	go.text = "DO IT"
	go.focus_mode = Control.FOCUS_NONE
	go.custom_minimum_size = Vector2(130, 72)
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.add_theme_font_size_override("font_size", 30)
	NoirTheme.style_gold_button(go)
	go.pressed.connect(show_toast.bind("Missions open in Stage 3. Patience, kid."))
	_add_press_bounce(go)
	row.add_child(go)
	return card


## One big tappable menu row: medallion icon, title, subtitle, tag, chevron.
func _menu_row(id: String) -> Button:
	var tab: Dictionary = TABS[id]
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 108)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(show_tab.bind(id))
	_add_press_bounce(b)

	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 14
	row.offset_right = -14
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)

	row.add_child(NoirTheme.medallion(tab.icon, 76))

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", -2)
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(texts)
	var title := NoirTheme.heading(tab.title, 36, NoirTheme.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(title)
	var sub := NoirTheme.text(tab.sub, 23, NoirTheme.CREAM_DIM)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(sub)

	if tab.stage > CURRENT_STAGE:
		row.add_child(_tag("SOON"))
	# Keyboard hint (desktop only; phones have no number keys).
	if not OS.has_feature("mobile"):
		var key_hint := NoirTheme.text(OS.get_keycode_string(tab.key), 22, NoirTheme.GOLD_DIM)
		key_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		key_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(key_hint)
	var chev := NoirTheme.icon("chevron", 26, NoirTheme.GOLD_DIM)
	chev.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(chev)
	return b


## A small rounded label, e.g. "SOON".
func _tag(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := NoirTheme.flat(Color("#5A1A16"), NoirTheme.RED, 1, 8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := NoirTheme.text(text, 18, NoirTheme.CREAM)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return p


func _build_placeholder(id: String) -> void:
	var tab: Dictionary = TABS[id]
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 16)
	_content.add_child(spacer)

	var med := NoirTheme.medallion(tab.icon, 150)
	med.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_content.add_child(med)
	_content.add_child(NoirTheme.heading(tab.title, 68))
	var sub := NoirTheme.text(tab.sub, 28, NoirTheme.CREAM)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(sub)
	_content.add_child(NoirTheme.deco_divider())
	var flavor := NoirTheme.text("\"%s\"" % tab.flavor, 26, NoirTheme.GOLD_DIM)
	flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	flavor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(flavor)

	var ribbon := _tag("OPENS IN STAGE %d" % tab.stage)
	ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ribbon.get_child(0).add_theme_font_size_override("font_size", 24)
	_content.add_child(ribbon)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 24)
	_content.add_child(gap)
	var back := Button.new()
	back.text = "BACK"
	back.custom_minimum_size = Vector2(0, 92)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_override("font", NoirTheme.HEADING_FONT)
	back.add_theme_font_size_override("font_size", 36)
	back.pressed.connect(show_tab.bind("home"))
	_add_press_bounce(back)
	_content.add_child(back)


## Makes a button shrink a little while pressed, so taps feel physical.
func _add_press_bounce(b: BaseButton) -> void:
	b.resized.connect(func(): b.pivot_offset = b.size / 2)
	b.button_down.connect(func(): create_tween().tween_property(b, "scale", Vector2(0.97, 0.97), 0.06))
	b.button_up.connect(func(): create_tween().tween_property(b, "scale", Vector2.ONE, 0.1))


# ---------------------------------------------------------------- input

## Windows keyboard shortcuts: 1-9 and 0/P switch tabs, Enter repeats the
## last mission, Esc/Backspace goes home.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.keycode
		for id in TABS:
			if key == TABS[id].key:
				show_tab(id)
				get_viewport().set_input_as_handled()
				return
		if key == KEY_ENTER or key == KEY_KP_ENTER:
			repeat_last_mission()
			get_viewport().set_input_as_handled()
		elif key == KEY_ESCAPE or key == KEY_BACKSPACE:
			show_tab("home")
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# Android back button: go Home first; quit only from Home.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _current_tab != "home":
			show_tab("home")
		else:
			get_tree().quit()


## Stage 1 stub. Stage 3 makes this run the last mission again.
func repeat_last_mission() -> void:
	if GameState.last_mission_id == "":
		show_toast("No mission to repeat yet.")


func show_toast(message: String) -> void:
	_toast_label.text = message
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.15)
	_toast_tween.tween_interval(1.6)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4)
