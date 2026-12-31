class_name Hud extends CanvasLayer
## All on-screen panels, built in code with one shared theme.

signal intake_done(answer: String, quote: int)  ## "today", "tomorrow" or "no", and the price without the same-day extra
signal panel_closed
signal test_pressed
signal lens_pressed
signal leave_pressed
signal restart_pressed
signal next_day_pressed
signal continue_pressed
signal ordered(id: String, count: int)

const CORNER := Vector2(210, 100)  ## room taken by the clock and the money
const GOLD := Color("ffc22b")
const CREAM := Color("ffffff")
const PANEL := Color("14223c")
const RIBBON := Color("1f63d8")

var _theme := Theme.new()
var _heading := SystemFont.new()
var _root := Control.new()
var _cash: Label
var _clock: Label
var _day: Label
var _prompt: Label
var _ribbon: PanelContainer
var _cross: Control
var _jobs: Label
var _jobs_box: Control
var _toast: Label
var _toast_box: PanelContainer
var _toast_tween: Tween
var _bench: Control
var _bench_text: Label
var _bench_title: Label
var _lens: Button  ## only there once the shop owns the magnifier lamp
var _scrolled := 0  ## how far down the stock list was before it was rebuilt
var _spoken := false  ## the message on screen is something a customer said
var _toast_at := 0
var _news: Label  ## the same messages inside the computer, which would cover them otherwise
var modal: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_make_theme()
	_root.theme = _theme
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var top := _box(Control.PRESET_TOP_RIGHT)
	_cash = _label(top, "", 36, Color("ffffff"), true)
	_cash.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var when := _box(Control.PRESET_TOP_LEFT)
	_day = _label(when, "", 18, GOLD, true)
	_clock = _label(when, "", 30, CREAM, true)
	var left := _box(Control.PRESET_TOP_LEFT)
	_jobs_box = left.get_parent()
	_jobs_box.position.y = 124
	_jobs = _label(left, "", 16, CREAM)
	_cross = ColorRect.new()
	_cross.color = Color(1, 0.94, 0.8, 0.9)
	_cross.size = Vector2(5, 5)
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_cross)
	_cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_ribbon = PanelContainer.new()
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cloth := _style(Color(RIBBON, 0.95), GOLD, 9)
	cloth.set_corner_radius_all(3)
	cloth.border_width_left = 0
	cloth.border_width_right = 0
	cloth.set_border_width_all(1)
	cloth.content_margin_left = 30
	cloth.content_margin_right = 30
	_ribbon.add_theme_stylebox_override("panel", cloth)
	_root.add_child(_ribbon)
	_prompt = _label(_ribbon, "", 19, CREAM, true)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# A little gold star at each end.
	_ribbon.draw.connect(func() -> void:
		for x in [0.0, _ribbon.size.x]:
			var star := PackedVector2Array()
			for i in 8:
				star.append(Vector2(x, _ribbon.size.y / 2) + Vector2.UP.rotated(i * PI / 4) * (9.0 if i % 2 == 0 else 3.2))
			_ribbon.draw_colored_polygon(star, Color("ffc22b")))
	_ribbon.visible = false
	_toast_box = _box(Control.PRESET_CENTER_TOP).get_parent()
	_toast = _label(_toast_box.get_child(0), "", 19, CREAM)
	_toast_box.modulate.a = 0
	_build_bench()
	Shop.changed.connect(_refresh_cash)
	_refresh_cash()


func toast_showing() -> bool:
	return _toast_box.modulate.a > 0.01


func set_prompt(text: String) -> void:
	if _prompt.text == text:
		return
	_prompt.text = text
	_ribbon.visible = text != ""
	_ribbon.reset_size()
	_ribbon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 70)
	_ribbon.queue_redraw()


func set_clock(text: String) -> void:
	var parts := text.split("   ")
	_day.text = parts[0].to_upper()
	_clock.text = parts[1]


func set_jobs(text: String) -> void:
	if _jobs.text != text:
		_jobs.text = text
		_jobs_box.reset_size()


func _place_toast() -> void:
	_toast_box.reset_size()
	_toast_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 16)


## "spoken" is for a customer's words, which go away once somebody else is at the counter.
func toast(text: String, seconds := 4.5, spoken := false) -> void:
	_spoken = spoken
	_toast_at = Time.get_ticks_msec()
	_toast.text = text
	_place_toast()
	if is_instance_valid(_news):
		_news.text = text
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast_box, "modulate:a", 1.0, 0.15)
	_toast_tween.tween_interval(seconds)
	_toast_tween.tween_property(_toast_box, "modulate:a", 0.0, 0.5)


