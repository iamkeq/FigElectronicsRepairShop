class_name BatteryDevice extends RepairDevice
## Batteries must match the + and - marks. A crusty contact can be hiding under one of them.

const LENGTH := 0.12
const GAP := 0.052

var facing: Array[int] = []  ## 1 when a slot's + end is on the right
var fitted: Array = []  ## RepairPart or null for each slot
var crust: RepairPart
var slot_count := 0
var scrubs_left := 0


func setup(slots: int, robot: bool, crusty: bool) -> void:
	slot_count = slots
	var body := Color("e8743b") if robot else Color("5f6f92")
	var deep := slots * GAP + 0.05
	view_distance = 0.5
	set_meta("robot", robot)
	if robot:
		Kit.box(self, Vector3(0.24, 0.05, deep), Vector3(0, 0.025, 0), body, 0.012)
		Kit.box(self, Vector3(0.15, 0.07, 0.11), Vector3(0, 0.035, -deep / 2 - 0.06), Color("f2c14e"), 0.015)
		for x in [-0.035, 0.035]:
			Kit.cyl(self, 0.016, 0.016, 0.01, Vector3(x, 0.073, -deep / 2 - 0.065), Color("7ff0e0"), 8, 1.2)
			Kit.box(self, Vector3(0.05, 0.05, 0.1), Vector3(x * 1.8, 0.025, deep / 2 + 0.05), Color("4a5670"), 0.012)
		for x in [-0.15, 0.15]:
			Kit.box(self, Vector3(0.05, 0.05, 0.17), Vector3(x, 0.025, 0), Color("4a5670"), 0.012)
	else:
		Kit.box(self, Vector3(0.2, 0.05, deep + 0.26), Vector3(0, 0.025, -0.1), body, 0.012)
		for i in 9:
			Kit.box(self, Vector3(0.03, 0.012, 0.022), Vector3((i % 3 - 1) * 0.05, 0.052, -0.13 - (i / 3) * 0.04),
				Color("e2574c") if i == 7 else Color("aeb4d6"), 0.004)
	Kit.box(self, Vector3(LENGTH + 0.05, 0.004, slots * GAP + 0.006), Vector3(0, 0.051, 0), Color("171c28"), 0.001)
	for i in slots:
		var z := _slot_z(i)
		facing.append(1 if i % 2 == 0 else -1)
		var dir := facing[i]
		var slot := RepairPart.make(self, "slot", Vector3(LENGTH + 0.05, 0.02, GAP), Vector3(0, 0.056, z), i)
		slot.data = {}
		Kit.label(self, "+", Vector3(dir * 0.05, 0.0545, z), 0.045, Color("ff7a6b"), true)
		Kit.label(self, "-", Vector3(-dir * 0.05, 0.0545, z), 0.05, Color("8fc7ff"), true)
		# The marks stay visible on the rim once a battery covers the slot.
		Kit.label(self, "+", Vector3(dir * (LENGTH / 2 + 0.032), 0.0535, z), 0.026, Color("ff7a6b"), true)
		Kit.label(self, "-", Vector3(-dir * (LENGTH / 2 + 0.032), 0.0535, z), 0.03, Color("8fc7ff"), true)
		Kit.cyl(self, 0.012, 0.012, 0.006, Vector3(-dir * (LENGTH / 2 + 0.012), 0.067, z), Color("c9ccd8"), 8, 0.0, 0.4).rotation.z = PI / 2
		var old := _make_battery(true)
		old.position = Vector3(0, 0.074, z)
		old.rotation.y = 0.0 if dir > 0 else PI
		old.index = i
		fitted.append(old)
	if crusty:
		var c := slots - 1
		crust = RepairPart.make(self, "crust", Vector3(0.036, 0.05, 0.045), Vector3(-facing[c] * (LENGTH / 2 + 0.012), 0.07, _slot_z(c)), c)
		for p in [Vector3(0, 0, 0), Vector3(0.008, 0.006, 0.01), Vector3(-0.006, 0.004, -0.011), Vector3(0.004, 0.011, -0.003)]:
			Kit.ball(crust, 0.011, p, Color("5fd6a0"))
		scrubs_left = 4
	var lid := RepairPart.make(self, "cover", Vector3(LENGTH + 0.066, 0.05, slots * GAP + 0.02), Vector3(0, 0.085, 0))
	Kit.box(lid, Vector3(LENGTH + 0.066, 0.045, slots * GAP + 0.02), Vector3.ZERO, body.lightened(0.12), 0.008)
	Kit.box(lid, Vector3(0.05, 0.006, 0.012), Vector3(0, 0.023, -slots * GAP / 2 + 0.012), body.darkened(0.3), 0.002)
	set_cover(lid)
	add_screw(Vector3(0, 0.112, slots * GAP / 2 - 0.012))
	if robot:
		add_screw(Vector3(0.06, 0.112, -slots * GAP / 2 + 0.015))
	var tray := add_tray("battery", Vector3(0.36, 0, 0))
	for i in 3:
		var b := _battery_model(tray, false)
		b.position = Vector3(0, 0.006, (i - 1) * 0.046)
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var top := Detail.new()  # on the lid
	var w := LENGTH + 0.066
	var l := slot_count * GAP + 0.02
	var d := Detail.new()
	if get_meta("robot"):
		var red := Color("d9493f")
		top.seam(Vector2(w, l), 0.0225, Color("b9551f"), 0.009)
		top.box(Vector3(0.062, 0.003, 0.036), Vector3(-0.042, 0.0235, 0.012), Color("2b2f3b"))
		top.box(Vector3(0.054, 0.003, 0.028), Vector3(-0.042, 0.0245, 0.012), Color("ffffff"))
		top.box(Vector3(0.002, 0.001, 0.02), Vector3(-0.036, 0.0265, 0.013), red, -0.6, 0.0003)
		for i in 5:
			top.box(Vector3(0.0015, 0.001, 0.005), Vector3(-0.06 + i * 0.009, 0.0262, 0.004), Color("2b2f3b"), 0.0, 0.0002)
		for i in 3:
			top.cyl(0.0075, 0.005, Vector3(0.018 + i * 0.022, 0.024, 0.012), [red, Color("f2c14e"), Color("4cc26a")][i], Basis(), 12, 0.35)
		var back := -(slot_count * GAP + 0.05) / 2
		d.cyl(0.026, 0.03, Vector3(0, 0.03, back - 0.004), Color("4a5670"), Detail.FRONT, 12)
		for x in [-1, 1]:
			d.cyl(0.021, 0.006, Vector3(x * 0.035, 0.0725, back - 0.065), Color("2b2f3b"), Basis(), 12)
			d.cyl(0.017, 0.012, Vector3(x * 0.081, 0.04, back - 0.06), red, Basis(Vector3(0, 0, 1), PI / 2), 12)
			d.cyl(0.022, 0.02, Vector3(x * 0.128, 0.03, -0.03), Color("f2c14e"), Basis(Vector3(0, 0, 1), PI / 2), 12)
			for i in 3:
				d.box(Vector3(0.054, 0.053, 0.005), Vector3(x * 0.15, 0.025, -0.03 + i * 0.03), Color("384358"), 0.0, 0.004)
			for i in 2:
				d.box(Vector3(0.014, 0.024, 0.045), Vector3(x * 0.15 + (i - 0.5) * 0.032, 0.025, 0.1), red, 0.0, 0.004)
			d.box(Vector3(0.075, 0.04, 0.05), Vector3(x * 0.066, 0.02, -back + 0.115), red, 0.0, 0.01)
			d.box(Vector3(0.054, 0.053, 0.006), Vector3(x * 0.063, 0.025, -back + 0.06), Color("384358"), 0.0, 0.004)
		d.box(Vector3(0.05, 0.004, 0.012), Vector3(0, 0.071, back - 0.028), Color("2b2f3b"))
		for i in 4:
			d.box(Vector3(0.007, 0.005, 0.009), Vector3((i - 1.5) * 0.011, 0.0715, back - 0.028), Color("ffffff"), 0.0, 0.0006)
		d.cyl(0.003, 0.05, Vector3(0, 0.045, back - 0.135), Detail.STEEL, Detail.FRONT, 6, 0.0, 0.4)
		d.cyl(0.009, 0.012, Vector3(0, 0.045, back - 0.16), red, Detail.FRONT, 10, 0.4)
	else:
		top.seam(Vector2(w, l), 0.0225, Color("2a2f49"), 0.008)
		top.vents(6, Vector3(0.05, 0.0025, 0.0035), Vector3(0, 0, 0.007), Vector3(0, 0.023, -0.004), Color("333955"))
		var length := slot_count * GAP + 0.31
		d.seam(Vector2(0.2, length), 0.0502, Color("2a2f49"), 0.01)
		d.build(self).position.z = -0.1
		d = Detail.new()
		var far := -0.1 - length / 2
		d.box(Vector3(0.07, 0.026, 0.01), Vector3(0, 0.028, far), Color("5a1f2c"), 0.0, 0.004)
		d.cyl(0.006, 0.006, Vector3(-0.07, 0.051, far + 0.03), Color("e2574c"), Basis(), 10, 0.8)
		for i in 9:
			var at := Vector3((i % 3 - 1) * 0.05, 0.0585, -0.13 - (i / 3) * 0.04)
			d.box(Vector3(0.036, 0.002, 0.028), at - Vector3(0, 0.0075, 0), Color("2a2f49"), 0.0, 0.0006)
			if i != 7:
				Kit.label(self, ["VOL", "0", "CH", "4", "5", "6", "1", "", "3"][i], at, 0.013, Color("2f3350"), true)
			else:
				d.cyl(0.005, 0.001, at, Color("ffffff"), Basis(), 12)
				d.cyl(0.0034, 0.0014, at, Color("e2574c"), Basis(), 12)
	# Springs against the flat end of every battery, contact plates at the other end.
	for i in slot_count:
		var side := -facing[i]
		for k in 3:
			d.cyl(0.01 - k * 0.0015, 0.002, Vector3(side * (LENGTH / 2 + 0.008 - k * 0.0025), 0.067, _slot_z(i)), Detail.STEEL, Basis(Vector3(0, 0, 1), PI / 2), 10, 0.0, 0.5)
		d.box(Vector3(0.002, 0.018, 0.022), Vector3(-side * (LENGTH / 2 + 0.014), 0.062, _slot_z(i)), Detail.GOLD, 0.0, 0.0005, 0.0, 0.4)
	top.build(cover)
	d.build(self)


