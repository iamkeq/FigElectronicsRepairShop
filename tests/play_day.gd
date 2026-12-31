extends TestDriver
## Plays the whole first day by hand and checks the results.
## godot --path . res://tests/play_day.tscn -- [refuse|accept] [screenshot folder]

var refuse := true


func _init() -> void:
	cast = Guests.regulars()


func fix_batteries(id: String) -> void:
	var d: BatteryDevice = await open_job(id)
	await shot(id + "_open")
	for i in d.slot_count:
		await tap(part(d, "battery", i))
	for i in d.slot_count:
		await tap(part(d, "tray"))
		check(d.held != null, "holding a battery")
		await move_mouse(at(part(d, "slot", i)))
		if (1 if cos(d.held.rotation.y) > 0 else -1) == d.facing[i]:
			if i == 0 and id == "edna":
				await key(KEY_R)
		elif not (i == 0 and id == "edna"):
			await button(at(part(d, "slot", i)), true, MOUSE_BUTTON_RIGHT)
		await click(at(part(d, "slot", i)))
		await wait(0.3)
	if id == "edna":
		await fail_test(d, "a battery is backwards")
		await tap(part(d, "battery", 0))
		await key(KEY_R)
		await tap(part(d, "slot", 0))
	else:
		await fail_test(d, "crusty contact")
		await tap(part(d, "battery", 3))
		await tap(part(d, "tray"))
		for i in 4:
			await tap(part(d, "crust", 3))
		await tap(part(d, "tray"))
		if (1 if cos(d.held.rotation.y) > 0 else -1) != d.facing[3]:
			await key(KEY_R)
		await tap(part(d, "slot", 3))
	await pass_test(id, d)


func fix_stereo() -> void:
	var d: StereoDevice = await open_job("gus")
	await shot("gus_open")
	# Walk away and come back: progress must survive.
	await press("Step away")
	await wait(0.3)
	check(main.bench.job == null and main.rack.has(d.get_parent().jobs[0]), "stepping away puts it back on the rack")
	await stand(Vector3(Main.RACK_X[0], 0.02, -1.95), Vector3(Main.RACK_X[0], 1.62, -3.06))
	await key(KEY_E)
	await wait(0.3)
	check(d.stage == RepairDevice.Stage.OPEN, "stereo still open after coming back")
	for i in 5:
		var plug := d.plugs[i]
		var from := at(plug)
		var to := at(part(d, "socket", d.order.find(i)))
		await move_mouse(from)
		await button(from, true)
		await move_mouse(from.lerp(to, 0.5))
		if i == 1:
			await shot("gus_drag")
		await move_mouse(to)
		await button(to, false)
		check(d.joined[i] == d.order.find(i), "wire %d plugged in" % i)
	await fail_test(d, "blown fuse")
	await tap(d.fuse)
	await pass_test("gus", d)


func fix_phone(id: String) -> void:
	var d: PhoneDevice = await open_job(id)
	await tap(d.ribbon)
	await shot(id + "_open")
	await tap(part(d, "tray"))
	check(d.held != null, "holding a screen")
	for i in 4:
		if absf(d.held.rotation.y) > 0.1:
			await key(KEY_R)
	await click(main.bench.camera.unproject_position(d.global_position + Vector3(0, 0.06, 0)))
	await wait(0.3)
	check(d.new_screen != null, "screen seated")
	await tap(d.ribbon)
	await fail_test(d, "battery clip loose")
	await tap(d.ribbon)
	await tap(part(d, "screen"))
	await tap(part(d, "tray"))
	await tap(d.clip)
	check(d.clip_in, "clip pressed in")
	await tap(part(d, "tray"))
	for i in 4:
		if absf(d.held.rotation.y) > 0.1:
			await key(KEY_R)
	await click(main.bench.camera.unproject_position(d.global_position + Vector3(0, 0.06, 0)))
	await wait(0.3)
	await tap(d.ribbon)
	await pass_test(id, d)


func deal(id: String) -> void:
	if not await front(id):
		return
	await use_customer()
	await press("Look closer")
	await shot(id + "_intake")
	await press("I can do that today")
	await wait(0.4)
	check(main.jobs.size() > 0 and main.jobs[-1].customer.info.id == id, id + " accepted the price")


func collect(id: String) -> void:
	if not await front(id):
		return
	var cash := Shop.cash
	await use_customer()
	check(Shop.cash > cash, "%s paid: $%d to $%d" % [id, cash, Shop.cash])