## For something that happens by itself: goes under the message on screen instead of replacing it.
func add_toast(text: String, seconds := 4.5) -> void:
	toast(_toast.text + "\n" + text if toast_showing() else text, seconds)


func clear_spoken(at_least := 0.0) -> void:
	if _spoken and Time.get_ticks_msec() - _toast_at >= at_least * 1000.0:
		_spoken = false
		_toast_tween.kill()
		_toast_box.modulate.a = 0.0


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
	_lens = _button(row, "Magnifier (F)", func() -> void: lens_pressed.emit())
	_button(row, "Test it", func() -> void: test_pressed.emit())
	_button(row, "Step away", func() -> void: leave_pressed.emit())


func show_bench(title: String) -> void:
	_bench.visible = true
	_jobs_box.visible = false
	_bench_title.text = title + ("   (A and D turn the mat, the mouse wheel moves closer)" if Shop.has("swivel") else "")
	_lens.visible = Shop.has("lamp")
	_cross.visible = false
	set_prompt("")


func bench_say(text: String, tone: String) -> void:
	_bench_text.text = text
	_bench_text.add_theme_color_override("font_color", {"good": Color("8ff0a8"), "bad": Color("ff9d86")}.get(tone, CREAM))


func hide_bench() -> void:
	_bench.visible = false
	_jobs_box.visible = true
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
	_jobs_box.visible = false
	set_prompt("")
	return v


func close_modal() -> void:
	if modal:
		modal.queue_free()
		modal = null
	_news = null
	_toast_box.visible = true
	_cross.visible = true
	_jobs_box.visible = not _bench.visible


## The customer explains the problem; the player looks closer, names a price or refuses.
func show_intake(info: Dictionary, rush := 1.0, missed := 1.0, full := "", late := false, due := "8:00 PM") -> void:
	var v := _open(480)
	# Off to the right, so the customer stays in view.
	modal.anchor_left = 0.58
	_label(v, info.name, 26, GOLD, true)
	var line := _wrap(v, "\"%s\"" % info.line, 18)
	_label(v, info.device_name, 20, GOLD, true)
	var clue := _wrap(v, "You have not looked at it closely yet.", 16)
	clue.modulate.a = 0.7
	var warning := _wrap(v, "This might be stolen. If you repair it, the police can fine you.", 16)
	warning.add_theme_color_override("font_color", Color("ff9d86"))
	warning.visible = false
	var police := Button.new()
	police.visible = false
	_button(v, "Look closer", func() -> void:
		clue.text = info.clue
		clue.modulate.a = 1.0
		info.looked = true
		warning.visible = info.get("stolen", false)
		police.visible = warning.visible)
	var fair: Array = info.fair
	_label(v, "Fair price: $%d to $%d     Parts: %s" % [fair[0], fair[1], info.parts], 16, CREAM)
	var price := _label(v, "", 24, GOLD, true)
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var slider := HSlider.new()
	slider.min_value = 5
	slider.max_value = fair[1] * 2
	slider.custom_minimum_size.y = 26
	v.add_child(slider)
	var tried := [false]
	var offer := func(answer: String) -> void:
		var q := int(slider.value)
		if q <= info.budget:
			intake_done.emit(answer, q)
		elif not tried[0]:
			tried[0] = true
			Sfx.play("bad")
			line.text = "\"$%d? That's too steep. I could stretch to about $%d.\"" % [q, info.budget]
		else:
			intake_done.emit("no", -1)
	var today := _button(v, "", offer.bind("today"))
	var tomorrow := _button(v, "", offer.bind("tomorrow"))
	var risk := _label(v, "", 15, CREAM)
	risk.modulate.a = 0.8
	var show_price := func(x: float) -> void:
		price.text = "Your price: $%d" % int(x)
		today.text = "I can do that today by %s, for $%d" % [due, roundi(int(x) * rush)]
		tomorrow.text = "That will be done tomorrow, for $%d" % int(x)
		risk.text = "Promised today but not done by %s: $%d and no tip." % [due, roundi(int(x) * missed)]
	slider.value_changed.connect(show_price)
	slider.value = (fair[0] + fair[1]) / 2
	show_price.call(slider.value)
	today.visible = not late  # the shop has already closed
	risk.visible = not late and info.get("only", "") != "tomorrow"
	if not late and info.has("only"):
		(tomorrow if info.only == "today" else today).disabled = true
		var why := _wrap(v, "\"I need it back today.\"" if info.only == "today" else "\"I can't wait here. I'll come back tomorrow.\"", 16)
		why.add_theme_color_override("font_color", GOLD)
	if full != "":
		today.disabled = true
		tomorrow.disabled = true
		_wrap(v, full, 16).add_theme_color_override("font_color", Color("ff9d86"))
	_button(v, "Turn it away", func() -> void: intake_done.emit("no", 0))
	police.text = "Hand it to the police"
	police.pressed.connect(func() -> void: intake_done.emit("police", 0))
	v.add_child(police)


