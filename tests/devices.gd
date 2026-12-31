extends TestDriver
## Repairs every newer device at the bench with the real mouse.
## godot --path . res://tests/devices.tscn -- [a|b|c|d|e|f|g] [screenshot folder]


func run_test() -> void:
	main.visitors.clear()
	for id in Shop.stock:
		Shop.stock[id] = 5
	Shop.changed.emit()
	await wait(0.3)
	if args.size() == 0 or args[0] == "a":
		await fix("laptop", _laptop)
		await fix("handheld", _handheld)
		await fix("pc", _pc)
	if args.size() == 0 or args[0] == "c":
		await fix("console", _console)
		await fix("tv", _tv)
	if args.size() == 0 or args[0] == "d":
		await fix("cassette", _cassette)
		await fix("pad", _pad)
		await fix("printer", _printer)
	if args.size() == 0 or args[0] == "e":
		await fix("cabinet", _cabinet)
		await fix("crt", _crt)
		await fix("watch", _watch)
	if args.size() == 0 or args[0] == "b":
		await fix("pc_gaming", _build)
		await fix("pc_up_gpu", _pc_upgrade)
		await fix("phone_battery", _battery)
		await fix("phone_swap", _swap)
	if args.size() == 0 or args[0] == "f":
		await fix("headphones", _headphones)
		await fix("cartridge", _cartridge)
		await fix("record", _record)
		_older()
	if args.size() == 0 or args[0] == "g":
		await fix("vacuum", _vacuum)
		await fix("drive", _drive)
		await fix("camera", _camera)
		await fix("drone", _drone)
	finish()


func fix(kind: String, how: Callable) -> void:
	var c := Customer.new()
	c.setup({"purpose": "", "name": kind, "id": kind, "thanks": ""})
	c.position = Vector3(2, 0, 2.5)
	main.add_child(c)
	var j := RepairJob.new()
	j.kind = kind
	j.title = kind
	j.customer = c
	j.info = j.customer.info
	j.device = main._make_device({"device": kind})
	c.job = j
	main.jobs.append(j)
	j.completed.connect(main._job_done.bind(j))
	main._to_rack(j)
	var d := j.device
	if d.stage == RepairDevice.Stage.CLOSED:
		await open_job(kind)
	else:
		await stand(Vector3(Main.RACK_X[0], 0.02, -1.95), Vector3(Main.RACK_X[0], 1.62, -3.06))
		await key(KEY_E)
		await wait(0.3)
	await shot(kind + "_open")
	await how.call(d)
	await pass_test(kind, d)
	check(j.done, kind + " job is done")
	main.line.clear()
	main.jobs.clear()
	c.queue_free()
	d.queue_free()
	await wait(0.1)


func drag_part(p: Node3D, to: Node3D) -> void:
	await tap(p)
	await click(at(to))
	await wait(0.25)


func _laptop(d: LaptopDevice) -> void:
	for i in 3:
		await tap(d.spill)
	var loose := d.slots.keys().filter(func(l: String) -> bool: return d.slots[l] == null)
	# Two keys the wrong way round first.
	var target := loose.duplicate()
	target[0] = loose[1]
	target[1] = loose[0]
	for i in loose.size():
		await drag_part(_key(d, loose[i]), _slot(d, target[i]))
	await fail_test(d, "two keys swapped")
	await tap(_key(d, loose[0]))
	await click(main.bench.camera.unproject_position(d.global_position + Vector3(0.45, 0.06, 0.1)))
	await drag_part(_key(d, loose[1]), _slot(d, loose[1]))
	await drag_part(_key(d, loose[0]), _slot(d, loose[0]))


func _key(d: Node, letter: String) -> RepairPart:
	return d.find_children("*", "", true, false).filter(func(p: Node) -> bool: return p is RepairPart and p.kind == "key" and p.data.letter == letter)[0]


func _slot(d: Node, letter: String) -> RepairPart:
	return d.find_children("*", "", true, false).filter(func(p: Node) -> bool: return p is RepairPart and p.kind == "slot" and p.data.letter == letter)[0]


func _screen(d: Node3D, p: Vector2) -> Vector2:
	return main.bench.camera.unproject_position(d.global_position + Vector3(p.x, 0.06, p.y))


