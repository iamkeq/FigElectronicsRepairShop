extends TestDriver
## Moving to the bigger shops: what comes along, that everybody finds their way, and that everything can be reached.
## godot --path . res://tests/places.tscn -- places

var _bumps := {}


func run_test() -> void:
	# An old save, from before there were bigger shops, opens on Fig Street.
	Shop.save_game()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Shop.save_path))
	data.erase("place")
	var f := FileAccess.open(Shop.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	check(Shop.load_game() and Shop.place == 0 and main.rack.size() == 6, "an old save opens on Fig Street")
	Shop.owned.append("arcade_1")
	await walk(0)
	for id in [1, 2]:
		await move_to(id)
		await reach(id)
		await walk(id)
	await busy_day()
	finish()


func move_to(id: int) -> void:
	var price: int = Places.ALL[id].price
	var old := Shop.place
	Shop.cash = price - 1
	check(not Shop.buy_place(id) and Shop.moving_to == -1, "$%d is not enough for %s" % [price - 1, Places.ALL[id].name])
	Shop.cash = price + 700
	main.visitors.clear()
	main._pause_for_panel()
	main.hud.show_computer("move")
	await get_tree().process_frame
	await press("Move here for $%d" % price)
	await shot("move_%d_paid" % id)
	check(Shop.moving_to == id and Shop.cash == 700, "the move is paid for")
	check(not Shop.buy_place(2), "nobody can buy two moves at once")
	await press("Done")
	Shop.stock.battery = 17
	Shop.prices.cable = 13
	if not Shop.has("helper"):
		Shop.owned.assign(["helper", "arcade_1", "lamp", "lockers", "parts_wall", "monitors"])
	var info: Dictionary = Guests.regulars()[0].duplicate(true)
	var job := RepairJob.new()
	job.kind = "remote"
	job.title = "TV remote"
	job.info = info
	job.quote = 33
	job.device = main._make_device(info)
	main.jobs.append(job)
	main._to_rack(job)
	main.minutes = Main.CLOSING
	main._close_shop()
	var owned: Array = Shop.owned.duplicate()
	main._end_day()
	await wait(0.3)
	await shot("move_%d_summary" % id)
	var cash := Shop.cash
	check(cash == 700 - Shop.rent() - Shop.wages() and Shop.place == old, "the old shop's rent is paid, not the new one's")
	# Quit on the summary, and carry on from the save.
	Shop.moving_to = id
	var day := Shop.day
	Shop.new_game()
	check(Shop.load_game() and Shop.place == id and Shop.day == day + 1, "the save opens at %s" % Places.here().name)
	check(Shop.cash == cash and Shop.stock.battery == 17 and Shop.prices.cable == 13 and Shop.owned == owned, "money, stock, prices and upgrades came along")
	check(Shop.overnight.size() >= 1, "so did the unfinished repair")
	get_tree().paused = false
	open_up = false
	open_shop()
	open_up = true
	await wait(0.6)
	check(main.jobs.size() >= 1 and main.rack.size() == Places.ALL[id].jobs, "it waits on a rack for %d repairs" % main.rack.size())
	check(main.workers.size() == 1, "Sam came too")


## Every rack slot, front and back, plus the upgrades that only fit here.
func reach(id: int) -> void:
	for u in Shop.UPGRADES:
		if Shop.UPGRADES[u].get("place", 0) > 0 and Shop.UPGRADES[u].place <= id and not Shop.has(u):
			Shop.cash += Shop.UPGRADES[u].cost
			check(Shop.buy_upgrade(u), "can buy " + Shop.UPGRADES[u].name)
	await wait(0.3)
	while main.rack.has(null):
		var job := RepairJob.new()
		job.kind = "remote"
		job.title = "TV remote"
		job.info = {"id": "r%d" % main.jobs.size(), "name": "Customer %d" % main.jobs.size(), "device": "remote"}
		job.device = main._make_device(job.info)
		main.jobs.append(job)
		main._to_rack(job)
	check(not main._room_on_rack(), "the rack is full at %d" % main.jobs.size())
	for back in [false, true]:
		var hit := 0
		for i in main.rack.size():
			var spot := Main.rack_spot(i, back)
			await stand(Vector3(spot.x, 0.02, spot.z + (1.11 if i < 6 else 1.35)), spot + Vector3(0, 0.13, 0))
			for k in 4:
				await get_tree().physics_frame
			var t = main.player.target
			if t and main.rack[i].info.name in t.prompt.call():
				hit += 1
			else:
				print("INFO  slot %d back %s: %s" % [i, back, t.prompt.call() if t else "nothing"])
		check(hit == main.rack.size(), "%d of %d repairs can be picked up %s" % [hit, main.rack.size(), "in the workroom" if back else "in front"])
	var before: int = main.jobs.filter(func(j: RepairJob) -> bool: return j.done).size()
	for w in main.workers:
		if w.kinds.is_empty():
			Shop.stock.cell = 20
			main._give_job(w)
	Engine.time_scale = 8.0
	await until("the helpers to finish", func() -> bool: return main.jobs.filter(func(j: RepairJob) -> bool: return j.done).size() >= before + main.workers.filter(func(w: Worker) -> bool: return w.kinds.is_empty()).size(), 60.0)
	Engine.time_scale = 1.0
	main.pickups.clear()
	for c in main.people.duplicate():
		main._send_home(c)
	for j in main.jobs.duplicate():
		main._clear_ready(j)
		main._drop_job(j)


## Shoppers for every shelf, players for every cabinet and people waiting in every seat. Nobody may walk through anything.
func walk(id: int) -> void:
	main._open_shop()
	main.visitors.clear()
	Engine.time_scale = 4.0
	for item in Main.SHELF_SPOTS:
		if Shop.ITEMS[item].has("needs") and Shop.UPGRADES[Shop.ITEMS[item].needs].get("place", 0) > id:
			continue
		Shop.stock[item] = 9
		main._arrive({"id": "w_" + item, "name": "Shopper", "purpose": "buy", "item": item, "model": "Customer_dad", "thanks": "", "paint": {}})
		await until(item + " shopper in line", func() -> bool:
			_watch()
			return main.line.size() > 0 and not main.line[0].walking, 60.0)
		if main.line.size() > 0:
			main._send_home(main.line[0])
		await until(item + " shopper gone", func() -> bool:
			_watch()
			return main.people.is_empty(), 60.0)
	for i in main.cabinets.size():
		if Shop.has("arcade_%d" % (i + 1)):
			main._arrive({"id": "p%d" % i, "name": "Player", "purpose": "play", "rounds": 1, "model": "Customer_hoodie", "thanks": "", "paint": {}})
	var played := {}
	await until("everybody to play and leave", func() -> bool:
		_watch()
		for i in main.cabinets.size():
			if main.cabinets[i] and main.cabinets[i].playing:
				played[i] = true
		return main.people.is_empty(), 120.0)
	var want: int = Shop.owned.filter(func(u: String) -> bool: return u.begins_with("arcade_")).size()
	check(played.size() == want, "%d of %d arcade games were played" % [played.size(), want])
	var seats: int = Main.WAIT_SPOTS.size() + (Main.MORE_SEATS.size() if id > 0 else 0)
	for i in seats:
		var c: Customer = main._enter({"id": "s%d" % i, "name": "Waiting", "purpose": "repair", "model": "Customer_denim", "thanks": "", "paint": {}})
		c.position = Main.AT_COUNTER
		main._sit(c)
	await until("everybody to sit down", func() -> bool:
		_watch()
		return main.people.all(func(c: Customer) -> bool: return not c.walking), 60.0)
	Engine.time_scale = 1.0
	check(main.people.filter(func(c: Customer) -> bool: return c.position.distance_to(Main.AT_COUNTER) > 1.5).size() == seats, "%d people sit down at %s" % [seats, Places.here().name])
	await shot("move_%d_full" % id)
	Engine.time_scale = 4.0
	for c in main.people.duplicate():
		main._send_home(c)
	await until("everybody to go home", func() -> bool:
		_watch()
		return main.people.is_empty(), 60.0)
	Engine.time_scale = 1.0
	check(_bumps.is_empty(), "nobody walked through anything at %s %s" % [Places.here().name, _bumps])
	_bumps = {}


func _watch() -> void:
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	for c: Customer in main.people:
		if not c.walking or c.position.z > 3.3:
			continue
		var q := PhysicsPointQueryParameters3D.new()
		q.position = c.global_position + Vector3(0, 0.5, 0)
		q.collision_mask = 1
		if not space.intersect_point(q, 1).is_empty():
			_bumps["%s at %.1f, %.1f" % [c.info.id, c.position.x, c.position.z]] = true


## A whole day in the big shop, with everybody served.
func busy_day() -> void:
	Main.walk_ins = true
	Shop.start_day()
	open_shop()
	for id in Shop.stock:
		Shop.stock[id] = 20
	var seen := {}
	Engine.time_scale = 12.0
	var t := 0.0
	while t < 900.0 and not (main.closed and main.people.is_empty()):
		await get_tree().process_frame
		t += get_process_delta_time()
		for c in main.people:
			seen[c.info.id] = true
		if main.busy or main.line.is_empty() or main.line[0].walking:
			continue
		var c: Customer = main.line[0]
		main._serve(c)
		if main.busy:
			await get_tree().process_frame
			if c.purpose == "talk":
				main.hud.intake_done.emit("pay", 0)
				continue
			var room: bool = main._room_on_rack()
			main.hud.intake_done.emit("no" if not room else ("today" if main.rng.randf() < 0.5 else "tomorrow"), c.info.fair[0])
			if room and main.rng.randf() < 0.8:
				main.jobs[-1].do_for_player("test", 1.0)
	Engine.time_scale = 1.0
	print("INFO  seen %d, lost %d, %s, jobs left %d" % [seen.size(), Shop.lost, Shop.stats, main.jobs.size()])
	check(main.closed and main.people.is_empty(), "a full day at %s ends and everybody goes home" % Places.here().name)
	check(Shop.lost <= 3, "%d customers gave up" % Shop.lost)