## An officer names a fine. The answer comes back through intake_done, as "pay" or "dispute".
func show_fine(title: String, text: String, fine: int) -> void:
	var v := _open(480)
	modal.anchor_left = 0.58
	_label(v, title, 26, GOLD, true)
	_wrap(v, text, 18)
	_button(v, "Pay the fine ($%d)" % fine, func() -> void: intake_done.emit("pay", fine))
	_button(v, "Dispute it", func() -> void: intake_done.emit("dispute", fine))


func show_message(title: String, text: String, button := "OK") -> void:
	var v := _open(480)
	modal.anchor_left = 0.58
	_label(v, title, 26, GOLD, true)
	_wrap(v, text, 18)
	_button(v, button, func() -> void: panel_closed.emit())


func show_computer(tab := "shelf") -> void:
	var v := _open(840)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	v.add_child(tabs)
	for t in [["shelf", "Shelf items"], ["parts", "Repair parts"], ["upgrades", "Shop upgrades"], ["move", "Bigger shops"]]:
		var b := _button(tabs, t[1], show_computer.bind(t[0]))
		b.disabled = t[0] == tab
	var till := _label(tabs, "Till: $%d" % Shop.cash, 20, GOLD, true)
	till.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	till.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_watch(till, func() -> void: till.text = "Till: $%d" % Shop.cash)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 8)
	scroll.add_child(rows)
	if tab == "upgrades":
		_upgrade_rows(rows)
	elif tab == "move":
		_place_rows(rows)
	else:
		_stock_rows(rows, tab)
	# As tall as the list, up to what the window has room for.
	var fit := func() -> void: scroll.custom_minimum_size.y = minf(rows.get_combined_minimum_size().y, _root.size.y - 262.0)
	rows.minimum_size_changed.connect(fit)
	_root.resized.connect(fit)
	scroll.tree_exiting.connect(func() -> void: _root.resized.disconnect(fit))
	fit.call()
	var back_to := _scrolled if tab == "upgrades" else 0
	_scrolled = 0
	if back_to > 0:
		scroll.set_deferred.call_deferred("scroll_vertical", back_to)
	scroll.get_v_scroll_bar().value_changed.connect(func(x: float) -> void: _scrolled = int(x))
	_news = _wrap(v, _toast.text if toast_showing() and not _spoken else "", 17)
	_news.custom_minimum_size.y = 52
	_news.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_news.add_theme_color_override("font_color", Color("8ff0a8"))
	_toast_box.visible = false
	_button(v, "Done", func() -> void: panel_closed.emit())


