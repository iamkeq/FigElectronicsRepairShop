class_name TvDevice extends RepairDevice
## Swap the bulging capacitors, then turn the tuning knobs until the test picture is straight.

const CAPS := [Vector3(-0.13, 0.05, -0.08), Vector3(-0.05, 0.05, -0.08), Vector3(0.03, 0.05, -0.08),
	Vector3(-0.13, 0.05, 0.0), Vector3(-0.05, 0.05, 0.0), Vector3(0.03, 0.05, 0.0)]
const STEPS := 6
const BARS := ["fff0cf", "f6c431", "59d6c4", "4cc26a", "e87fa8", "e8483f", "3f8ff0"]

var caps: Array = []
var knobs: Array[RepairPart] = []
var error: Array[int] = [0, 0]  ## clicks away from correct, for the two knobs
var _bars: Array[Node3D] = []


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.76
	cover_away = Vector3(-0.58, 0.0, 0.05)
	var body := Color("8794ac")
	Kit.slab(self, Vector3(0.44, 0.02, 0.34), Vector3(0, 0.01, 0), body.darkened(0.3), 0.03)
	Kit.ring(self, Vector3(0.44, 0.09, 0.34), Vector3(0, 0.045, 0), body, 0.03)
	Kit.box(self, Vector3(0.4, 0.006, 0.3), Vector3(0, 0.024, 0), Color("1f63a8"), 0.002)
	Kit.box(self, Vector3(0.09, 0.05, 0.12), Vector3(0.14, 0.05, -0.06), Color("76839a"), 0.01)
	Kit.cyl(self, 0.03, 0.03, 0.02, Vector3(0.14, 0.083, -0.06), Color("d08a3a"), 12)
	var bad: Array[int] = [rng.randi_range(0, 2), rng.randi_range(3, 5)]
	for i in CAPS.size():
		var s := RepairPart.make(self, "slot", Vector3(0.06, 0.012, 0.06), Vector3(CAPS[i].x, 0.03, CAPS[i].z), i)
		Kit.cyl(s, 0.025, 0.025, 0.003, Vector3.ZERO, Color("d9dbe6"), 10)
		caps.append(null)
		_seat(_make_cap(i in bad), i)
	for i in 2:
		error[i] = rng.randi_range(1, STEPS - 1)
		var k := RepairPart.make(self, "knob", Vector3(0.07, 0.04, 0.06), Vector3(-0.09 + i * 0.13, 0.045, 0.085), i)
		knobs.append(k)
		Kit.cyl(k, 0.024, 0.028, 0.026, Vector3.ZERO, Color("f0a94a"), 10)
		Kit.box(k, Vector3(0.006, 0.004, 0.022), Vector3(0, 0.014, -0.01), Color("2a2233"), 0.001)
		Kit.label(self, ["LEAN", "ROLL"][i], Vector3(-0.035 + i * 0.13, 0.029, 0.085), 0.02, Color("ffffff"), true)
	# A little test screen beside the TV shows what the picture looks like.
	Kit.box(bench_only, Vector3(0.2, 0.02, 0.17), Vector3(0.37, 0.01, -0.12), Color("e4e9f0"), 0.006)
	Kit.box(bench_only, Vector3(0.175, 0.002, 0.145), Vector3(0.37, 0.021, -0.12), Color("10141d"), 0.001)
	for i in BARS.size():
		var b := Kit.box(bench_only, Vector3(0.021, 0.002, 0.1), Vector3.ZERO, Color(BARS[i]), 0.0005, 0.5)
		_bars.append(b)
	_cap_model(add_tray("capacitor", Vector3(0.36, 0, 0.1)), false)
	var lid := RepairPart.make(self, "cover", Vector3(0.44, 0.03, 0.34), Vector3(0, 0.1, 0))
	Kit.slab(lid, Vector3(0.445, 0.02, 0.345), Vector3.ZERO, body.lightened(0.08), 0.032)
	Kit.slab(lid, Vector3(0.17, 0.03, 0.13), Vector3(0, 0.02, 0), body.lightened(0.16), 0.022)
	for i in 5:
		Kit.box(lid, Vector3(0.12, 0.003, 0.01), Vector3(0, 0.011, 0.085 + i * 0.014), body.darkened(0.45), 0.0005)
	set_cover(lid)
	for x in [-0.19, 0.19]:
		for z in [-0.14, 0.14]:
			add_screw(Vector3(x, 0.114, z))
	_show_picture()
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var body := Color("8794ac")
	Detail.board(self, Rect2(-0.197, -0.147, 0.394, 0.294), 0.0272, Color("1f63a8"), 9, [], false)
	var d := Detail.new()
	d.case_inside(0.405, 0.3, 0.027, 0.082, body)
	d.feet(0.44, 0.34)
	# Flyback coil: copper windings, fins and a fat red lead.
	for i in 5:
		d.cyl(0.032, 0.0022, Vector3(0.14, 0.0755 + i * 0.0038, -0.06), Color("b06a2a"), Basis(), 14, 0.0, 0.3)
	for i in 6:
		d.box(Vector3(0.0935, 0.04, 0.003), Vector3(0.14, 0.05, -0.108 + i * 0.019), Color("54516a"), 0.0, 0.0008)
	d.box(Vector3(0.03, 0.001, 0.022), Vector3(0.115, 0.0756, -0.018), Color("f2c14e"), 0.0, 0.0003)
	d.build(self)
	var lead := MeshInstance3D.new()
	lead.mesh = Kit.cable_mesh(Vector3(0.14, 0.09, -0.06), Vector3(0.07, 0.03, -0.13), 0.012, 0.004)
	lead.material_override = Kit.mat(Color("d9493f"))
	add_child(lead)
	for k in knobs:
		var ring := Detail.new()
		ring.cyl(0.032, 0.002, Vector3(0, -0.012, 0), Color("2a3f5c"), Basis(), 16)
		for i in 10:
			var a := TAU * i / 10
			ring.box(Vector3(0.004, 0.022, 0.004), Vector3(sin(a) * 0.0255, 0.0, cos(a) * 0.0255), Color("c9822a"), a, 0.0008)
		ring.build(k)
	var bench := Detail.new()
	bench.box(Vector3(0.186, 0.004, 0.156), Vector3(0.37, 0.019, -0.12), Color("8d97a6"), 0.0, 0.001)
	for i in 2:
		bench.cyl(0.005, 0.004, Vector3(0.44 + i * 0.013, 0.021, -0.04), [Color("d9493f"), Color("4cc26a")][i], Basis(), 8, 0.6)
	bench.build(bench_only)
	var top := Detail.new()
	top.seam(Vector2(0.445, 0.345), 0.0101, body.darkened(0.2))
	top.vents(6, Vector3(0.05, 0.0012, 0.005), Vector3(0, 0, 0.012), Vector3(-0.15, 0.0102, -0.03), body.darkened(0.45))
	top.vents(6, Vector3(0.05, 0.0012, 0.005), Vector3(0, 0, 0.012), Vector3(0.15, 0.0102, -0.03), body.darkened(0.45))
	top.box(Vector3(0.09, 0.0015, 0.045), Vector3(0, 0.0355, 0), Color("ffffff"), 0.0, 0.0005)
	top.box(Vector3(0.09, 0.0018, 0.012), Vector3(0, 0.0356, -0.0165), Color("d9493f"), 0.0, 0.0004)
	for i in 3:
		top.box(Vector3(0.07 - i * 0.014, 0.0018, 0.002), Vector3(-i * 0.007, 0.0356, -0.003 + i * 0.007), Color("6b5a52"), 0.0, 0.0002)
	for x in [-0.12, 0.13]:
		top.cyl(0.009, 0.004, Vector3(x, 0.012, 0.115), Detail.STEEL, Basis(), 10, 0.0, 0.4)
		top.cyl(0.005, 0.007, Vector3(x, 0.013, 0.115), Detail.BLACK, Basis(), 8)
	top.build(cover)


