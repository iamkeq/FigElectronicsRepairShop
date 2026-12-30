extends Node
## Plays a whole day by sending real mouse and key events, and checks the results.
## godot --path . res://tests/play_day.tscn -- [refuse|accept] [screenshot folder]

const Main := preload("res://scripts/main.gd")

var main: Node
var shots := ""
var refuse := true
var failures := 0


func _ready() -> void:
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	var args := OS.get_cmdline_user_args()
	refuse = args.size() == 0 or args[0] != "accept"
	if args.size() > 1:
		shots = args[1]
	Main.hands_off = true
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	_run()


func check(ok: bool, what: String) -> void:
	print("PASS  " if ok else "FAIL  ", what)
	if not ok:
		failures += 1


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func shot(title: String) -> void:
	if shots == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, title])


func until(what: String, test: Callable, limit := 60.0) -> bool:
	var t := 0.0
	while not test.call():
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > limit:
			check(false, "timed out waiting for " + what)
			await shot("failed")
			get_tree().quit(1)
			return false
	return true


func stand(pos: Vector3, look: Vector3) -> void:
	main.player.position = pos
	var d: Vector3 = look - (pos + Vector3(0, 1.62, 0))
	main.player.rotation.y = atan2(-d.x, -d.z)
	main.player.camera.rotation.x = atan2(d.y, Vector2(d.x, d.z).length())
	for i in 4:
		await get_tree().physics_frame
	await get_tree().process_frame


func key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		get_viewport().push_input(e)
	await get_tree().process_frame


func move_mouse(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	get_viewport().push_input(e)
	await get_tree().physics_frame


func button(p: Vector2, down: bool, which := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = which
	e.position = p
	e.global_position = p
	e.pressed = down
	get_viewport().push_input(e)
	await get_tree().physics_frame


func click(p: Vector2) -> void:
	await move_mouse(p)
	await button(p, true)
	await button(p, false)


func press(text: String) -> void:
	for b in main.hud.find_children("*", "Button", true, false):
		if b.text.begins_with(text) and b.is_visible_in_tree() and not b.is_queued_for_deletion():
			await click(b.get_global_rect().get_center())
			await get_tree().process_frame
			return
	check(false, "button '%s' not found" % text)


func at(part: Node3D) -> Vector2:
	return main.bench.camera.unproject_position(part.global_position)


func tap(part: Node3D) -> void:
	await click(at(part))
	await wait(0.45)


func part(d: Node, kind: String, i := 0) -> RepairPart:
	for p in d.find_children("*", "", true, false):
		if p is RepairPart and p.kind == kind and p.index == i and p.collision_layer != 0 and not p.is_queued_for_deletion():
			return p
	check(false, "part %s %d not found" % [kind, i])
	return null


func front(id: String) -> bool:
	Engine.time_scale = 4.0
	var ok: bool = await until(id + " at the counter", func() -> bool:
		return main.line.size() > 0 and main.line[0].info.id == id and not main.line[0].walking, 150.0)
	Engine.time_scale = 1.0
	return ok


func use_customer() -> void:
	var c: Customer = main.line[0]
	await stand(Vector3(-0.6, 0.02, -1.2), c.position + Vector3(0, 1.45 * c.info.get("size", 1.0), 0))
	check(main.player.target != null, "can target " + c.info.name)
	await key(KEY_E)
	await wait(0.3)


func open_job(id: String) -> RepairDevice:
	var job: RepairJob = main.jobs.filter(func(j: RepairJob) -> bool: return j.customer.info.id == id)[0]
	var i: int = main.rack.find(job)
	await stand(Vector3(Main.RACK_X[i], 0.02, -1.95), Vector3(Main.RACK_X[i], 1.62, -3.06))
	await shot(id + "_rack")
	await key(KEY_E)
	await wait(0.3)
	check(main.bench.job == job, "bench opened for " + id)
	await shot(id + "_closed")
	for s in job.device.screws.duplicate():
		await tap(s)
	await tap(job.device.cover)
	check(job.device.stage == RepairDevice.Stage.OPEN, id + " opened")
	return job.device


func fail_test(d: RepairDevice, why: String) -> void:
	var before := d.mistakes
	await press("Test it")
	check(d.mistakes == before + 1, "test fails: " + why + " (" + d.find_problem() + ")")


func pass_test(id: String, d: RepairDevice) -> void:
	check(d._tray_label.text.ends_with("x%d" % Shop.stock[d._tray_item]), id + " tray shows the real count")
	await shot(id + "_fixed")
	await press("Test it")
	check(d.stage == RepairDevice.Stage.DONE, id + " passes its test: " + d.find_problem())
	await wait(2.5)
	check(main.bench.job == null and main.player.enabled, id + " returned to walking")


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
	await press("Offer to fix it")
	await wait(0.4)
	check(main.jobs.size() > 0 and main.jobs[-1].customer.info.id == id, id + " accepted the price")


func collect(id: String) -> void:
	if not await front(id):
		return
	var cash := Shop.cash
	await use_customer()
	check(Shop.cash > cash, "%s paid: $%d to $%d" % [id, cash, Shop.cash])


func _run() -> void:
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
		await press("Offer to fix it")
		await fix_phone("smith")
		await collect("smith")
	await wait(0.5)
	await front("mei")
	await use_customer()
	check(Shop.stats.sales == 26, "Mei bought four batteries (sales $%d)" % Shop.stats.sales)
	check(Shop.stock.battery == 2, "2 batteries left (%d)" % Shop.stock.battery)
	await deal("oscar")
	await wait(3.5)
	await stand(Vector3(0.2, 0.02, 0.9), Vector3(1.0, 1.0, 3.0))
	await shot("05_waiting")
	Shop.give("battery", 2)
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
	Engine.time_scale = 4.0
	await until("everyone gone", main._all_served)
	Engine.time_scale = 1.0
	await stand(Vector3(-2.5, 0.02, 2.3), Vector3(-2.52, 1.6, 3.6))
	await key(KEY_E)
	await wait(0.3)
	await shot("99_summary")
	check(main.day_over, "day closed")
	check(Shop.cash == 120 + Shop.net(), "till matches the summary ($%d)" % Shop.cash)

	# A helper or machine must be able to finish any repair without the mini game.
	for id in ["edna", "gus", "priya"]:
		var j := RepairJob.new()
		j.device = main._make_device(main._guest_list().filter(func(g: Dictionary) -> bool: return g.id == id)[0])
		add_child(j.device)
		var needs := j.device.parts_needed()
		for p in Shop.stock:
			Shop.stock[p] = 0
		check(not j.do_for_player("helper", 0.8), id + ": helper refuses without parts")
		for p in needs:
			Shop.stock[p] = needs[p]
		check(j.do_for_player("helper", 0.8) and j.done_by == "helper" and j.device.find_problem() == "", id + ": helper can finish it")
		j.device.queue_free()
	print("RESULT failures=%d cash=%d" % [failures, Shop.cash])
	get_tree().quit(1 if failures else 0)
