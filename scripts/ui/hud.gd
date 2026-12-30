class_name Hud extends CanvasLayer
## All on-screen panels, built in code with one shared theme.

signal intake_done(accepted: bool, quote: int)
signal panel_closed
signal test_pressed
signal leave_pressed
signal restart_pressed
signal next_day_pressed
signal continue_pressed
signal ordered(id: String)

const GOLD := Color("e8b25a")
const CREAM := Color("fff0cf")
const PANEL := Color("231a35")

var _theme := Theme.new()
var _heading := SystemFont.new()
var _root := Control.new()
var _cash: Label
var _clock: Label
var _prompt: Label
var _cross: Control
var _jobs: Label
var _toast: Label
var _toast_box: PanelContainer
var _toast_tween: Tween
var _bench: Control
var _bench_text: Label
var _bench_title: Label
var modal: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_make_theme()
	_root.theme = _theme
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var top := _box(Control.PRESET_TOP_RIGHT)
	_cash = _label(top, "", 26, GOLD, true)
	_clock = _label(top, "", 16, CREAM)
	_cash.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var left := _box(Control.PRESET_TOP_LEFT)
	_jobs = _label(left, "", 16, CREAM)
	left.get_parent().resized.connect(func() -> void: _place_toast.call_deferred())
	_cross = ColorRect.new()
	_cross.color = Color(1, 0.94, 0.8, 0.9)
	_cross.size = Vector2(5, 5)
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_cross)
	_cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_prompt = _label(_root, "", 20, CREAM)
	_prompt.add_theme_constant_override("outline_size", 8)
	_prompt.add_theme_color_override("font_outline_color", PANEL)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.set_anchors_preset(Control.PRESET_CENTER)
	_prompt.offset_left = -300
	_prompt.offset_right = 300
	_prompt.offset_top = 40
	_toast_box = _box(Control.PRESET_CENTER_TOP).get_parent()
	_toast = _label(_toast_box.get_child(0), "", 19, CREAM)
	_toast_box.modulate.a = 0
	_build_bench()
	Shop.changed.connect(_refresh_cash)
	_refresh_cash()


func set_prompt(text: String) -> void:
	_prompt.text = text


func set_clock(text: String) -> void:
	_clock.text = text


func set_jobs(text: String) -> void:
	_jobs.text = text


## Top middle, or further right when the job list is wide.
func _place_toast() -> void:
	_toast_box.reset_size()
	_toast_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 16)
	var list: Control = _jobs
	while list.get_parent() is Control and not list is PanelContainer:
		list = list.get_parent()
	_toast_box.global_position.x = maxf(_toast_box.global_position.x, list.get_global_rect().end.x + 12.0)


func toast(text: String, seconds := 4.5) -> void:
	_toast.text = text
	_place_toast()
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast_box, "modulate:a", 1.0, 0.15)
	_toast_tween.tween_interval(seconds)
	_toast_tween.tween_property(_toast_box, "modulate:a", 0.0, 0.5)


func _refresh_cash() -> void:
	_cash.text = "$%d" % Shop.cash


## --- Repair bench overlay ---

func _build_bench() -> void:
	_bench = Control.new()
	_bench.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bench.visible = false
	_root.add_child(_bench)
	var pc := PanelContainer.new()
	pc.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 20)
	pc.offset_top = -112
	_bench.add_child(pc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	pc.add_child(row)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	_bench_title = _label(texts, "", 20, GOLD, true)
	_bench_text = _label(texts, "", 18, CREAM)
	_bench_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(row, "Test it", func() -> void: test_pressed.emit())
	_button(row, "Step away", func() -> void: leave_pressed.emit())


func show_bench(title: String) -> void:
	_bench.visible = true
	_bench_title.text = title
	_cross.visible = false
	set_prompt("")


func bench_say(text: String, tone: String) -> void:
	_bench_text.text = text
	_bench_text.add_theme_color_override("font_color", {"good": Color("8ff0a8"), "bad": Color("ff9d86")}.get(tone, CREAM))


func hide_bench() -> void:
	_bench.visible = false
	_cross.visible = true


## --- Pop-up panels ---

func _open(width: float) -> VBoxContainer:
	close_modal()
	modal = CenterContainer.new()
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(modal)
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = width
	modal.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	_cross.visible = false
	set_prompt("")
	return v


func close_modal() -> void:
	if modal:
		modal.queue_free()
		modal = null
	_cross.visible = true


## The customer explains the problem; the player looks closer, names a price or refuses.
func show_intake(info: Dictionary) -> void:
	var v := _open(480)
	# Off to the right, so the customer stays in view.
	modal.anchor_left = 0.58
	_label(v, info.name, 26, GOLD, true)
	var line := _wrap(v, "\"%s\"" % info.line, 18)
	_label(v, info.device_name, 20, GOLD, true)
	var clue := _wrap(v, "You have not looked at it closely yet.", 16)
	clue.modulate.a = 0.7
	_button(v, "Look closer", func() -> void:
		clue.text = info.clue
		clue.modulate.a = 1.0)
	var fair: Array = info.fair
	_label(v, "Fair price: $%d to $%d     Parts: %s" % [fair[0], fair[1], info.parts], 16, CREAM)
	var price := _label(v, "", 24, GOLD, true)
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var slider := HSlider.new()
	slider.min_value = 5
	slider.max_value = fair[1] * 2
	slider.custom_minimum_size.y = 26
	slider.value_changed.connect(func(x: float) -> void: price.text = "Your price: $%d" % int(x))
	v.add_child(slider)
	slider.value = (fair[0] + fair[1]) / 2
	price.text = "Your price: $%d" % int(slider.value)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)
	var tried := [false]
	_button(row, "Offer to fix it", func() -> void:
		var q := int(slider.value)
		if q <= info.budget:
			intake_done.emit(true, q)
		elif not tried[0]:
			tried[0] = true
			Sfx.play("bad")
			line.text = "\"$%d? That's too steep. I could stretch to about $%d.\"" % [q, info.budget]
		else:
			intake_done.emit(false, -1))
	_button(row, "Turn it away", func() -> void: intake_done.emit(false, 0))


