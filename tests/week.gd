extends TestDriver
## Runs several fast days with every upgrade: Sam, the screen press, the arcade, saving and closing.
## Repairs are finished by workers here; tests/devices.gd covers doing them by hand.
## godot --path . res://tests/week.tscn -- week [screenshot folder]


func run_test() -> void:
	Shop.day = 2
	Shop.cash = 3000
	open_shop()
	await wait(0.3)
	for u in Shop.UPGRADES:
		if Shop.UPGRADES[u].get("place", 0) > 0:
			check(not Shop.buy_upgrade(u), u + " does not fit here")
		else:
			check(Shop.buy_upgrade(u), "bought " + u)
	check(not Shop.buy_upgrade("meter"), "cannot buy the same upgrade twice")
	check(main.workers.size() == 2, "Sam and the screen press are here")
	var kinds := {}
	for day in 3:
		for id in Shop.stock:
			Shop.stock[id] = 12
		Shop.changed.emit()
		await _day(kinds, day)
	Shop.day = 5
	open_shop()
	await wait(0.2)
	main.next_in = 0.0
	Engine.time_scale = 6.0
	await wait(30.0)
	Engine.time_scale = 1.0
	await stand(Vector3(3.0, 0.02, -2.0), Vector3(-3.0, 0.9, 2.2))
	await shot("full_shop")
	await stand(Vector3(0.6, 0.02, 2.4), Vector3(-1.6, 1.1, -3.0))
	await shot("full_shop_back")
	print("INFO  kinds seen: ", kinds.keys())
	finish()


func _day(kinds: Dictionary, day: int) -> void:
	var before := Shop.cash
	if day == 0:
		before = Shop.cash + Shop.stats.upgrades
	var played_waiting := false
	var t := 0.0
	var gave := 0
	Engine.time_scale = 12.0
	while not main._all_served() and main.minutes < Main.CLOSING:
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > 900.0:
			check(false, "day took too long")
			break
		main.next_in = minf(main.next_in, 12.0)
		for c in main.cabinets:
			if c and c.job and c.playing:
				played_waiting = true
		if main.busy or main.line.is_empty() or main.line[0].walking:
			for w in main.workers:
				if w.job == null and main._next_for(w):
					main._give_job(w)
					if w.job:
						gave += 1
			continue
		var c: Customer = main.line[0]
		if c.purpose == "repair":
			kinds[c.info.device] = true
		main._serve(c)
		if main.busy:
			await get_tree().process_frame
			if c.purpose == "repair":
				if c.info.get("shady", false):
					main.hud.intake_done.emit("no", 0)
				else:
					main.hud.intake_done.emit("tomorrow" if gave % 4 == 3 else "today", c.info.fair[0])
	Engine.time_scale = 1.0
	check(gave >= 4, "workers did %d jobs" % gave)
	check(played_waiting, "somebody played the arcade while waiting")
	check(Shop.stats.arcade > 0, "arcade took $%d" % Shop.stats.arcade)
	check(main.jobs.all(func(j: RepairJob) -> bool: return not is_instance_valid(j.customer) or j.customer.leaving), "nobody is left waiting for a repair")
	if main.open:
		main._use_sign()
	await until("shop empty", func() -> bool:
		if not main.line.is_empty() and not main.line[0].walking and not main.busy and main.line[0].purpose == "collect":
			main._serve(main.line[0])
		return main.people.is_empty())
	main._order("mouse")
	var mice: int = Shop.stock.mouse
	main._end_day()
	check(main.day_over and Shop.stock.mouse == mice + 1 and main.parcels.is_empty(), "late parcel still arrives")
	print("INFO  day %d: %s, overnight %d, lost %d, clock %d" % [Shop.day, Shop.stats, Shop.overnight.size(), Shop.lost, main.minutes])
	check(Shop.cash == before + Shop.net(), "till matches the summary ($%d)" % Shop.cash)
	await wait(0.3)
	await shot("week_summary_%d" % day)
	await press("Start day")
	await wait(0.5)
	check(Shop.stats.sales == 0, "new day starts with clean figures")
