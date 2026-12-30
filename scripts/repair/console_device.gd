class_name ConsoleDevice extends RepairDevice
## The disc tray's gears have come loose. Only one order fits the pegs. Something may be jammed
## in the slot too, and the picture port may be burnt.

const RADII: Array[float] = [0.024, 0.037, 0.05]
const END := 0.02
const COLOURS := ["f6c431", "e8483f", "3f8ff0"]
const Y := 0.05
const Z := -0.045

var order: Array[int] = []  ## which gear belongs on each peg
var pegs: Array = [null, null, null]
var port_burnt := true
var port: RepairPart
var jam: RepairPart
var _peg_x: Array[float] = []
var _ends: Array[Node3D] = []


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.7
	cover_away = Vector3(-0.54, 0.0, -0.02)
	var body := Color("2f6fe0")
	Kit.slab(self, Vector3(0.42, 0.02, 0.32), Vector3(0, 0.01, 0), body.darkened(0.3), 0.03)
	Kit.ring(self, Vector3(0.42, 0.07, 0.32), Vector3(0, 0.035, 0), body, 0.03)
	Kit.box(self, Vector3(0.26, 0.008, 0.006), Vector3(-0.04, 0.045, 0.161), Color("10141d"), 0.001)
	Kit.cyl(self, 0.012, 0.012, 0.008, Vector3(0.15, 0.042, 0.161), Color("7ff0c0"), 10, 0.8).rotation.x = PI / 2
	Kit.box(self, Vector3(0.38, 0.005, 0.28), Vector3(0, 0.0225, 0), Color("1f9068"), 0.001)
	order = [0, 1, 2]
	for i in range(2, 0, -1):
		var j := rng.randi_range(0, i)
		var t := order[i]
		order[i] = order[j]
		order[j] = t
	var x := -0.15
	_ends.append(_gear_model(self, END, Color("d9dbe6")))
	_ends[0].position = Vector3(x, Y, Z)
	var last := END
	for i in 3:
		x += last + RADII[order[i]]
		last = RADII[order[i]]
		_peg_x.append(x)
		var p := RepairPart.make(self, "peg", Vector3(0.05, 0.03, 0.09), Vector3(x, 0.035, Z), i)
		Kit.cyl(p, 0.006, 0.006, 0.04, Vector3(0, 0.005, 0), Color("d9dbe6"), 8, 0.0, 0.4)
	x += last + END
	_ends.append(_gear_model(self, END, Color("d9dbe6")))
	_ends[1].position = Vector3(x, Y, Z)
	for i in 3:
		var g := RepairPart.make(bench_only, "gear", Vector3(RADII[i] * 2, 0.03, RADII[i] * 2), Vector3.ZERO, i)
		_gear_model(g, RADII[i], Color(COLOURS[i]))
		g.data = {"turn": 0.0, "pile": Vector3([0.29, 0.36, 0.48][i], 0.015, [-0.15, -0.07, -0.14][i])}
		g.position = g.data.pile
	port = RepairPart.make(self, "port", Vector3(0.09, 0.04, 0.05), Vector3(0.12, 0.04, 0.085))
	_port_model(true)
	jam = RepairPart.make(self, "jam", Vector3(0.09, 0.04, 0.07), Vector3(-0.09, 0.045, 0.085))
	Kit.box(jam, Vector3(0.075, 0.014, 0.055), Vector3.ZERO, Color("e0a860"), 0.005)
	Kit.box(jam, Vector3(0.06, 0.003, 0.042), Vector3(0, 0.0075, 0), Color("f6d68a"), 0.002)
	Kit.box(jam, Vector3(0.05, 0.003, 0.03), Vector3(0.004, 0.01, 0), Color("c9443c"), 0.001)
	var tray := add_tray("hdmi", Vector3(0.38, 0, 0.09))
	Kit.box(tray, Vector3(0.05, 0.016, 0.03), Vector3.ZERO, Color("d9dbe6"), 0.003)
	Kit.box(tray, Vector3(0.036, 0.006, 0.004), Vector3(0, 0, 0.015), Color("171c28"), 0.001)
	var lid := RepairPart.make(self, "cover", Vector3(0.42, 0.03, 0.32), Vector3(0, 0.08, 0))
	Kit.slab(lid, Vector3(0.425, 0.022, 0.325), Vector3.ZERO, body.lightened(0.1), 0.032)
	Kit.box(lid, Vector3(0.1, 0.003, 0.32), Vector3(-0.1, 0.0112, 0), Color("ffc22b"), 0.0005, 0.3)
	set_cover(lid)
	for p in [Vector3(-0.18, 0.094, -0.13), Vector3(0.18, 0.094, -0.13), Vector3(0.18, 0.094, 0.13)]:
		add_screw(p)
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var body := Color("2f6fe0")
	var keep: Array[Rect2] = [Rect2(-0.19, Z - 0.075, 0.38, 0.15)]
	Detail.board(self, Rect2(-0.183, -0.133, 0.366, 0.266), 0.025, Color("1f9068"), 11, keep)
	var d := Detail.new()
	d.case_inside(0.385, 0.28, 0.025, 0.062, body)
	d.feet(0.42, 0.32)
	# A steel plate and guide rails under the gears.
	d.box(Vector3(0.33, 0.001, 0.09), Vector3(0, 0.0255, Z), Color("7f8596"), 0.0, 0.0003, 0.0, 0.3)
	for z in [-0.04, 0.04]:
		d.box(Vector3(0.33, 0.004, 0.004), Vector3(0, 0.027, Z + z), Detail.STEEL, 0.0, 0.0006, 0.0, 0.4)
	d.box(Vector3(0.28, 0.02, 0.004), Vector3(-0.04, 0.045, 0.1595), body.lightened(0.14), 0.0, 0.0015)
	d.cyl(0.016, 0.006, Vector3(0.15, 0.042, 0.16), Detail.STEEL, Detail.FRONT, 14, 0.0, 0.4)
	for x in [-0.15, -0.12]:
		d.box(Vector3(0.018, 0.008, 0.004), Vector3(x, 0.024, 0.1605), Color("10141d"), 0.0, 0.001)
	d.build(self)
	var top := Detail.new()
	top.seam(Vector2(0.425, 0.325), 0.0111, body.darkened(0.3))
	top.vents(9, Vector3(0.12, 0.0012, 0.005), Vector3(0, 0, 0.012), Vector3(0.09, 0.0112, -0.045), body.darkened(0.45))
	for x in [-0.153, -0.047]:
		top.box(Vector3(0.004, 0.0032, 0.32), Vector3(x, 0.0112, 0), Color("ffffff"), 0.0, 0.0006)
	top.cyl(0.026, 0.004, Vector3(-0.1, 0.0125, 0.02), Color("1c2231"), Basis(), 20)
	top.build(cover)
	Kit.label(cover, "F", Vector3(-0.1, 0.0148, 0.02), 0.036, Color("ffc22b"), true)


