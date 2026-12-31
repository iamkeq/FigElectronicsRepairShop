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
	view_distance = 0.5
	DeviceModels.put(self, "robot_body" if robot else "remote_body")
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
		var old := _make_battery(true)
		old.position = Vector3(0, 0.074, z)
		old.rotation.y = 0.0 if dir > 0 else PI
		old.index = i
		fitted.append(old)
	if crusty:
		var c := slots - 1
		crust = RepairPart.make(self, "crust", Vector3(0.036, 0.05, 0.045), Vector3(-facing[c] * (LENGTH / 2 + 0.012), 0.07, _slot_z(c)), c)
		DeviceModels.put(crust, "crust")
		scrubs_left = 4
	var lid := RepairPart.make(self, "cover", Vector3(LENGTH + 0.066, 0.05, slots * GAP + 0.02), Vector3(0, 0.085, 0))
	DeviceModels.put(lid, "robot_lid" if robot else "remote_lid")
	set_cover(lid)
	add_screw(Vector3(0, 0.112, slots * GAP / 2 - 0.012))
	if robot:
		add_screw(Vector3(0.06, 0.112, -slots * GAP / 2 + 0.015))
	var tray := add_tray("battery", Vector3(0.36, 0, 0))
	for i in 3:
		var b := _battery_model(tray, false)
		b.position = Vector3(0, 0.006, (i - 1) * 0.046)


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
	return DeviceModels.put(parent, "battery_dead" if dead else "battery")
