extends TestDriver
## Opening by the sign, the timer, today or tomorrow, closing at eight, the evening, the day book and the morning after.
## godot --path . res://tests/new_day.tscn -- new_day [screenshot folder]


func run_test() -> void:
	open_up = false
	Shop.day = 3
	Shop.cash = 500
	for id in Shop.stock:
		Shop.stock[id] = 6
	open_shop()
	main.visitors = [_guest("Ann", "remote"), _guest("Bob", "robot"), _guest("Cat", "stereo"), _guest("Dan", "remote"), _guest("Eve", "remote")]
	await _morning()
	await _timer()
	await _deals()
	await _closing()
	await _evening()
	await _day_after()
	await _due()
	await _rack_limit()
	finish()


func _guest(who: String, device: String) -> Dictionary:
	var g := Guests._person(main.rng)
	g.merge({"id": who, "name": who, "purpose": "repair", "device": device, "device_name": device + " of " + who, "line": "Hello.", "clue": "", "parts": "", "fair": [40, 60], "budget": 100, "thanks": "Thanks."}, true)
	return g


func _job(who: String) -> RepairJob:
	for j: RepairJob in main.jobs:
		if j.info.id == who:
			return j
	return null


func _morning() -> void:
	await wait(1.5)
	check(main.minutes == 8 * 60 and main.people.is_empty() and main.room.door_sign.text == "CLOSED", "closed at 8 AM: no clock, no customers")
	await stand(Vector3(-2.5, 0.02, 2.3), Vector3(-2.52, 1.6, 3.6))
	check(main.player.target != null and main.player.target.prompt.call() == "Flip the sign to OPEN", "the sign can be flipped")
	await key(KEY_E)
	await wait(3.0)
	check(main.open and main.minutes > 8 * 60 and main.room.door_sign.text == "OPEN", "the sign opens the shop and starts the clock")


func _timer() -> void:
	if not await front("Ann"):
		return
	var c: Customer = main.line[0]
	check(c.patience > 0.0 and c._timer != null, "a timer runs over Ann's head")
	main._use_computer()
	var had := c.patience
	await wait(0.5)
	check(c.patience == had, "it waits while you are in a menu")
	main._resume()
	c.patience = 0.2
	await wait(0.6)
	check(c.leaving and Shop.lost == 1, "Ann leaves when it runs out")


func _deals() -> void:
	var cash := Shop.cash
	for who in ["Bob", "Cat", "Dan"]:
		if not await front(who):
			return
		main._serve(main.line[0])
		await wait(0.1)
		check(main.line[0]._timer == null or main.line[0]._timer.is_queued_for_deletion(), who + ": the timer stops once you serve them")
		main.hud.intake_done.emit("today" if who == "Bob" else "tomorrow", 50)
		await wait(0.2)
		if who == "Bob":
			var due: int = _job("Bob").due_at
			check(due % 15 == 0 and due >= main.minutes + 235 and due <= main.minutes + 255, "Bob is due about four hours later")
			_job("Bob").due_at = Main.CLOSING  # the rest of this day is about closing time
	check(Shop.stats.repairs == 0 and Shop.cash == cash + Shop.stats.vending, "nobody pays when they drop something off")
	check(_job("Bob").quote == 57 and _job("Cat").quote == 50, "same day costs more ($57 and $50)")
	check(not main._waiting(_job("Cat").customer) and main._waiting(_job("Bob").customer), "Cat goes home and Bob waits")
	Engine.time_scale = 6.0
	var coffee := [false]
	await until("a coffee and a snack", func() -> bool:
		if main.treats.coffee == _job("Bob").customer:
			coffee[0] = true
		if not main.line.is_empty():
			main.line[0].patience = 60.0
		return Shop.stats.vending > 0 and coffee[0], 200.0)
	Engine.time_scale = 1.0
	check(Shop.cash == cash + Shop.stats.vending, "snacks earn $%d and coffee is free" % Shop.stats.vending)