func run_test() -> void:
	refuse = args.size() == 0 or args[0] != "accept"
	await wait(0.5)
	await shot("00_counter")
	await stand(Vector3(2.6, 0.02, -1.6), Vector3(-2.0, 1.0, 2.6))
	await shot("01_room")
	await stand(Vector3(-2.6, 0.02, 2.4), Vector3(1.0, 1.2, -3.0))
	await shot("02_from_door")
	await stand(Vector3(1.8, 0.02, 1.2), Vector3(3.8, 1.0, 1.2))
	await shot("03_shelf")

	# Walking with real keys, and the counter must block the player.
	await stand(Vector3(-1.5, 0.02, -1.35), Vector3(-1.5, 1.62, 3))
	Input.action_press("forward")
	await wait(1.5)
	Input.action_release("forward")
	check(main.player.position.z > -1.2 and main.player.position.z < -0.6, "walks, and the counter blocks the way (z %.2f)" % main.player.position.z)

	# Computer: order a screen and change a price.
	await stand(Vector3(0.35, 0.02, -1.3), Vector3(0.35, 1.18, -0.35))
	await key(KEY_E)
	await shot("04_computer")
	await press("Order 1 for $4")
	check(Shop.stock.cable == 3 and Shop.stats.orders == 4, "order paid for")
	await press(" + ")
	check(Shop.prices.battery == 5, "price raised")
	await press(" - ")
	await press("Done")
	check(main.player.enabled, "computer closes")
	await key(KEY_ESCAPE)
	check(get_tree().paused, "game pauses")
	await press("Resume")
	check(not get_tree().paused, "game resumes")

	await deal("edna")
	await fix_batteries("edna")
	await until("Edna or Theo at the counter", func() -> bool: return main.line.size() > 0 and not main.line[0].walking)
	await collect("edna")
	await front("theo")
	await use_customer()
	check(Shop.stats.sales == 10, "Theo bought a cable")
	check(Shop.stock.cable == 3, "courier delivered (3 + 1 - 1)")
	await deal("gus")
	await fix_stereo()
	await collect("gus")

	await front("smith")
	await use_customer()
	await press("Look closer")
	await shot("smith_intake")
	if refuse:
		await press("Turn it away")
	else:
		await press("I can do that today")
		await fix_phone("smith")
		await collect("smith")
	await wait(0.5)
	await front("mei")
	await use_customer()
	check(Shop.stats.sales == 26, "Mei bought four batteries (sales $%d)" % Shop.stats.sales)
	check(Shop.stock.battery == 4 and Shop.stock.cell == 6, "she takes them from the shelf, and Edna's came from your own parts (%d and %d)" % [Shop.stock.battery, Shop.stock.cell])
	await deal("oscar")
	await wait(3.5)
	await stand(Vector3(0.2, 0.02, 0.9), Vector3(1.0, 1.0, 3.0))
	await shot("05_waiting")
	await fix_batteries("oscar")
	await collect("oscar")
	if refuse:
		await deal("priya")
		await fix_phone("priya")
		await collect("priya")
	else:
		await front("priya")
		await use_customer()
		await shot("priya_fine")
		await press("Pay the fine")
		check(Shop.stats.fines == 80, "fined for the stolen phone")
	Engine.time_scale = 8.0
	await until("everyone gone", main._all_served)
	Engine.time_scale = 1.0
	await stand(Vector3(-2.5, 0.02, 2.3), Vector3(-2.52, 1.6, 3.6))
	await key(KEY_E)
	await wait(0.3)
	check(main.closed and main.minutes == Main.CLOSING and not main.day_over, "closing early goes to 8 PM")
	await stand(Vector3(2.8, 0.02, -1.9), Vector3(2.86, 1.3, -3.0))
	await key(KEY_E)
	await wait(0.3)
	await shot("99_summary")
	check(main.day_over, "day closed")
	check(Shop.cash == 120 + Shop.net(), "till matches the summary ($%d)" % Shop.cash)
	var saved := Shop.cash
	await press("Start day 2")
	await wait(0.5)
	check(Shop.day == 2 and not main.day_over and main.visitors.size() + main.people.size() >= 6, "day 2 opens")
	Shop.new_game()
	check(Shop.load_game() and Shop.day == 2 and Shop.cash == saved, "save file brings back day 2")

	# A helper or machine must be able to finish any repair without the mini game.
	for id in ["edna", "gus", "priya"]:
		var j := RepairJob.new()
		j.device = main._make_device(Guests.regulars().filter(func(g: Dictionary) -> bool: return g.id == id)[0])
		add_child(j.device)
		var needs := j.device.parts_needed()
		for p in Shop.stock:
			Shop.stock[p] = 0
		check(not j.do_for_player("helper", 0.8), id + ": helper refuses without parts")
		for p in needs:
			Shop.stock[p] = needs[p]
		check(j.do_for_player("helper", 0.8) and j.done_by == "helper" and j.device.find_problem() == "", id + ": helper can finish it")
		j.device.queue_free()
	finish()
