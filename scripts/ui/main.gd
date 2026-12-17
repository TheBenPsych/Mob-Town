extends Control
## Main screen: title, status bar on top, big menu rows below.
## Tapping a row (or pressing its number key on Windows) opens that tab.
## Stage 1: every tab except Home is a "coming soon" placeholder.

## Menu tabs in order. "key" is the keyboard shortcut on Windows.
const TABS := [
	{"id": "home", "title": "Home", "sub": "Your turf at a glance", "key": KEY_1, "stage": 1},
	{"id": "missions", "title": "Missions", "sub": "Run jobs for cash and XP", "key": KEY_2, "stage": 3},
	{"id": "fight", "title": "Fight", "sub": "Rough up rival mobsters", "key": KEY_3, "stage": 5},
	{"id": "hitlist", "title": "Hit List", "sub": "Put a price on a head", "key": KEY_4, "stage": 6},
	{"id": "mob", "title": "Mob", "sub": "Your crew, your family", "key": KEY_5, "stage": 5},
	{"id": "stockpile", "title": "Stockpile", "sub": "Weapons, armor, wheels", "key": KEY_6, "stage": 4},
	{"id": "rackets", "title": "Rackets", "sub": "Businesses that pay by the hour", "key": KEY_7, "stage": 4},
	{"id": "bank", "title": "Bank", "sub": "Keep your cash safe", "key": KEY_8, "stage": 4},
	{"id": "hospital", "title": "Hospital", "sub": "Patch up, no questions asked", "key": KEY_9, "stage": 5},
	{"id": "godfather", "title": "Godfather", "sub": "Favors for favors", "key": KEY_0, "stage": 6},
	{"id": "profile", "title": "Profile", "sub": "Your record and reputation", "key": KEY_P, "stage": 7},
]

var _status_labels := {}
var _content: VBoxContainer
var _toast: Label
var _current_tab := "home"


func _ready() -> void:
	theme = NoirTheme.build()
	_build_layout()
	GameState.stats_changed.connect(_refresh_status)
	_refresh_status()
	show_tab("home")


func _build_layout() -> void:
	var bg := ColorRect.new()
	bg.color = NoirTheme.CHARCOAL
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 16)
	margin.add_child(root)

	root.add_child(NoirTheme.heading("MOB TOWN", 72))
	root.add_child(_build_status_bar())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 12)
	scroll.add_child(_content)

	# Small message that pops up at the bottom (e.g. "No mission to repeat yet").
	_toast = NoirTheme.text("", 26, NoirTheme.GOLD)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	root.add_child(_toast)


## Status bar: Cash, Health, Energy, Stamina, Level/XP.
func _build_status_bar() -> PanelContainer:
	var panel := PanelContainer.new()
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	panel.add_child(grid)

	var stats := [
		["cash", "Cash", NoirTheme.GOLD],
		["health", "Health", NoirTheme.RED],
		["level", "Level", NoirTheme.CREAM],
		["energy", "Energy", NoirTheme.CREAM],
		["stamina", "Stamina", NoirTheme.CREAM],
		["xp", "XP", NoirTheme.CREAM],
	]
	for s in stats:
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 0)
		box.add_child(NoirTheme.text(s[1], 20, NoirTheme.CREAM_DIM))
		var value := NoirTheme.text("", 30, s[2])
		box.add_child(value)
		_status_labels[s[0]] = value
		grid.add_child(box)
	return panel


func _refresh_status() -> void:
	var gs := GameState
	_status_labels["cash"].text = Economy.format_cash(gs.cash)
	_status_labels["health"].text = "%d/%d" % [gs.health, gs.max_health]
	_status_labels["level"].text = str(gs.level)
	_status_labels["energy"].text = "%d/%d" % [gs.energy, gs.max_energy]
	_status_labels["stamina"].text = "%d/%d" % [gs.stamina, gs.max_stamina]
	_status_labels["xp"].text = "%d/%d" % [gs.xp, Economy.xp_to_next(gs.level)]


## Swaps the content area to the given tab.
func show_tab(id: String) -> void:
	_current_tab = id
	for child in _content.get_children():
		child.queue_free()
	if id == "home":
		_build_home()
	else:
		_build_placeholder(_tab_by_id(id))
	# Quick fade-in so screen changes feel smooth.
	_content.modulate.a = 0.0
	create_tween().tween_property(_content, "modulate:a", 1.0, 0.15)


func _build_home() -> void:
	for tab in TABS:
		if tab.id == "home":
			continue
		_content.add_child(_menu_row(tab))


## One big tappable menu row: title, subtitle and keyboard hint.
func _menu_row(tab: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 104)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(show_tab.bind(tab.id))

	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 24
	row.offset_right = -24
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)

	var title := NoirTheme.heading(tab.title, 38, NoirTheme.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	texts.add_child(title)
	texts.add_child(NoirTheme.text(tab.sub, 24, NoirTheme.CREAM_DIM))

	# Keyboard hint (only on desktop; phones have no number keys).
	var key_hint := NoirTheme.text(OS.get_keycode_string(tab.key), 26, NoirTheme.GOLD_DIM)
	key_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	key_hint.visible = not OS.has_feature("mobile")
	row.add_child(key_hint)
	for c in [title, key_hint]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b


func _build_placeholder(tab: Dictionary) -> void:
	var title := NoirTheme.heading(tab.title, 64)
	_content.add_child(title)
	var sub := NoirTheme.text(tab.sub, 30, NoirTheme.CREAM)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(sub)
	var soon := NoirTheme.text("Opens in Stage %d. The family is working on it." % tab.stage, 26, NoirTheme.CREAM_DIM)
	soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	soon.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(soon)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 40)
	_content.add_child(spacer)

	var back := Button.new()
	back.text = "Back  (Esc)"
	back.custom_minimum_size = Vector2(0, 96)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_override("font", NoirTheme.HEADING_FONT)
	back.add_theme_font_size_override("font_size", 36)
	back.pressed.connect(show_tab.bind("home"))
	_content.add_child(back)


func _tab_by_id(id: String) -> Dictionary:
	for tab in TABS:
		if tab.id == id:
			return tab
	return TABS[0]


## Windows keyboard shortcuts: 1-9 and 0/P switch tabs, Enter repeats the
## last mission, Esc/Backspace goes home. Android's back button also goes home.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.keycode
		for tab in TABS:
			if key == tab.key:
				show_tab(tab.id)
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
	_toast.text = message
	var tw := create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.5)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.4)