func _closing() -> void:
	if not await front("Eve"):
		return
	main._serve(main.line[0])
	await wait(0.1)
	main.hud.intake_done.emit("tomorrow", 40)
	await wait(0.2)
	main._arrive(_guest("Hal", "remote"))
	if not await front("Hal"):
		return
	var lost := Shop.lost
	main.visitors.append(_guest("Fay", "remote"))
	main.next_in = 999.0
	main.elapsed = (Main.LAST_HOUR - Main.OPENING) / Main.CLOCK - 0.5
	await wait(1.0)
	check("Seven" in main.hud._toast.text and "1 repair is still due today" in main.hud._toast.text, "a warning at 7 PM")
	main.elapsed = (Main.CLOSING - Main.OPENING) / Main.CLOCK - 0.5
	await wait(1.5)
	check(main.closed and not main.open and main.visitors.is_empty() and main.room.door_sign.text == "CLOSED", "the door closes by itself at 8 PM")
	check(_job("Bob").quote == 45 and _job("Bob").missed and _job("Bob").customer.leaving, "Bob was promised today, so he leaves his robot for $45")
	var hal: Customer = main.people.filter(func(p: Customer) -> bool: return p.info.id == "Hal")[0]
	check(hal.leaving and Shop.lost == lost, "Hal goes home politely and does not count as lost")
	check("Hal will come back" in main.hud._toast.text, "the closing message says so")
	await stand(Vector3(0.6, 0.02, -1.2), Vector3(-1.6, 1.4, 3))
	await shot("night")
	Engine.time_scale = 6.0
	await until("everyone home", func() -> bool: return main.people.is_empty())
	Engine.time_scale = 1.0
	await wait(2.0)
	check(main.minutes == 20 * 60, "the clock has stopped")


func _evening() -> void:
	# A repair by hand after closing.
	var d: BatteryDevice = await open_job("Dan")
	for i in d.slot_count:
		await tap(part(d, "battery", i))
	for i in d.slot_count:
		await tap(part(d, "tray"))
		await move_mouse(at(part(d, "slot", i)))
		if (1 if cos(d.held.rotation.y) > 0 else -1) != d.facing[i]:
			await key(KEY_R)
		await click(at(part(d, "slot", i)))
		await wait(0.3)
	await pass_test("Dan", d)
	check(_job("Dan").done and Shop.stock.battery == 4, "Dan's remote is fixed after closing")
	# Eve's is half done, so her batteries come back.
	d = await open_job("Eve")
	for i in d.slot_count:
		await tap(part(d, "battery", i))
	await tap(part(d, "tray"))
	await move_mouse(at(part(d, "slot", 0)))
	await click(at(part(d, "slot", 0)))
	await wait(0.3)
	check(Shop.stock.battery == 3, "one battery fitted")
	await press("Step away")
	await wait(0.3)
	await stand(Vector3(2.8, 0.02, -1.9), Vector3(2.86, 1.3, -3.0))
	check(main.player.target != null and main.player.target.prompt.call().begins_with("Finish day 3"), "the day book ends the day")
	await key(KEY_E)
	await wait(0.4)
	await shot("day_book")
	check(main.day_over and Shop.overnight.size() == 4 and Shop.stock.battery == 4, "four devices stay overnight, and the fitted battery comes back")
	check(Shop.cash == 500 + Shop.net(), "till matches the day book")


func _day_after() -> void:
	var cash := Shop.cash
	Shop.new_game()
	check(Shop.load_game() and Shop.cash == cash and Shop.overnight.size() == 4 and Shop.day == 4, "the saved game keeps them too")
	open_shop()
	main.visitors.clear()
	await wait(0.3)
	check(main.jobs.size() == 4 and _job("Dan").done and _job("Dan") in main.ready_spots and _job("Bob") in main.rack, "yesterday's devices are where you left them")
	await stand(Vector3(-0.6, 0.02, -1.3), Vector3(-3.0, 1.0, -0.3))
	await shot("morning")
	main._open_shop()
	if not await front("Dan"):
		return
	await wait(0.1)
	check(_job("Dan").device.position.distance_to(Vector3(-0.6, 0.95, -0.35)) < 0.01, "Dan's remote is on the mat for him")
	main._serve(main.line[0])
	await wait(0.6)
	check(Shop.cash == cash and main.room.reader_text.text.begins_with("$"), "the reader shows the price first")
	await until("Dan's payment", func() -> bool: return Shop.cash > cash)
	check(Shop.stats.repairs == 50 and Shop.stats.tips > 0 and _job("Dan") == null, "Dan pays when he picks it up ($%d and a $%d tip)" % [Shop.stats.repairs, Shop.stats.tips])
	# Eve comes back too early, waits, and leaves at closing with nothing fixed.
	for p in main.pickups:
		p.at = 0 if p.job.info.id == "Eve" else 99999
	main._back_in = 0.0
	await until("Eve waiting", func() -> bool: return main._waiting(_job("Eve").customer))
	main.elapsed = (Main.CLOSING - Main.OPENING) / Main.CLOCK
	await wait(0.5)
	check(_job("Eve") == null and Shop.notes.size() == 1, "after a second missed day the device goes home unfixed")
	check(main.jobs.size() == 2, "the others are still on the rack")
	Engine.time_scale = 6.0
	await until("everyone home", func() -> bool: return main.people.is_empty())
	Engine.time_scale = 1.0