func hint() -> String:
	return "Click old batteries to bin them, take new ones from the tray, and match the + and - marks." + (" Have a good look inside while it is empty, too." if crust else "")


func parts_needed() -> Dictionary:
	var n := 0
	for b in fitted:
		if b == null or b.data.dead:
			n += 1
	return {"battery": n}


func find_problem() -> String:
	for b in fitted:
		if b == null:
			return "Nothing happens. There is an empty battery slot."
	for b in fitted:
		if b.data.dead:
			return "Barely a flicker. A dead battery is still in there."
	for i in fitted.size():
		if (1 if cos(fitted[i].rotation.y) > 0 else -1) != facing[i]:
			return "Bzzt! A battery is in backwards."
	if scrubs_left > 0:
		return "It blinks, then dies. One of the contacts looks crusty and green."
	return ""


func look_spot() -> Vector3:
	for i in fitted.size():
		if fitted[i] == null or fitted[i].data.dead or (1 if cos(fitted[i].rotation.y) > 0 else -1) != facing[i]:
			return Vector3(0, 0.08, _slot_z(i))
	return crust.position if scrubs_left > 0 else Vector3.INF


func set_repaired() -> void:
	super()
	for i in fitted.size():
		if fitted[i]:
			fitted[i].queue_free()
		var b := _make_battery(false)
		b.position = Vector3(0, 0.074, _slot_z(i))
		b.rotation.y = 0.0 if facing[i] > 0 else PI
		fitted[i] = b
	if scrubs_left > 0:
		crust.queue_free()
	scrubs_left = 0


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind in ["slot", "crust"] and fitted[part.index] == null:
			var i := part.index
			held.rotation.y = 0.0 if cos(held.rotation.y) > 0 else PI
			fitted[i] = place_held(Vector3(0, 0.074, _slot_z(i)))
			fitted[i].index = i
		return
	if part == null:
		return
	match part.kind:
		"battery":
			fitted[part.index] = null
			if part.data.dead:
				bin(part)
			else:
				hold(part, point)
		"tray":
			if not Shop.take("battery"):
				tell("Out of batteries. Order more at the computer.", "bad")
				return
			var b := _make_battery(false)
			b.rotation.y = PI if randf() < 0.5 else 0.0
			grab_from_tray(part, b, PI, point)
			tell("Click a slot to fit it. Right-click or R turns it around.")
		"crust":
			if fitted[part.index]:
				tell("Take the battery out to reach that green gunk.")
				return
			scrubs_left -= 1
			Sfx.play("scrub")
			part.scale = Vector3.ONE * maxf(0.05, scrubs_left / 4.0)
			if scrubs_left <= 0:
				part.queue_free()
				tell("The contact is clean and shiny.", "good")


