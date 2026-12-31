extends TestDriver
## Checks the magnifier lamp, the pickup lockers and the parts wall.
## godot --path . res://tests/upgrades.tscn -- upgrades [screenshot folder]

const KINDS := ["remote", "robot", "stereo", "phone", "laptop", "handheld", "console", "tv", "cassette", "pad", "printer", "cabinet", "crt", "watch", "headphones", "cartridge", "record", "vacuum", "drive", "camera", "drone", "pc", "pc_gaming", "pc_up_gpu", "phone_battery", "phone_swap"]


func run_test() -> void:
	main.visitors.clear()
	Shop.cash = 1000
	await wait(0.3)
	await _parts()
	await _magnifier()
	await _swivel()
	await _express()
	await _lockers()
	await _saved()
	finish()


func _job(kind: String) -> RepairJob:
	var j := RepairJob.new()
	j.kind = kind
	j.title = kind
	j.info = {"purpose": "repair", "name": kind, "id": kind, "device": kind, "thanks": "Thanks", "model": "Customer_dad"}
	j.quote = 40
	j.base = 40
	j.device = main._make_device(j.info)
	main.jobs.append(j)
	j.completed.connect(main._job_done.bind(j))
	main._to_rack(j)
	return j


func _parts() -> void:
	Shop.stock.fuse = 0
	Shop.stock.cell = 1
	await wait(1.2)
	check(main.parcels.is_empty(), "nothing is ordered without the parts wall")
	check(Shop.buy_upgrade("parts_wall"), "bought the parts wall")
	await wait(1.2)
	check(main.parcels.count("fuse") == 1 and main.parcels.count("cell") == 3, "it orders what is short, once")
	check("The parts wall ordered" in main.hud._toast.text and "for $" in main.hud._toast.text, "it says what it ordered and what that cost")
	var cash := Shop.cash
	await wait(1.2)
	check(Shop.cash == cash, "it does not order the same thing twice")
	Engine.time_scale = 6.0
	await until("the courier", func() -> bool: return main.parcels.is_empty(), 30.0)
	Engine.time_scale = 1.0
	check(Shop.stock.fuse == 1 and Shop.stock.cell == 4, "stock is back to the numbers set")
	Shop.set_keep("fuse", 0)
	Shop.stock.fuse = 0
	await wait(1.2)
	check(not "fuse" in main.parcels, "zero turns it off")
	Shop.cash = 5
	Shop.set_keep("belt", 9)
	await wait(1.2)
	check(Shop.cash == 1 and main.parcels.count("belt") == 1, "it never spends more than the till holds")
	Shop.cash = 1000
	Shop.set_keep("belt", 1)
	main._use_computer()
	main.hud.show_computer("parts")
	await wait(0.2)
	await shot("parts_wall_screen")
	await press("Done")
	check(main.player.enabled, "the Done button is on screen")
	await _messages()


## Buying things says so inside the computer, where nothing covers it.
func _messages() -> void:
	Shop.stock.belt = 0
	main._use_computer()
	main.hud.show_computer("upgrades")
	await wait(0.2)
	main._order("mouse")
	check("ordered for $" in main.hud._news.text, "the computer shows what you ordered")
	Shop.stock.ink = 0
	await wait(0.7)
	check("Wireless mouse" in main.hud._news.text or "mouse" in main.hud._news.text.to_lower() and "parts wall" in main.hud._news.text, "and what the parts wall added")
	await shot("computer_message")
	await press("Done")
	check(main.hud._toast_box.visible, "messages go back to the top of the screen")


func _magnifier() -> void:
	var j := _job("stereo")
	main._start_job(j)
	await wait(0.2)
	check(not main.hud._lens.visible, "no magnifier button before it is bought")
	main.bench.leave()
	main._drop_job(j)
	check(Shop.buy_upgrade("lamp"), "bought the lamp")
	for id in Shop.stock:
		Shop.stock[id] = 5
	for kind: String in KINDS:
		j = _job(kind)
		main._start_job(j)
		await wait(0.1)
		var d := j.device
		if d.stage == RepairDevice.Stage.CLOSED:
			await key(KEY_F)
			check(not main.bench._lens.visible, kind + ": nothing to see while it is closed")
			for s in d.screws.duplicate():
				await tap(s)
			await tap(d.cover)
		var before := d.mistakes
		await key(KEY_F)
		await wait(0.7)
		var p: Vector2 = main.bench.camera.unproject_position(main.bench._lens.global_position)
		check(main.bench._lens.visible and Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size - Vector2(0, 116)).has_point(p), kind + ": the lens shows somewhere on the bench")
		check(d.mistakes == before, kind + ": looking is not a failed test")
		if kind in ["tv", "printer"]:
			await shot("lens_" + kind)
		d.set_repaired()
		d.stage = RepairDevice.Stage.OPEN
		await wait(2.6)
		await key(KEY_F)
		await wait(0.1)
		check(not main.bench._lens.visible, kind + ": nothing to point at once it is fixed")
		main.bench.leave()
		main._drop_job(j)
		await wait(0.05)