## A promise kept too late, what it pays the next day, and closing early.
func _due() -> void:
	Shop.day = 5
	open_shop()
	main.jobs.clear()
	main.pickups.clear()
	main.visitors.clear()
	main._open_shop()
	main._arrive(_guest("Ida", "remote"))
	if not await front("Ida"):
		return
	main._serve(main.line[0])
	await wait(0.1)
	await shot("due_offer")
	main.hud.intake_done.emit("today", 40)
	await wait(0.2)
	var j := _job("Ida")
	check("Next due" in main.hud._jobs.text, "the job list shows what is due next")
	j.due_at = main.minutes + 40
	await wait(1.2)
	check("is due at" in main.hud._toast.text, "a reminder before it is due")
	main._start_job(j)
	j.due_at = main.minutes
	await wait(1.5)
	check(not j.missed and main._waiting(j.customer), "Ida stays while her remote is on the bench")
	main.bench.leave()
	await wait(1.5)
	check(j.missed and j.customer.leaving and j.quote == 36, "then she goes home, and will pay $36")
	main.list_open = true
	main._list_jobs()
	check("MISSED, for tomorrow" in main.hud._jobs.text, "the job list marks it as missed")
	await shot("missed")
	check(j.do_for_player("you", 1.0), "it can still be repaired")
	Engine.time_scale = 6.0
	await until("an empty shop", func() -> bool: return main.people.is_empty())
	Engine.time_scale = 1.0
	await stand(Vector3(-2.5, 0.02, 2.3), Vector3(-2.52, 1.6, 3.6))
	check(main.player.target != null and main.player.target.prompt.call() == "Close early" and main.minutes < 12 * 60, "the shop can close early")
	await key(KEY_E)
	await wait(0.4)
	check(main.closed and not main.open and main.minutes == Main.CLOSING and main.room.door_sign.text == "CLOSED", "closing early goes straight to 8 PM")
	await stand(Vector3(2.8, 0.02, -1.9), Vector3(2.86, 1.3, -3.0))
	await key(KEY_E)
	await wait(0.4)
	check(main.day_over and Shop.overnight.size() == 1, "and the day book ends the day")
	open_shop()
	main.visitors.clear()
	main._open_shop()
	for p in main.pickups:
		p.at = 0
	if not await front("Ida"):
		return
	var cash := Shop.cash
	main._serve(main.line[0])
	await until("Ida's payment", func() -> bool: return _job("Ida") == null)
	var paid := Shop.cash - cash
	check(paid == 36, "Ida pays $36 and no tip the next day ($%d)" % paid)


func _rack_limit() -> void:
	Shop.day = 5
	open_shop()
	main.visitors.clear()
	main._open_shop()
	for i in 6:
		var g := _guest("Guest%d" % i, "remote")
		main._arrive(g)
		if not await front(g.id):
			return
		main._serve(main.line[0])
		await wait(0.1)
		main.hud.intake_done.emit("tomorrow", 30)
		await wait(0.1)
	main._arrive(_guest("Gil", "remote"))
	if not await front("Gil"):
		return
	main._serve(main.line[0])
	await wait(0.2)
	var offers: Array = main.hud.modal.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("I can") or b.text.begins_with("That will"))
	check(offers.size() == 2 and offers.all(func(b: Button) -> bool: return b.disabled), "a full rack takes no more jobs")
	await shot("rack_full")
	main.hud.intake_done.emit("no", 0)
	await wait(0.3)
	for only in ["today", "tomorrow"]:
		var g := _guest("Only_" + only, "remote")
		g.only = only
		main.hud.show_intake(g, Main.RUSH, Main.MISSED)
		await wait(0.1)
		var usable: Array = main.hud.modal.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.disabled and (b.text.begins_with("I can") or b.text.begins_with("That will")))
		check(usable.size() == 1 and (only == "today") == usable[0].text.begins_with("I can"), "somebody who can only do " + only)
		await shot("only_" + only)
	main.hud.close_modal()
	check(main.hud._jobs_box.visible and not "Guest3" in main.hud._jobs.text, "the job list stays short")
	await key(KEY_TAB)
	check("Guest3" in main.hud._jobs.text, "Tab shows every job")
	await shot("jobs_open")
	await key(KEY_TAB)
	await stand(Vector3(-0.2, 0.02, -1.0), Vector3(-0.2, 1.6, -3.06))
	await shot("rack_six")
