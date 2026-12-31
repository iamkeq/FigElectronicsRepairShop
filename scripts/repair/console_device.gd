class_name ConsoleDevice extends RepairDevice
## The disc tray's gears have come loose. Only one order fits the pegs. Something may be jammed
## in the slot too, and the picture port may be burnt.

const RADII: Array[float] = [0.024, 0.037, 0.05]
const END := 0.02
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
	DeviceModels.put(self, "console_body")
	order = [0, 1, 2]
	for i in range(2, 0, -1):
		var j := rng.randi_range(0, i)
		var t := order[i]
		order[i] = order[j]
		order[j] = t
	var x := -0.15
	_ends.append(DeviceModels.put(self, "console_gear_end", Vector3(x, Y, Z)))
	var last := END
	for i in 3:
		x += last + RADII[order[i]]
		last = RADII[order[i]]
		_peg_x.append(x)
		var p := RepairPart.make(self, "peg", Vector3(0.05, 0.03, 0.09), Vector3(x, 0.035, Z), i)
		DeviceModels.put(p, "console_peg")
	x += last + END
	_ends.append(DeviceModels.put(self, "console_gear_end", Vector3(x, Y, Z)))
	for i in 3:
		var g := RepairPart.make(bench_only, "gear", Vector3(RADII[i] * 2, 0.03, RADII[i] * 2), Vector3.ZERO, i)
		DeviceModels.put(g, "console_gear_%d" % i)
		g.data = {"turn": 0.0, "pile": Vector3([0.29, 0.36, 0.48][i], 0.015, [-0.15, -0.07, -0.14][i])}
		g.position = g.data.pile
	port = RepairPart.make(self, "port", Vector3(0.09, 0.04, 0.05), Vector3(0.12, 0.04, 0.085))
	_port_model(true)
	jam = RepairPart.make(self, "jam", Vector3(0.09, 0.04, 0.07), Vector3(-0.09, 0.045, 0.085))
	DeviceModels.put(jam, "console_jam")
	DeviceModels.put(add_tray("hdmi", Vector3(0.38, 0, 0.09)), "console_port")
	var lid := RepairPart.make(self, "cover", Vector3(0.42, 0.03, 0.32), Vector3(0, 0.08, 0))
	DeviceModels.put(lid, "console_lid")
	set_cover(lid)
	for p in [Vector3(-0.18, 0.094, -0.13), Vector3(0.18, 0.094, -0.13), Vector3(0.18, 0.094, 0.13)]:
		add_screw(p)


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


func _port_model(burnt: bool) -> void:
	for c in port.get_children():
		if not c is CollisionShape3D:
			c.queue_free()
	DeviceModels.put(port, "console_port_burnt" if burnt else "console_port")