func _trace(d: HandheldDevice, i: int) -> void:
	var pts: Array = HandheldDevice.TRACKS[i]
	await move_mouse(at(part(d, "pad", i)))
	await button(at(part(d, "pad", i)), true)
	for k in pts.size() - 1:
		for s in 6:
			await move_mouse(_screen(d, pts[k].lerp(pts[k + 1], (s + 1) / 6.0)))
	await button(_screen(d, pts[-1]), false)
	await wait(0.2)
	check(d.soldered[i], "track %d soldered" % i)


func _handheld(d: HandheldDevice) -> void:
	# Cutting the corner must count as a slip.
	await move_mouse(at(part(d, "pad", 0)))
	await button(at(part(d, "pad", 0)), true)
	await move_mouse(_screen(d, Vector2(-0.02, 0.06)))
	await button(_screen(d, Vector2(-0.02, 0.06)), false)
	check(d.slips == 1 and not d.soldered[0], "straying off the track slips")
	await _trace(d, 0)
	await _trace(d, 1)
	await shot("handheld_soldered")
	await fail_test(d, "hidden track")
	await tap(d.shield)
	await _trace(d, 2)


func _cassette(d: CassetteDevice) -> void:
	await fail_test(d, "tape hanging out")
	var c := CassetteDevice.REELS[1]
	await move_mouse(_screen(d, Vector2(c.x + 0.025, c.z)))
	await button(_screen(d, Vector2(c.x + 0.025, c.z)), true)
	for i in 16 * 5:
		if d.loose <= 0.0:
			break
		var a := (i + 1) * TAU / 16 * d.way
		await move_mouse(_screen(d, Vector2(c.x + cos(a) * 0.025, c.z + sin(a) * 0.025)))
		if i == 24:
			await shot("cassette_winding")
	await button(_screen(d, Vector2(c.x + 0.025, c.z)), false)
	check(d.loose <= 0.0, "the tape is wound in")
	await fail_test(d, "snapped belt")
	await tap(d.belt)
	await fail_test(d, "no belt")
	await tap(part(d, "tray"))
	await click(at(part(d, "wheel", 0)))
	await move_mouse(_screen(d, Vector2(0.14, 0.02)))
	await shot("cassette_belt")
	await click(at(part(d, "wheel", 1)))
	await wait(0.2)
	check(d.belt != null and not d.belt.data.snapped, "new belt fitted")


func _pad(d: PadDevice) -> void:
	await wait(1.0)
	await fail_test(d, "drifting stick")
	await tap(d.sticks[d.worn])
	await fail_test(d, "missing stick")
	await tap(part(d, "tray"))
	await click(at(part(d, "slot", d.worn)))
	await wait(0.2)
	await shot("pad_tester")
	await fail_test(d, "stick not set")
	await move_mouse(at(part(d, "set")))
	await until("the dot to cross the middle", func() -> bool: return d.dot(d.worn).length() < PadDevice.MIDDLE * 0.4, 20.0)
	await tap(part(d, "set"))
	check(d.centred[d.worn], "the new stick is set")


func _printer(d: PrinterDevice) -> void:
	await fail_test(d, "paper jam")
	var from := at(d.paper)
	await move_mouse(from)
	await button(from, true)
	var z: float = d.paper.position.z
	for i in 170:
		if d.paper == null or not d.pulling:
			break
		z += 0.001
		await move_mouse(_screen(d, Vector2(0, z)))
		if i == 80:
			await shot("printer_pulling")
	await button(_screen(d, Vector2(0, z)), false)
	check(d.paper == null and d.scraps.is_empty(), "the page comes out whole when pulled slowly")
	await fail_test(d, "empty ink")
	for i in 4:
		if d.inks[i].data.empty:
			await tap(d.inks[i])
			await tap(part(d, "fresh", i))
			await click(at(part(d, "slot", i)))
			await wait(0.2)