func hint() -> String:
	return "Bulging, leaky capacitors are bad: bin them and fit new ones. Click the knobs until the test picture is straight."


func parts_needed() -> Dictionary:
	var n := 0
	for c in caps:
		if c == null or c.data.bad:
			n += 1
	return {"capacitor": n} if n > 0 else {}


func find_problem() -> String:
	for c in caps:
		if c == null:
			return "No power at all. A capacitor is missing."
	for c in caps:
		if c.data.bad:
			return "Pop! Fizz! There is still a bulging capacitor in there."
	if error[0] != 0 or error[1] != 0:
		return "There is a picture, but it is all crooked. Watch the test screen and turn the knobs."
	return ""


func look_spot() -> Vector3:
	for i in caps.size():
		if caps[i] == null or caps[i].data.bad:
			return CAPS[i]
	return knobs[0].position if error[0] != 0 else knobs[1].position


func set_repaired() -> void:
	super()
	for i in caps.size():
		if caps[i] == null or caps[i].data.bad:
			if caps[i]:
				caps[i].queue_free()
			_seat(_make_cap(false), i)
	error = [0, 0]
	_show_picture()


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind == "slot" and caps[part.index] == null:
			var i := part.index
			var c := place_held(CAPS[i])
			c.index = i
			caps[i] = c
			_show_picture()
		return
	if part == null:
		return
	match part.kind:
		"cap":
			if part.data.bad:
				caps[part.index] = null
				bin(part)
				_show_picture()
			elif part.data.item != "" and part.data.fresh:
				caps[part.index] = null
				hold(part, point)
			else:
				tell("That one looks healthy: flat on top and dry.")
		"tray":
			if not Shop.take("capacitor"):
				tell("No capacitors left. Order more at the computer.", "bad")
				return
			var c := _make_cap(false)
			c.data.fresh = true
			grab_from_tray(part, c, 0.0, point)
		"knob":
			error[part.index] = (error[part.index] + 1) % STEPS
			part.rotation.y -= TAU / STEPS
			Sfx.play("click")
			_show_picture()


