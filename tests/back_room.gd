extends TestDriver
## The workroom behind the shop: walking in, repairs at either bench, the counter bell, and parts that are never for sale.
## godot --path . res://tests/back_room.tscn -- back_room [screenshot folder]


func run_test() -> void:
	main.visitors.clear()
	await wait(0.3)
	await _walk()
	await _either_bench()
	await _parts()
	await _bell()
	_old_save()
	finish()


func _walk() -> void:
	await stand(Vector3(-2.75, 0.02, -2.0), Vector3(-2.75, 1.62, -6))
	Input.action_press("forward")
	await wait(1.3)
	Input.action_release("forward")
	check(main.in_workroom(), "you can walk through the doorway (z %.2f)" % main.player.position.z)
	await stand(Vector3(-1.1, 0.02, -4.6), Vector3(-1.1, 1.62, 0))
	Input.action_press("forward")
	await wait(1.0)
	Input.action_release("forward")
	check(main.in_workroom(), "the wall beside it is solid (z %.2f)" % main.player.position.z)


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


func _at_rack(j: RepairJob, back: bool) -> void:
	var spot := Main.rack_spot(main.rack.find(j), back)
	await stand(Vector3(spot.x, 0.02, spot.z + 1.11), spot + Vector3(0, 0.09, 0))


func _either_bench() -> void:
	var a := _job("remote")
	var b := _job("tv")
	for back in [false, true, false]:
		for j in [a, b]:
			await _at_rack(j, back)
			check(main.player.target != null and main.player.target.prompt.call().begins_with("Repair the " + j.title), "%s is on the rack %s" % [j.title, "in the workroom" if back else "in the shop"])
	# Start it in the workroom, finish it in the shop.
	for back in [true, false]:
		await _at_rack(a, back)
		await key(KEY_E)
		await wait(0.3)
		check(main.bench.job == a and (main.bench.global_position.z < ShopRoom.WALL_Z) == back, "the repair opens on the bench you are at")
		await shot("bench_back" if back else "bench_front")
		if back:
			for s in a.device.screws.duplicate():
				await tap(s)
			await wait(0.6)
			await tap(a.device.cover)
			await wait(0.6)
			main.bench.leave()
			await wait(0.2)
			check(a in main.rack and is_instance_valid(a.get_meta("twin")), "stepping away puts it back on both racks")
	check(a.device.stage == RepairDevice.Stage.OPEN, "it stays as you left it")
	main.bench.leave()
	a.do_for_player("test", 1.0)
	b.do_for_player("test", 1.0)
	await wait(0.3)
	check(main.rack.all(func(j) -> bool: return j == null), "both racks are clear again")
	for j in main.jobs.duplicate():
		main._clear_ready(j)
		main._drop_job(j)


func _parts() -> void:
	var shelf := 0
	for id in Shop.ITEMS:
		if Shop.ITEMS[id].sell > 0:
			shelf += Shop.stock[id]
	for kind in Guests.REPAIRS:
		var j := _job(kind)
		for id in j.device.parts_needed():
			check(Shop.ITEMS[id].tab == "parts" and Shop.ITEMS[id].sell == 0, "%s uses %s from your own parts" % [kind, Shop.ITEMS[id].name])
			Shop.stock[id] = 9
		j.do_for_player("test", 1.0)
		main._clear_ready(j)
		main._drop_job(j)
	var after := 0
	for id in Shop.ITEMS:
		if Shop.ITEMS[id].sell > 0:
			after += Shop.stock[id]
	check(after == shelf, "nothing on the shop shelves was used")
	await stand(Vector3(0.3, 0.02, -5.2), Vector3(1.4, 1.0, -5.2))
	check(main.player.target != null and main.player.target.prompt.call() == "Order repair parts", "the shelves take orders")
	await key(KEY_E)
	await wait(0.2)
	await shot("order_parts")
	await press("Done")


func _bell() -> void:
	open_shop()
	main.visitors.clear()
	Main.walk_ins = false
	await wait(0.3)
	main._open_shop()
	await stand(Vector3(-1.1, 0.02, -5.0), Vector3(-1.1, 1.6, -7))
	main.room.rings = 0
	main._arrive({"id": "new", "purpose": "buy", "name": "Nora", "model": "Customer_dad", "item": "cable", "count": 1, "limit": 20, "thanks": ""})
	await until("the bell", func() -> bool: return main.room.rings > 0, 30.0)
	check(main.room.rings == 1 and "Nora is at the counter" in main.hud._toast.text, "a new customer rings, and you are told who it is")
	await shot("bell")
	main._serve(main.line[0])
	await until("Nora gone", func() -> bool: return main.people.is_empty(), 30.0)
	var j := _job("remote")
	j.do_for_player("test", 1.0)
	main._come_back(j)
	await until("the pickup", func() -> bool: return main.line.size() > 0 and main.line[0].greeted == "collect", 30.0)
	await wait(1.0)
	check(main.room.rings == 1 and "for the remote" in main.hud._toast.text, "somebody collecting does not ring")


func _old_save() -> void:
	Shop.save_game()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Shop.save_path))
	data.stock.erase("cell")
	data.keep = {"battery": 7, "fuse": 2}
	data.stock.battery = 3
	var f := FileAccess.open(Shop.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(Shop.load_game() and Shop.stock.battery == 3 and Shop.stock.cell == 8 and Shop.keep.cell == 7 and Shop.keep.fuse == 2 and not Shop.keep.has("battery"), "a save from before still loads, with spare batteries added")