func _console(d: ConsoleDevice) -> void:
	for g in 3:
		await drag_part(part(d, "gear", g), part(d, "peg", (d.order.find(g) + 1) % 3))
	await fail_test(d, "gears in the wrong order")
	for g in 3:
		var held_gear := part(d, "gear", g)
		await tap(held_gear)
		await click(main.bench.camera.unproject_position(d.global_position + Vector3(0.5, 0.06, -0.02)))
		await wait(0.1)
	for g in 3:
		await drag_part(part(d, "gear", g), part(d, "peg", d.order.find(g)))
	await fail_test(d, "toast")
	await tap(d.jam)
	await fail_test(d, "burnt port")
	await tap(d.port)


func _tv(d: TvDevice) -> void:
	await fail_test(d, "bulging capacitor")
	for i in 6:
		if d.caps[i].data.bad:
			await tap(d.caps[i])
			await drag_part(part(d, "tray"), part(d, "slot", i))
	await fail_test(d, "crooked picture")
	await shot("tv_crooked")
	for k in 2:
		for n in 6:
			if d.error[k] != 0:
				await tap(d.knobs[k])


func _pc(d: PcDevice) -> void:
	for n in d.dust.duplicate():
		await tap(n)
	if d.fitted.ram.data.burnt:
		await tap(d.fitted.ram)
		await drag_part(part(d, "tray"), _pc_slot(d, "ram"))
	if not d.gpu_seated:
		await tap(d.fitted.gpu)
	if not d.cable_in:
		await tap(d.cable)


func _pc_slot(d: Node, slot: String) -> RepairPart:
	return d.find_children("*", "", true, false).filter(func(p: Node) -> bool: return p is RepairPart and p.kind == "slot" and p.data.slot == slot)[0]


func _pc_tray(d: Node, item: String) -> RepairPart:
	return d.find_children("*", "", true, false).filter(func(p: Node) -> bool: return p is RepairPart and p.kind == "tray" and p.data.item == item)[0]


func _build(d: PcDevice) -> void:
	for item in ["cpu", "ram", "ssd", "psu", "gpu"]:
		await drag_part(_pc_tray(d, item), _pc_slot(d, item))
		check(d.fitted[item] != null, item + " fitted")
	await fail_test(d, "power lead")
	await tap(d.cable)
	await fail_test(d, "basic graphics in a gaming PC")
	await tap(d.fitted.gpu)
	await tap(_pc_tray(d, "gpu"))
	await drag_part(_pc_tray(d, "gpu_pro"), _pc_slot(d, "gpu"))


func _pc_upgrade(d: PcDevice) -> void:
	await fail_test(d, "old card")
	await tap(d.fitted.gpu)
	await drag_part(part(d, "tray"), _pc_slot(d, "gpu"))


func _battery(d: PhoneBatteryDevice) -> void:
	await tap(d.lead)
	await tap(d.battery)
	await drag_part(part(d, "tray"), part(d, "slot"))
	await fail_test(d, "lead unplugged")
	await tap(d.lead)


func _swap(d: PhoneSwapDevice) -> void:
	await tap(part(d, "tray"))
	await tap(d.sim)
	await click(_screen(d, Vector2(0.1, 0.0)))
	await wait(0.3)
	await fail_test(d, "photos missing")
	await tap(part(d, "cable"))


func _cabinet(d: CabinetDevice) -> void:
	await fail_test(d, "no power")
	for t in d.tiles:
		if t.data.used:
			while CabinetDevice.SHAPES[t.data.shape].any(func(s: int) -> bool: return not (s + t.data.right) % 4 in d._open_sides(t)):
				await tap(t)
	check(not d.lit.has(false), "all three lamps are lit")
	await shot("cabinet_lit")
	await fail_test(d, "stuck coin")
	await tap(d.coin)


## Drags around a knob in small steps, the way a hand would.
func _knob(d: CrtDevice, i: int) -> void:
	var on := func(angle: float) -> Vector2:
		var a := deg_to_rad(angle)
		return main.bench.camera.unproject_position(d.to_global(Vector3(CrtDevice.KNOBS[i].x, 0.06, CrtDevice.KNOBS[i].z) + Vector3(cos(a), 0, sin(a)) * 0.02))
	var from: float = d.value[i]
	await move_mouse(on.call(0.0))
	await button(on.call(0.0), true)
	var steps := int(absf(d.target[i] - from) / 6.0) + 1
	for k in steps:
		await move_mouse(on.call((d.target[i] - from) * (k + 1) / steps))
	await button(on.call(d.target[i] - from), false)
	await wait(0.2)
	check(d.is_right(i), "%s knob is right (%d of %d)" % [CrtDevice.NAMES[i], d.value[i], d.target[i]])


