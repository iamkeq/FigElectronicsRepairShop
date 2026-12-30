class_name PhoneBatteryDevice extends RepairDevice
## Upgrade job: swap a tired phone battery for a bigger one.

const SPOT := Vector3(-0.015, 0.027, 0.02)

var battery: RepairPart  ## whatever is fitted now, or null
var lead: RepairPart
var lead_in := true


func setup(colour: Color) -> void:
	view_distance = 0.5
	set_meta("colour", colour)
	cover_away = Vector3(-0.32, 0.0, -0.02)
	Kit.slab(self, Vector3(0.17, 0.02, 0.32), Vector3(0, 0.01, 0), colour, 0.024)
	Kit.slab(self, Vector3(0.15, 0.004, 0.29), Vector3(0, 0.0205, 0), Color("1b2437"), 0.016)
	Kit.box(self, Vector3(0.12, 0.005, 0.055), Vector3(0, 0.023, -0.11), Color("2f8a66"), 0.002)
	Kit.cyl(self, 0.014, 0.014, 0.006, Vector3(-0.04, 0.027, -0.115), Color("4a5670"), 10)
	var slot := RepairPart.make(self, "slot", Vector3(0.11, 0.008, 0.17), Vector3(SPOT.x, 0.023, SPOT.z))
	Kit.box(slot, Vector3(0.105, 0.002, 0.165), Vector3.ZERO, Color("10141d"), 0.0005)
	battery = _make(true)
	battery.position = SPOT
	lead = RepairPart.make(self, "lead", Vector3(0.05, 0.03, 0.05), Vector3.ZERO)
	Kit.box(lead, Vector3(0.026, 0.01, 0.02), Vector3.ZERO, Color("ffffff"), 0.002)
	Kit.box(lead, Vector3(0.006, 0.004, 0.03), Vector3(0, 0, 0.02), Color("e8483f"), 0.001)
	_place_lead()
	_model(add_tray("phone_battery", Vector3(0.33, 0, 0)), false, 0.75)
	var screen := RepairPart.make(self, "cover", Vector3(0.16, 0.014, 0.3), Vector3(0, 0.036, 0))
	Kit.slab(screen, Vector3(0.162, 0.012, 0.302), Vector3.ZERO, Color("11151e"), 0.02)
	Kit.slab(screen, Vector3(0.144, 0.002, 0.27), Vector3(0, 0.0065, 0.002), Color("33415c"), 0.014)
	Kit.box(screen, Vector3(0.05, 0.002, 0.022), Vector3(0, 0.0078, 0), Color("e8483f"), 0.0005, 0.6)
	set_cover(screen)
	Kit.box(self, Vector3(0.15, 0.018, 0.025), Vector3(0, 0.009, 0.168), colour.darkened(0.15), 0.004)
	for x in [-0.05, 0.05]:
		add_screw(Vector3(x, 0.022, 0.172))
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	Detail.board(self, Rect2(-0.071, -0.141, 0.142, 0.27), 0.0226, Color("1f7f5e"), 21, [Rect2(SPOT.x - 0.06, SPOT.z - 0.09, 0.12, 0.18)], false)
	var d := Detail.new()
	var shell: Color = get_meta("colour")
	for z in [-0.06, -0.025]:
		d.box(Vector3(0.004, 0.007, 0.026), Vector3(-0.0855, 0.011, z), shell.darkened(0.25), 0.0, 0.001)
	d.vents(5, Vector3(0.004, 0.005, 0.003), Vector3(0.0075, 0, 0), Vector3(-0.045, 0.009, 0.1805), shell.darkened(0.55))
	d.box(Vector3(0.022, 0.0065, 0.003), Vector3(0.012, 0.009, 0.1805), Detail.BLACK, 0.0, 0.001)
	d.cyl(0.009, 0.008, Vector3(-0.04, 0.0275, -0.115), Color("4a6fa8"), Basis(), 12)
	d.box(Vector3(0.026, 0.002, 0.03), Vector3(0.02, 0.0262, -0.118), Detail.STEEL, 0.0, 0.0005, 0.0, 0.4)
	for i in 5:
		d.box(Vector3(0.003, 0.0012, 0.006), Vector3(-0.012 + i * 0.006, 0.0258, -0.09), Detail.GOLD, 0.0, 0.0003, 0.0, 0.4)
	d.build(self)
	var top := Detail.new()
	top.box(Vector3(0.045, 0.002, 0.012), Vector3(0, 0.0068, -0.125), Color("11151e"), 0.0, 0.0005)
	top.box(Vector3(0.056, 0.0016, 0.028), Vector3(0, 0.0072, 0), Color("dfeaf5"), 0.0, 0.0005)
	top.box(Vector3(0.004, 0.0016, 0.012), Vector3(0.031, 0.0072, 0), Color("dfeaf5"), 0.0, 0.0005)
	top.build(cover)