func hint() -> String:
	return "Put the loose gears on the pegs so each one touches the next. Check for anything burnt, or anything that is not a disc."


func parts_needed() -> Dictionary:
	return {"hdmi": 1} if port_burnt else {}


func find_problem() -> String:
	for i in 3:
		if pegs[i] == null:
			return "The disc tray whirs but does not move. A peg has no gear."
	for i in 3:
		if pegs[i].index != order[i]:
			return "CRUNCH. The gears do not line up. Try another order."
	if is_instance_valid(jam) and jam.collision_layer != 0:
		return "The tray jams on something. Is that... toast?"
	if port_burnt:
		return "It runs, but there is no picture. The port at the back looks burnt."
	return ""


func look_spot() -> Vector3:
	for i in 3:
		if pegs[i] == null or pegs[i].index != order[i]:
			return Vector3(_peg_x[i], Y, Z)
	return jam.position if is_instance_valid(jam) and jam.collision_layer != 0 else port.position


func set_repaired() -> void:
	super()
	for g in find_children("*", "", true, false):
		if g is RepairPart and g.kind == "gear":
			if g.get_parent() != self:
				g.reparent(self, false)
			var i := order.find(g.index)
			g.position = Vector3(_peg_x[i], Y, Z)
			pegs[i] = g
	if is_instance_valid(jam):
		jam.collision_layer = 0
		jam.queue_free()
	port_burnt = false
	_port_model(false)


func test() -> void:
	super()
	if stage == Stage.DONE:
		for i in 3:
			_spin(pegs[i], RADII[order[i]], -1 if i % 2 == 0 else 1)
		_spin(_ends[0], END, 1)
		_spin(_ends[1], END, 1)


func drop_held() -> void:
	if held:
		var g := held
		held = null
		g.collision_layer = 4
		g.reparent(bench_only, false)
		g.position = g.data.pile


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "peg" and pegs[part.index] == null:
			pegs[part.index] = place_held(Vector3(_peg_x[part.index], Y, Z))
		elif point.x > 0.23:
			drop_held()
			Sfx.play("click")
		return
	if part == null:
		return
	match part.kind:
		"gear":
			var at := pegs.find(part)
			if at >= 0:
				pegs[at] = null
			if part.get_parent() == bench_only:
				part.reparent(self, false)
			hold(part, point)
		"jam":
			bin(part)
			tell("You pull out a slice of toast. With jam. A real jam.", "good")
		"port", "tray":
			if not port_burnt:
				tell("The picture port is fine.")
			elif Shop.take("hdmi"):
				port_burnt = false
				_port_model(false)
				Sfx.play("place")
				tell("New picture port fitted.", "good")
			else:
				tell("No spare picture ports. Order one at the computer.", "bad")


func _spin(n: Node3D, radius: float, way: int) -> void:
	create_tween().tween_property(n, "rotation:y", n.rotation.y + way * 0.14 / radius, 1.3)


func _gear_model(parent: Node, radius: float, colour: Color) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	Kit.cyl(n, radius - 0.004, radius - 0.004, 0.014, Vector3.ZERO, colour, 16)
	var teeth := int(radius * 320)
	for i in teeth:
		var a := TAU * i / teeth
		var t := Kit.box(n, Vector3(0.008, 0.012, 0.007), Vector3(cos(a), 0, sin(a)) * (radius - 0.002), colour, 0.001)
		t.rotation.y = -a
	Kit.cyl(n, 0.009, 0.009, 0.016, Vector3.ZERO, Color("2a2233"), 8)
	return n


func _port_model(burnt: bool) -> void:
	for c in port.get_children():
		if not c is CollisionShape3D:
			c.queue_free()
	var n := Node3D.new()
	port.add_child(n)
	Kit.box(n, Vector3(0.07, 0.022, 0.036), Vector3.ZERO, Color("2a2024") if burnt else Color("d9dbe6"), 0.004)
	Kit.box(n, Vector3(0.05, 0.004, 0.02), Vector3(0, 0.011, 0), Color("ff7a3c") if burnt else Color("171c28"), 0.001, 0.5 if burnt else 0.0)