func _crt(d: CrtDevice) -> void:
	await fail_test(d, "magnet")
	await tap(d.magnet)
	await fail_test(d, "rolling")
	await _knob(d, 0)
	await fail_test(d, "red ghost")
	await _knob(d, 1)
	await shot("crt_blue_left")
	await _knob(d, 2)


func _watch(d: WatchDevice) -> void:
	await fail_test(d, "swollen battery")
	await tap(d.glass)
	check(not d.off, "the glue holds the screen down")
	var gun := at(d.gun)
	await move_mouse(gun)
	var t := 0.0
	while d.soft < 1.0 and t < 15.0:
		await button(gun, true)
		while d.heat < 0.72 and d.soft < 1.0 and t < 15.0:
			await wait(0.03)
			t += 0.03
		await button(gun, false)
		if d.soft < 1.0:
			await shot("watch_heat")
		while d.heat > 0.55 and d.soft < 1.0 and t < 15.0:
			await wait(0.03)
			t += 0.03
	check(d.soft >= 1.0 and d.mistakes == 1, "warmed without burning it (%.1f s)" % t)
	# Too fast chips the glass, slowly works.
	var from := at(d.glass)
	await move_mouse(from)
	await button(from, true)
	await move_mouse(from + Vector2(-90, 0))
	await button(from + Vector2(-90, 0), false)
	check(d.mistakes == 2 and not d.off, "pulling too fast chips a corner")
	await wait(0.4)
	from = at(d.glass)
	await move_mouse(from)
	await button(from, true)
	for i in 200:
		if d.off:
			break
		await move_mouse(from + Vector2(-1.5 * i, 0))
		await wait(0.02)
	await button(from, false)
	check(d.off and d.mistakes == 2, "eased the screen off")
	await wait(0.5)
	await shot("watch_bare")
	await tap(d.battery)
	await fail_test(d, "no battery")
	await drag_part(part(d, "tray"), part(d, "slot"))
	check(d.battery != null and not d.battery.data.old, "new battery in")


## Holds the button on something and moves it along the bench, a little at a time.
func slide(p: Node3D, by: Callable, done: Callable) -> void:
	var from := at(p)
	await move_mouse(from)
	await button(from, true)
	for i in 160:
		if done.call():
			break
		from += by.call()
		await move_mouse(from)
	await button(from, false)
	await wait(0.2)


func _headphones(d: PhonesDevice) -> void:
	await fail_test(d, "a broken cable")
	var low := -1
	var high := PhonesDevice.LINKS
	while not d.found and d.pokes < 9:
		var i := (low + high) / 2
		await tap(d.links[i])
		if i > d.broken:
			high = i
		elif i < d.broken:
			low = i
	check(d.found and d.pokes <= PhonesDevice.FREE_POKES, "found the break in %d pokes" % d.pokes)
	await shot("headphones_found")
	await fail_test(d, "bare wires")
	await drag_part(d.sleeve, d.links[d.broken])
	check(not d.mended, "the sleeve waits for the twist")
	for i in 3:
		await tap(d.links[d.broken])
	await fail_test(d, "no sleeve")
	await drag_part(d.sleeve, d.links[d.broken])
	check(d.mended, "sleeve on")
	await shot("headphones_mended")