func _lockers() -> void:
	var early := _job("phone")
	early.do_for_player("you", 1.0)
	check(early in main.ready_spots, "without lockers a finished job waits on the counter")
	check(Shop.buy_upgrade("lockers"), "bought the lockers")
	await wait(0.2)
	check(early in main.lockers and not early in main.ready_spots, "it moves into a locker")
	var more: Array = []
	for k in ["pc", "printer", "tv", "stereo"]:
		more.append(_job(k))
		more[-1].do_for_player("you", 1.0)
	check(main.lockers.count(null) == 0 and more[3] in main.ready_spots, "a fifth job goes on the counter")
	for i in 4:
		var b: AABB = main._bounds(main.lockers[i].device)
		var shelf: Vector3 = main.room.locker_shelf(i)
		check(b.size.x < 0.33 and b.size.y < 0.45 and b.size.z < 0.4 and absf(b.position.y - shelf.y) < 0.01, "%s fits in its locker" % main.lockers[i].title)
	await stand(Vector3(1.9, 0.02, 1.6), Vector3(1.2, 0.7, -0.2))
	await shot("lockers_full")
	var cash := Shop.cash
	main.list_open = true
	for j in main.jobs.duplicate():
		main.pickups.append({"job": j, "at": 0})
	Engine.time_scale = 5.0
	await until("an owner at a locker", func() -> bool: return main.room.locker_doors.any(func(d: Node3D) -> bool: return d.rotation.y < -1.8), 90.0)
	await shot("locker_pickup")
	await until("the owners with lockers", func() -> bool: return main.jobs.size() == 1, 120.0)
	check(main.lockers.count(null) == 4, "the lockers are empty again")
	check(Shop.cash - cash == 4 * 48, "all four paid, with tips ($%d)" % (Shop.cash - cash))
	await until("the last owner at the counter", func() -> bool: return main.line.size() == 1 and not main.line[0].walking, 60.0)
	Engine.time_scale = 1.0
	check(main.line[0].purpose == "collect", "the fifth owner still comes to the counter")
	await use_customer()
	Engine.time_scale = 5.0
	await until("an empty shop", func() -> bool: return main.people.is_empty(), 60.0)
	Engine.time_scale = 1.0
	check(main.jobs.is_empty(), "everything has been collected")
	check(main.room.locker_doors.all(func(d: Node3D) -> bool: return absf(d.rotation.y) < 0.05), "the doors are shut")


func _saved() -> void:
	Shop.set_keep("ink", 4)
	Shop.save_game()
	Shop.new_game()
	check(Shop.keep.ink == Shop.KEEP.ink, "a new game starts with the usual numbers")
	Shop.load_game()
	check(Shop.keep.ink == 4 and Shop.has("lockers") and Shop.has("parts_wall"), "the numbers and upgrades are saved")


func _wheel(up: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	e.pressed = true
	e.position = get_viewport().get_visible_rect().size / 2
	Input.parse_input_event(e)
	await wait(0.05)


func _swivel() -> void:
	Shop.cash = 1000
	var j := _job("remote")
	main._start_job(j)
	await wait(0.2)
	Input.action_press("right")
	await wait(0.4)
	Input.action_release("right")
	await _wheel(true)
	check(main.bench.swing == 0.0 and main.bench.zoom == 1.0, "the mat stays put without the upgrade")
	main.bench.leave()
	check(Shop.buy_upgrade("swivel"), "bought the swivel mat")
	main._start_job(j)
	await wait(0.2)
	Input.action_press("right")
	await wait(0.6)
	Input.action_release("right")
	for i in 3:
		await _wheel(true)
	check(main.bench.swing > 30.0 and main.bench.zoom < 0.8, "it turns and zooms (%d degrees, %.2f)" % [main.bench.swing, main.bench.zoom])
	await shot("swivel")
	for s in j.device.screws.duplicate():
		await tap(s)
	await tap(j.device.cover)
	check(j.device.stage == RepairDevice.Stage.OPEN, "clicks still land while it is turned")
	main.bench.leave()
	main._off_rack(j)
	main._drop_job(j)
	j.device.queue_free()


func _express() -> void:
	Shop.keep.fuse = 0
	Shop.stock.fuse = 1
	check(Shop.buy_upgrade("express"), "bought the express courier")
	main._order("fuse")
	check(Shop.stock.fuse == 1, "it still takes a moment")
	await wait(1.3)
	check(Shop.stock.fuse == 2, "the order is here in a second")