func show_message(title: String, text: String, button := "OK") -> void:
	var v := _open(480)
	modal.anchor_left = 0.58
	_label(v, title, 26, GOLD, true)
	_wrap(v, text, 18)
	_button(v, button, func() -> void: panel_closed.emit())


func show_computer(tab := "shelf") -> void:
	var v := _open(740)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	v.add_child(tabs)
	for t in [["shelf", "Shelf items"], ["parts", "Repair parts"], ["upgrades", "Shop upgrades"]]:
		var b := _button(tabs, t[1], show_computer.bind(t[0]))
		b.disabled = t[0] == tab
	var till := _label(tabs, "Till: $%d" % Shop.cash, 20, GOLD, true)
	till.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	till.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_watch(till, func() -> void: till.text = "Till: $%d" % Shop.cash)
	if tab == "upgrades":
		_upgrade_rows(v)
	else:
		_stock_rows(v, tab)
	_button(v, "Done", func() -> void: panel_closed.emit())


func _stock_rows(v: VBoxContainer, tab: String) -> void:
	_wrap(v, "Orders arrive by courier in about ten seconds." + (" Shelf batteries are the same ones you use in repairs." if tab == "shelf" else ""), 16)
	var grid := GridContainer.new()
	grid.columns = 6 if tab == "shelf" else 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 5)
	v.add_child(grid)
	for h in ["Item", "In stock", "", "Shelf price", "", ""].slice(0, grid.columns):
		_label(grid, h, 15, GOLD)
	for id in Shop.ITEMS:
		var item: Dictionary = Shop.ITEMS[id]
		if item.tab != tab or not Shop.available(item):
			continue
		_label(grid, item.name, 18, CREAM).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var count := _label(grid, str(Shop.stock[id]), 18, CREAM)
		_watch(count, func() -> void: count.text = str(Shop.stock[id]))
		_button(grid, "Order 1 for $%d" % item.cost, func() -> void: ordered.emit(id))
		if tab == "shelf":
			var price := _label(grid, "$%d" % Shop.prices[id], 18, CREAM)
			_watch(price, func() -> void: price.text = "$%d" % Shop.prices[id])
			_button(grid, " - ", func() -> void: Shop.set_price(id, Shop.prices[id] - 1))
			_button(grid, " + ", func() -> void: Shop.set_price(id, Shop.prices[id] + 1))