func _stock_rows(v: VBoxContainer, tab: String) -> void:
	var walled := tab == "parts" and Shop.has("parts_wall")
	_wrap(v, ("Orders arrive by express courier right away." if Shop.has("express") else "Orders arrive by courier in about ten seconds.") + (" These are only for customers. Repairs use the parts on the next tab." if tab == "shelf" else " These are only for your repairs, and live on the workroom shelves." if tab == "parts" else "") + (" The parts wall orders more by itself when you have fewer than the number you set. Zero turns it off." if walled else ""), 16)
	var grid := GridContainer.new()
	grid.columns = 7 if tab == "shelf" or walled else 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 3)
	v.add_child(grid)
	for h in ["Item", "In stock", "", "", "Keep at least" if walled else "Shelf price", "", ""].slice(0, grid.columns):
		_label(grid, h, 15, GOLD)
	for id in Shop.ITEMS:
		var item: Dictionary = Shop.ITEMS[id]
		if item.tab != tab or not Shop.available(item):
			continue
		_label(grid, item.name, 18, CREAM).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var count := _label(grid, str(Shop.stock[id]), 18, CREAM)
		_watch(count, func() -> void: count.text = str(Shop.stock[id]))
		_button(grid, "Order 1 for $%d" % item.cost, func() -> void: ordered.emit(id, 1))
		if item.cost <= 20:
			_button(grid, "5 for $%d" % (item.cost * 5), func() -> void: ordered.emit(id, 5))
		else:
			_label(grid, "", 18, CREAM)
		if tab == "shelf":
			var price := _label(grid, "$%d" % Shop.prices[id], 18, CREAM)
			_watch(price, func() -> void: price.text = "$%d" % Shop.prices[id])
			_button(grid, " - ", func() -> void: Shop.set_price(id, Shop.prices[id] - 1))
			_button(grid, " + ", func() -> void: Shop.set_price(id, Shop.prices[id] + 1))
		elif walled:
			var least := _label(grid, str(Shop.keep.get(id, 0)), 18, CREAM)
			_watch(least, func() -> void: least.text = str(Shop.keep.get(id, 0)))
			_button(grid, " - ", func() -> void: Shop.set_keep(id, Shop.keep.get(id, 0) - 1))
			_button(grid, " + ", func() -> void: Shop.set_keep(id, Shop.keep.get(id, 0) + 1))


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
			b.text = "Needs more space" if Shop.place < u.get("place", 0) else "Locked"
		refresh.call()
		_watch(b, refresh)


## Where the shop can move to. Everything comes along, overnight.
func _place_rows(v: VBoxContainer) -> void:
	_wrap(v, "Move the whole shop to a new part of the city. All your money, stock, parts, upgrades, helpers and unfinished repairs come with you. The movers work overnight, so you open there the next morning.", 16)
	for i in range(1, Places.ALL.size()):
		var p: Dictionary = Places.ALL[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		v.add_child(row)
		var pic := TextureRect.new()
		pic.texture = load("res://assets/store/place_%d.jpg" % i)
		pic.custom_minimum_size = Vector2(256, 144)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		row.add_child(pic)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(words)
		_label(words, "%s  (%s)" % [p.name, p.size.to_lower()], 21, GOLD, true)
		_wrap(words, p.text, 16)
		_label(words, "Rent is $%d a day more than on Fig Street." % p.rent, 15, CREAM)
		var b := _button(words, "Move here for $%d" % p.price, func() -> void:
			if Shop.buy_place(i):
				Sfx.play("good")
				show_computer("move"))
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		if Shop.place == i:
			b.text = "You are here"
		elif Shop.place > i:
			b.text = "You have outgrown this"
		elif Shop.moving_to == i:
			b.text = "The movers come tonight"
		var refresh := func() -> void: b.disabled = Shop.place >= i or Shop.moving_to >= 0 or Shop.cash < p.price
		refresh.call()
		_watch(b, refresh)


## Calls back on every shop change for as long as the control exists.
func _watch(c: Control, update: Callable) -> void:
	Shop.changed.connect(update)
	c.tree_exiting.connect(func() -> void: Shop.changed.disconnect(update))


## The rules that cost money, before the first customer walks in.
func show_welcome() -> void:
	var v := _open(620)
	_label(v, "Welcome to Fig Tree Electronics Repair", 28, GOLD, true)
	_wrap(v, "Agree a price at the counter, fix the device at the workbench behind you or the one in the workroom, then hand it back. New customers ring the bell.", 18)
	for r in [["Flip the sign to open.", "The clock runs from 8 AM, and the door locks itself at 8 PM."],
			["Watch the bar over their head.", "New customers leave if nobody serves them in time."],
			["Today or tomorrow?", "Today pays more, but it is due within four hours. Miss that and you lose the tip and some of the price."],
			["Test only when you are ready.", "One failed test halves your tip. Two lose it."],
			["Look closer before you agree.", "Some things are stolen. Repair one and an officer comes to fine you."],
			["Mind the rent.", "$%d is due when you finish the day in the day book." % Shop.rent()]]:
		_label(v, r[0], 19, GOLD, true)
		_wrap(v, r[1], 17)
	_button(v, "Let's go", func() -> void: panel_closed.emit())


func show_start() -> void:
	var v := _open(520)
	_label(v, "Fig Tree Electronics Repair", 30, GOLD, true)
	_wrap(v, "Your shop is waiting where you left it.", 18)
	_button(v, "Continue", func() -> void: continue_pressed.emit())
	_button(v, "New game (replaces your save at the end of day 1)", func() -> void: panel_closed.emit())


## The day book: what came in, what went out and what is left.
func show_summary() -> void:
	var s := Shop.stats
	var v := _open(680)
	_label(v, "End of day %d" % Shop.day, 30, GOLD, true)
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 44)
	v.add_child(sides)
	_sum(sides, "Money in", [["Repairs (%d)" % Shop.jobs_done, s.repairs], ["Tips", s.tips], ["Shelf sales", s.sales], ["Arcade", s.arcade], ["Vending machine", s.vending], ["Police rewards", s.rewards]], 1)
	_sum(sides, "Money out", [["Stock ordered", s.orders], ["Rent", Shop.rent()], ["Shop upgrades", s.upgrades], ["Moving", s.moving], ["Wages" if Shop.has("helper_2") else "Sam's wages", Shop.wages()], ["Fines", s.fines]], -1)
	var net := Shop.net()
	var profit := _label(v, ("Profit today: $%d" if net >= 0 else "Loss today: $%d") % absi(net), 26, Color("8ff0a8") if net >= 0 else Color("ff9d86"), true)
	profit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label(v, "Money in the till: $%d" % Shop.cash, 20, GOLD, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var left := Shop.overnight.size()
	var extra: Array[String] = []
	if left > 0:
		extra.append("%d %s to be collected tomorrow, %d still to repair." % [left, "device" if left == 1 else "devices", Shop.overnight.filter(func(d: Dictionary) -> bool: return not d.done).size()])
	if Shop.moving_to > Shop.place:
		extra.append("The movers are here. Tomorrow you open at %s, with everything you own." % Places.ALL[Shop.moving_to].name)
	if Shop.lost > 0:
		extra.append("%d %s gave up waiting." % [Shop.lost, "customer" if Shop.lost == 1 else "customers"])
	for n in extra + Shop.notes:
		_wrap(v, n, 16)
	_button(v, "Start day %d" % (Shop.day + 1), func() -> void: next_day_pressed.emit())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)
	_label(row, "The game is saved.", 15, CREAM).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(row, "Start over from day 1", func() -> void: restart_pressed.emit())
	if not OS.has_feature("web"):
		_button(row, "Quit", func() -> void: get_tree().quit())