func _slot_z(i: int) -> float:
	return (i - (slot_count - 1) / 2.0) * GAP


func _make_battery(dead: bool) -> RepairPart:
	var p := RepairPart.make(self, "battery", Vector3(LENGTH, 0.044, 0.044), Vector3.ZERO)
	p.data = {"dead": dead, "item": "battery", "turn": PI}
	_battery_model(p, dead)
	return p


## The + end points to +x.
func _battery_model(parent: Node, dead: bool) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	var main_col := Color("77727f") if dead else Color("2f3350")
	var tip := Color("9b8f7a") if dead else Color("f5a742")
	Kit.cyl(n, 0.02, 0.02, 0.075, Vector3(-0.02, 0, 0), main_col, 10).rotation.z = PI / 2
	Kit.cyl(n, 0.02, 0.02, 0.036, Vector3(0.0355, 0, 0), tip, 10).rotation.z = PI / 2
	Kit.cyl(n, 0.008, 0.008, 0.008, Vector3(0.0565, 0, 0), Color("d9dbe6"), 8).rotation.z = PI / 2
	var d := Detail.new()
	var lie := Basis(Vector3(0, 0, 1), PI / 2)
	d.cyl(0.0203, 0.003, Vector3(0.0165, 0, 0), Detail.GOLD, lie, 10, 0.0, 0.3)
	d.cyl(0.0205, 0.0025, Vector3(-0.0575, 0, 0), Detail.STEEL, lie, 10, 0.0, 0.4)
	d.cyl(0.0202, 0.005, Vector3(-0.012, 0, 0), main_col.lightened(0.2), lie)
	if dead:
		for at in [Vector3(0.02, 0.018, 0.006), Vector3(-0.03, 0.019, -0.004)]:
			d.box(Vector3(0.012, 0.003, 0.008), at, Color("6fae8c"), 0.5)
	d.build(n)
	Kit.label(n, "+", Vector3(0.036, 0.0215, 0), 0.034, Color("2a1c2e"), true)
	Kit.label(n, "-", Vector3(-0.042, 0.0215, 0), 0.036, Color("ffffff"), true)
	return n