func _cartridge(d: CartridgeDevice) -> void:
	await fail_test(d, "dirty contacts")
	var z := CartridgeDevice.PIN_Z
	var points: Array[Vector2] = []
	for i in CartridgeDevice.PINS:
		for k in 5:
			points.append(main.bench.camera.unproject_position(d.global_position + Vector3(d.pins[i].position.x, 0.018, z + (0.022 if k % 2 else -0.022))))
	await move_mouse(points[0])
	await button(points[0], true)
	for i in points.size():
		await move_mouse(points[i])
		if i == 22:
			await shot("cartridge_scrub")
	await button(points[-1], false)
	check(d.dirty() == 0, "scrubbed every contact (%d left)" % d.dirty())
	await fail_test(d, "flat battery")
	await tap(d.battery)
	await wait(0.5)
	await drag_part(part(d, "tray"), part(d, "slot"))
	check(d.battery != null and not d.battery.data.dead, "new battery in")
	await fail_test(d, "nothing soldered")
	var was := d.mistakes
	for hold_for: float in [0.4, 2.2, 1.2]:  # too short, too long, just right
		await move_mouse(at(part(d, "tab", 0)))
		await button(at(part(d, "tab", 0)), true)
		await wait(hold_for)
		if hold_for == 1.2:
			await shot("cartridge_solder")
		await button(at(part(d, "tab", 0)), false)
		check(d.joints[0] == {0.4: "cold", 2.2: "burnt", 1.2: "good"}[hold_for], "soldering for %.1f s is %s" % [hold_for, d.joints[0]])
	check(d.mistakes == was + 1, "only the burnt one costs anything")
	await button(at(part(d, "tab", 1)), true)
	await wait(1.2)
	await button(at(part(d, "tab", 1)), false)


func _record(d: RecordDevice) -> void:
	await fail_test(d, "bent needle")
	await tap(d.needle)
	await wait(0.5)
	await drag_part(part(d, "tray"), part(d, "head"))
	check(d.needle != null and not d.needle.data.bad, "new needle on")
	await fail_test(d, "arm out of balance")
	await slide(d.weight, func() -> Vector2: return Vector2(0, -2.0 if d.balance < d.balance_at else 2.0), func() -> bool: return absf(d.balance - d.balance_at) < 0.03)
	check(d.balanced() and d.music.playing, "the arm balances, and the song starts")
	await wait(0.5)
	await shot("record_playing")
	check(d.pace() != 1.0, "at the wrong speed")
	await fail_test(d, "wrong speed")
	await slide(d.grip, func() -> Vector2: return Vector2(0, -2.0 if d.speed < d.speed_at else 2.0), func() -> bool: return absf(d.speed - d.speed_at) < 0.03)
	check(d.in_tune(), "in tune")


func _older() -> void:
	var rng := RandomNumberGenerator.new()
	var gray := 0
	for i in 30:
		rng.seed = i
		var g := Guests._repair("record", rng)
		if "head_aged" in str(g.look.head) and CustomerCreator.GREY.any(func(c: String) -> bool: return c in str(g.look)):
			gray += 1
	check(gray == 30, "everyone with a record player is older (%d of 30)" % gray)


func _vacuum(d: VacuumDevice) -> void:
	await fail_test(d, "hair")
	var was := d.mistakes
	await _pull(d, range(6).filter(func(i: int) -> bool: return d.is_pinned(i))[0])
	check(d.mistakes == was + 1 and d.hair_left() == 6, "a pinned strand snags")
	for i in [5, 4, 3, 2, 1, 0]:
		await _pull(d, i)
	check(d.hair_left() == 0, "all the hair is off")
	await fail_test(d, "sock")
	await tap(d.roller)
	await wait(0.4)
	await shot("vacuum_sock")
	await tap(d.sock)
	await fail_test(d, "roller out")
	await tap(d.roller)
	await wait(0.4)
	await fail_test(d, "worn side brush")
	await tap(d.side)
	await wait(0.4)
	await drag_part(part(d, "tray"), part(d, "hub"))


## Clicks a strand at a spot where nothing covers it.
func _pull(d: VacuumDevice, i: int) -> void:
	var p: RepairPart = d.strands[i].part
	for s: CollisionShape3D in p.find_children("*", "CollisionShape3D", true, false):
		var spot: Vector2 = main.bench.camera.unproject_position(s.global_position)
		if main.bench._pick(spot) == p:
			await click(spot)
			await wait(0.15)
			return
	check(false, "strand %d can be clicked somewhere" % i)


func _drive(d: DriveDevice) -> void:
	await fail_test(d, "stuck arm")
	await tap(d.arm)
	await wait(0.4)
	await shot("drive_scrambled")
	await fail_test(d, "scrambled photo")
	for i in d.tiles.size():
		if d.tiles[i].index != i:
			var from := range(d.tiles.size()).filter(func(k: int) -> bool: return d.tiles[k].index == i)[0] as int
			await tap(d.tiles[from])
			await tap(d.tiles[i])
			await wait(0.2)
	check(d.whole(), "the photo is whole after %d swaps" % d.swaps)


