class_name TestDriver extends Node
## Shared helpers for the automated play-throughs: they send real mouse and key events.
## Never touches the player's own save file.

const Main := preload("res://scripts/main.gd")

var main: Node
var shots := ""
var args: PackedStringArray
var failures := 0
var cast: Array = []  ## these visitors instead of the day's own, once
var open_up := true  ## flip the sign straight away


func _ready() -> void:
	get_window().set_flag(Window.FLAG_NO_FOCUS, true)
	args = OS.get_cmdline_user_args()
	if args.size() > 1:
		shots = args[1]
	Main.hands_off = true
	Main.skip_welcome = true
	Main.walk_ins = false
	Shop.save_path = "user://test_%s.json" % (args[0] if args.size() > 0 else "run")
	Shop.new_game()
	Shop.running = true
	open_shop()
	run_test()


func run_test() -> void:
	pass


## Starts the scene again, the way "Open up for day 2" does in the real game.
func open_shop() -> void:
	if main:
		main.queue_free()
	main = load("res://scenes/main.tscn").instantiate()
	main.reload_wanted.connect(open_shop)
	add_child(main)
	if not cast.is_empty():
		main.visitors = cast
		cast = []
	if open_up:
		main._open_shop()


func finish() -> void:
	if Shop.save_path.get_file().begins_with("test_"):  # never the player's own save
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Shop.save_path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Shop._openers_path()))
	print("RESULT failures=%d cash=%d" % [failures, Shop.cash])
	get_tree().quit(1 if failures else 0)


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
			var list: Node = b.find_parent("*ScrollContainer*")
			if list:
				list.ensure_control_visible(b)
				await get_tree().process_frame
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
	Engine.time_scale = 8.0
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
	await paid(c)


## Waits for somebody at the card reader to finish.
func paid(c) -> void:
	await until("the card payment", func() -> bool: return not is_instance_valid(c) or c.purpose != "paying")


func open_job(id: String) -> RepairDevice:
	var job: RepairJob = main.jobs.filter(func(j: RepairJob) -> bool: return j.info.id == id)[0]
	var i: int = main.rack.find(job)
	var spot := Main.rack_spot(i)
	await stand(Vector3(spot.x, 0.02, spot.z + 1.11), spot + Vector3(0, 0.09, 0))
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
	check(d.tray_labels.keys().all(func(i: String) -> bool: return d.tray_labels[i].text.ends_with("x%d" % Shop.stock[i])), id + " tray shows the real count")
	await shot(id + "_fixed")
	await press("Test it")
	check(d.stage == RepairDevice.Stage.DONE, id + " passes its test: " + d.find_problem())
	await wait(2.5)
	check(main.bench.job == null and main.player.enabled, id + " returned to walking")