func _upgrade_rows(v: VBoxContainer) -> void:
	for id in Shop.UPGRADES:
		var u: Dictionary = Shop.UPGRADES[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		v.add_child(row)
		var n := _label(row, u.name, 18, GOLD)
		n.custom_minimum_size.x = 210
		_wrap(row, u.text, 16).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var b := _button(row, "Buy for $%d" % u.cost, func() -> void:
			if Shop.buy_upgrade(id):
				Sfx.play("good")
				show_computer("upgrades"))
		b.custom_minimum_size.x = 130
		var refresh := func() -> void: b.disabled = Shop.has(id) or not Shop.available(u) or Shop.cash < u.cost
		if Shop.has(id):
			b.text = "Owned"
		elif not Shop.available(u):
			b.text = "Locked"
		refresh.call()
		_watch(b, refresh)


## Calls back on every shop change for as long as the control exists.
func _watch(c: Control, update: Callable) -> void:
	Shop.changed.connect(update)
	c.tree_exiting.connect(func() -> void: Shop.changed.disconnect(update))


func show_start() -> void:
	var v := _open(460)
	_label(v, "Fig Electronics Repair", 30, GOLD, true)
	_wrap(v, "Your shop is waiting where you left it.", 18)
	_button(v, "Continue", func() -> void: continue_pressed.emit())
	_button(v, "New game (replaces your save at the end of day 1)", func() -> void: panel_closed.emit())


func show_summary() -> void:
	var s := Shop.stats
	var v := _open(520)
	_label(v, "End of day %d" % Shop.day, 30, GOLD, true)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	v.add_child(grid)
	var rows := [["Jobs (%d)" % Shop.jobs_done, s.repairs], ["Tips", s.tips], ["Shelf sales", s.sales]]
	if s.arcade > 0:
		rows.append(["Arcade", s.arcade])
	rows.append(["Stock ordered", -s.orders])
	for r in [["Shop upgrades", -s.upgrades], ["Refunds", -s.refunds], ["Fines", -s.fines], ["Sam's wages", -Shop.wages()]]:
		if r[1] < 0:
			rows.append(r)
	rows.append(["Rent", -Shop.rent()])
	rows.append(["Today's total", Shop.net()])
	for r in rows:
		var last: bool = r[0] == "Today's total"
		_label(grid, r[0], 22 if last else 18, GOLD if last else CREAM, last).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var n := _label(grid, ("-$%d" if r[1] < 0 else "$%d") % absi(r[1]), 22 if last else 18, Color("ff9d86") if r[1] < 0 else Color("8ff0a8"))
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for n in Shop.notes:
		_wrap(v, n, 16)
	_label(v, "Money in the till: $%d" % Shop.cash, 20, GOLD, true)
	_wrap(v, "The game is saved. Spend your money on upgrades at the computer tomorrow.", 15)
	_button(v, "Open up for day %d" % (Shop.day + 1), func() -> void: next_day_pressed.emit())
	_button(v, "Start over from day 1", func() -> void: restart_pressed.emit())
	_button(v, "Quit", func() -> void: get_tree().quit())


func show_pause() -> void:
	var v := _open(420)
	_label(v, "Paused", 28, GOLD, true)
	_wrap(v, "WASD to walk, mouse to look, E or left click to use things. At the bench: left click to work, right click or R to turn a part, Esc to step away.", 16)
	_button(v, "Resume", func() -> void: panel_closed.emit())
	_button(v, "Quit game", func() -> void: get_tree().quit())


## --- Helpers ---

func _box(preset: Control.LayoutPreset) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	pc.add_child(v)
	_root.add_child(pc)
	pc.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, 16)
	pc.grow_horizontal = {Control.PRESET_TOP_RIGHT: Control.GROW_DIRECTION_BEGIN, Control.PRESET_CENTER_TOP: Control.GROW_DIRECTION_BOTH}.get(preset, Control.GROW_DIRECTION_END)
	return v


func _label(parent: Node, text: String, size: int, color: Color, heading := false) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if heading:
		l.add_theme_font_override("font", _heading)
	parent.add_child(l)
	return l


func _wrap(parent: Node, text: String, size: int) -> Label:
	var l := _label(parent, text, size, CREAM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(parent: Node, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: Sfx.play("click"))
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _style(bg: Color, border: Color, pad: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(6)
	s.content_margin_left = pad * 1.4
	s.content_margin_right = pad * 1.4
	s.content_margin_top = pad
	s.content_margin_bottom = pad
	return s


func _make_theme() -> void:
	_heading.font_names = PackedStringArray(["Georgia", "DejaVu Serif", "serif"])
	_heading.font_weight = 700
	_theme.default_font_size = 18
	_theme.set_stylebox("panel", "PanelContainer", _style(Color(PANEL, 0.93), GOLD, 12))
	_theme.set_stylebox("normal", "Button", _style(Color("1f6b63"), Color("49ab94"), 7))
	_theme.set_stylebox("hover", "Button", _style(Color("2c8a7f"), GOLD, 7))
	_theme.set_stylebox("pressed", "Button", _style(Color("174f49"), GOLD, 7))
	_theme.set_stylebox("disabled", "Button", _style(Color("3a3150"), Color("5b4a78"), 7))
	_theme.set_color("font_disabled_color", "Button", Color("a99fc0"))
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		_theme.set_color(c, "Button", CREAM)