func _camera(d: CameraDevice) -> void:
	await fail_test(d, "empty barrel")
	await tap(d.lenses[d._cracked])
	await wait(0.4)
	check(d.lenses.size() == 3, "cracked lens gone")
	await tap(part(d, "tray"))
	await click(main.bench.camera.unproject_position(d.global_position + CameraDevice.SPOTS[d.held.data.spot]))
	await wait(0.3)
	check(d.held == null and d.lenses.size() == 4, "new lens on the bench")
	# The narrowest first is wrong.
	var by_size := func(i: int) -> RepairPart: return d.lenses.filter(func(l: RepairPart) -> bool: return l.index == i)[0]
	await drag_part(by_size.call(3), part(d, "barrel"))
	for i in 3:
		await drag_part(by_size.call(i), d.stack[-1])
	await fail_test(d, "wrong order")
	for i in 4:
		var top: RepairPart = d.stack[-1]
		await tap(top)
		await click(main.bench.camera.unproject_position(d.global_position + CameraDevice.SPOTS[top.data.spot]))
		await wait(0.25)
	check(d.stack.is_empty(), "taken apart again")
	for i in 4:
		await drag_part(by_size.call(i), part(d, "barrel") if i == 0 else d.stack[-1])
	await shot("camera_blurry")
	await fail_test(d, "out of focus")
	await slide(d.grip, func() -> Vector2: return Vector2(2.0 if d.focus < d.target else -2.0, 0), func() -> bool: return absf(d.focus - d.target) < 0.02)
	check(d.in_focus(), "in focus")


func _drone(d: DroneDevice) -> void:
	await fail_test(d, "broken propeller")
	var was := d.mistakes
	await tap(d.pack)
	check(d.mistakes == was + 1 and not d.flying, "it will not fly with a broken propeller")
	for i in 4:
		if d.props[i].data.bad:
			await tap(d.props[i])
			await wait(0.4)
			await tap(part(d, "tray"))
			if DroneDevice.WAYS[i] != "cw":
				await key(KEY_R)
			await click(at(part(d, "motor", i)))
			await wait(0.3)
			check(d.fits(i), "new propeller turns the right way")
	await fail_test(d, "two swapped")
	var wrong := range(4).filter(func(i: int) -> bool: return not d.fits(i))
	check(wrong.size() == 2, "two are on each other's motors")
	# Put one aside by swapping through the other: lift both, one at a time, with a free motor between.
	var spare := range(4).filter(func(i: int) -> bool: return not i in wrong)[0] as int
	await _move(d, wrong[0], -1)
	await _move(d, wrong[1], wrong[0])
	await _move(d, -1, wrong[1])
	check(d._props_problem() == "", "every propeller matches (%d stayed)" % spare)
	await fail_test(d, "not level")
	await tap(d.pack)
	check(d.flying, "it takes off")
	var t := 0.0
	was = d.mistakes
	var pressed := -1
	while d.flying and t < 25.0:
		var want := -1
		var best := 0.12
		for i in 4:
			var m: Vector3 = DroneDevice.MOTORS[i]
			var high := -d.tilt.dot(Vector2(m.x, m.z).normalized())
			if high > best:
				best = high
				want = i
		if want != pressed:
			if pressed >= 0:
				await button(at(part(d, "motor", pressed)), false)
			if want >= 0:
				await move_mouse(at(part(d, "motor", want)))
				await button(at(part(d, "motor", want)), true)
			pressed = want
		if t == 0.0:
			await shot("drone_flying")
		await wait(0.03)
		t += 0.05
	if pressed >= 0:
		await button(Vector2(5, 300), false)
	check(d.level and d.mistakes == was, "held it steady for two seconds (%.1f s)" % t)


## Moves an old propeller between motors. -1 is the spot beside the drone.
func _move(d: DroneDevice, from: int, to: int) -> void:
	var rest: Vector2 = main.bench.camera.unproject_position(d.global_position + DroneDevice.REST)
	if from >= 0:
		await tap(d.props[from])
	else:
		await click(rest)
	await wait(0.1)
	await click(at(part(d, "motor", to)) if to >= 0 else rest)
	await wait(0.3)