## One side of the day book. Leaves out empty lines, except the first two.
func _sum(parent: Node, title: String, rows: Array, direction: int) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 20)
	parent.add_child(grid)
	_label(grid, title, 21, GOLD, true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var total := 0
	for r in rows:
		total += r[1]
	var colour := Color("8ff0a8") if direction > 0 else Color("ff9d86")
	_label(grid, "$%d" % total, 21, colour, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in rows.size():
		if rows[i][1] != 0 or i < 2:
			_label(grid, rows[i][0], 17, CREAM)
			_label(grid, "$%d" % rows[i][1], 17, CREAM).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func show_pause() -> void:
	var v := _open(420)
	_label(v, "Paused", 28, GOLD, true)
	_wrap(v, "WASD to walk, mouse%s to look, E or left click to use things. At the bench: left click to work, right click or R to turn a part, F for the magnifier if you own it, Tab for the job list, Esc to step away." % (" or arrow keys" if OS.has_feature("web") else ""), 16)
	_button(v, "Resume", func() -> void: panel_closed.emit())
	if not OS.has_feature("web"):
		_button(v, "Quit game", func() -> void: get_tree().quit())


## --- Helpers ---

func _box(preset: Control.LayoutPreset, bare := false) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bare:
		pc.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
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
	_heading.font_names = PackedStringArray(["Segoe UI", "Open Sans", "sans-serif"])
	_heading.font_weight = 800
	_theme.default_font_size = 18
	_theme.set_stylebox("panel", "PanelContainer", _style(Color(PANEL, 0.95), Color("3f7cf0"), 12))
	_theme.set_stylebox("normal", "Button", _style(Color("ffc22b"), Color("ffdd7a"), 7))
	_theme.set_stylebox("hover", "Button", _style(Color("ffd45f"), Color("ffffff"), 7))
	_theme.set_stylebox("pressed", "Button", _style(Color("e0a51c"), Color("ffdd7a"), 7))
	_theme.set_stylebox("disabled", "Button", _style(Color("26375a"), Color("3a5180"), 7))
	_theme.set_color("font_disabled_color", "Button", Color("93a5c9"))
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		_theme.set_color(c, "Button", Color("14223c"))