func _show_picture() -> void:
	var powered := caps.all(func(c) -> bool: return c != null and not c.data.bad)
	for i in _bars.size():
		var lean: float = [0, 1, 2, 3, -2, -1][error[0]] * 0.13
		var roll: float = [0, 1, 2, 3, -2, -1][error[1]] * 0.009
		_bars[i].visible = powered
		_bars[i].rotation.y = lean
		_bars[i].position = Vector3(0.37 + (i - 3) * 0.022, 0.0225, -0.12 + roll * (1 if i % 2 == 0 else -1))


func _seat(c: RepairPart, i: int) -> void:
	c.position = CAPS[i]
	c.index = i
	caps[i] = c


func _make_cap(bad: bool) -> RepairPart:
	var c := RepairPart.make(self, "cap", Vector3(0.05, 0.05, 0.05), Vector3.ZERO)
	c.data = {"bad": bad, "item": "capacitor", "turn": 0.0, "fresh": false}
	_cap_model(c, bad)
	return c


func _cap_model(n: Node, bad: bool) -> void:
	Kit.cyl(n, 0.019, 0.019, 0.044, Vector3.ZERO, Color("3f6fd0"), 10)
	Kit.box(n, Vector3(0.012, 0.04, 0.004), Vector3(0, 0, 0.018), Color("d9e4ff"), 0.001)
	if bad:
		Kit.ball(n, 0.018, Vector3(0, 0.02, 0), Color("c9b58a"))
		Kit.ball(n, 0.009, Vector3(0.012, 0.028, 0.008), Color("7a4a1e"))
		Kit.ball(n, 0.007, Vector3(0.018, 0.012, 0.012), Color("7a4a1e"))
	else:
		Kit.cyl(n, 0.017, 0.017, 0.003, Vector3(0, 0.0235, 0), Color("d9dbe6"), 10)