func hint() -> String:
	return "Pull the white battery lead, bin the old battery, fit the big one, then plug the lead back in."


func parts_needed() -> Dictionary:
	return {} if battery and not battery.data.old else {"phone_battery": 1}


func find_problem() -> String:
	if battery == null:
		return "Nothing at all. It has no battery."
	if battery.data.old:
		return "It still dies at 40 percent. That is the old battery."
	if not lead_in:
		return "No power. The white lead is not plugged in."
	return ""


func look_spot() -> Vector3:
	if battery == null or battery.data.old:
		return lead.position if battery and lead_in else SPOT
	return lead.position


func set_repaired() -> void:
	super()
	if battery and battery.data.old:
		battery.queue_free()
		battery = null
	if battery == null:
		battery = _make(false)
		battery.position = SPOT
	lead_in = true
	_place_lead()


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind == "slot" and battery == null:
			battery = place_held(SPOT)
		return
	if part == null:
		return
	match part.kind:
		"lead":
			lead_in = not lead_in
			_place_lead()
			Sfx.play("click")
		"pack":
			if lead_in:
				tell("Unplug the white lead first.")
				return
			var p := battery
			battery = null
			if p.data.old:
				bin(p)
			else:
				hold(p, point)
		"tray":
			if battery:
				tell("Take the old battery out first.")
			elif Shop.take("phone_battery"):
				grab_from_tray(part, _make(false), 0.0, point)
			else:
				tell("No phone batteries left. Order one at the computer.", "bad")


func _place_lead() -> void:
	lead.position = Vector3(0.03, 0.03, -0.082) if lead_in else Vector3(0.058, 0.034, -0.06)
	lead.rotation.y = 0.0 if lead_in else -0.8


func _make(old: bool) -> RepairPart:
	var p := RepairPart.make(self, "pack", Vector3(0.1, 0.014, 0.16), Vector3.ZERO)
	p.data = {"old": old, "item": "phone_battery", "turn": 0.0}
	_model(p, old, 1.0)
	return p


func _model(parent: Node, old: bool, size: float) -> void:
	var n := Node3D.new()
	n.scale = Vector3.ONE * size
	parent.add_child(n)
	Kit.box(n, Vector3(0.075 if old else 0.1, 0.01, 0.12 if old else 0.16), Vector3.ZERO, Color("76839a") if old else Color("4cc26a"), 0.003)
	var size_x := 0.075 if old else 0.1
	var size_z := 0.12 if old else 0.16
	var d := Detail.new()
	d.box(Vector3(size_x + 0.002, 0.007, size_z * 0.12), Vector3(0, 0, -size_z * 0.44), Color("2b2f3b"), 0.0, 0.002)
	d.box(Vector3(size_x * 0.8, 0.0006, 0.002), Vector3(0, 0.0052, size_z * 0.28), Color("ffffff"), 0.0, 0.0002)
	d.box(Vector3(size_x * 0.6, 0.0006, 0.002), Vector3(0, 0.0052, size_z * 0.34), Color("ffffff"), 0.0, 0.0002)
	for i in 3:
		d.box(Vector3(0.006, 0.0085, 0.003), Vector3((i - 1) * 0.011, 0.0, -size_z / 2 - 0.001), Detail.GOLD, 0.0, 0.0005, 0.0, 0.4)
	d.build(n)
	Kit.label(n, "TIRED" if old else "XL", Vector3(0, 0.0058, 0), 0.02 if old else 0.045, Color("d9dbe6") if old else Color("1d2b22"), true)
