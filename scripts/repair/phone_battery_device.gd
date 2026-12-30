class_name PhoneBatteryDevice extends RepairDevice
## Upgrade job: swap a tired phone battery for a bigger one.

const SPOT := Vector3(-0.015, 0.027, 0.02)

var battery: RepairPart  ## whatever is fitted now, or null
var lead: RepairPart
var lead_in := true


func setup(colour: Color) -> void:
	view_distance = 0.5
	cover_away = Vector3(-0.32, 0.0, -0.02)
	Kit.box(self, Vector3(0.17, 0.02, 0.32), Vector3(0, 0.01, 0), colour, 0.008)
	Kit.box(self, Vector3(0.15, 0.004, 0.29), Vector3(0, 0.0205, 0), Color("22202f"), 0.001)
	Kit.box(self, Vector3(0.12, 0.005, 0.055), Vector3(0, 0.023, -0.11), Color("2f8a66"), 0.002)
	Kit.cyl(self, 0.014, 0.014, 0.006, Vector3(-0.04, 0.027, -0.115), Color("5b5f86"), 10)
	var slot := RepairPart.make(self, "slot", Vector3(0.11, 0.008, 0.17), Vector3(SPOT.x, 0.023, SPOT.z))
	Kit.box(slot, Vector3(0.105, 0.002, 0.165), Vector3.ZERO, Color("14121c"), 0.0005)
	battery = _make(true)
	battery.position = SPOT
	lead = RepairPart.make(self, "lead", Vector3(0.05, 0.03, 0.05), Vector3.ZERO)
	Kit.box(lead, Vector3(0.026, 0.01, 0.02), Vector3.ZERO, Color("fff0cf"), 0.002)
	Kit.box(lead, Vector3(0.006, 0.004, 0.03), Vector3(0, 0, 0.02), Color("e8483f"), 0.001)
	_place_lead()
	_model(add_tray("phone_battery", Vector3(0.33, 0, 0)), false, 0.75)
	var screen := RepairPart.make(self, "cover", Vector3(0.16, 0.014, 0.3), Vector3(0, 0.036, 0))
	Kit.box(screen, Vector3(0.162, 0.012, 0.302), Vector3.ZERO, Color("15131f"), 0.003)
	Kit.box(screen, Vector3(0.144, 0.002, 0.27), Vector3(0, 0.0065, 0.002), Color("39495f"), 0.0005)
	Kit.box(screen, Vector3(0.05, 0.002, 0.022), Vector3(0, 0.0078, 0), Color("e8483f"), 0.0005, 0.6)
	set_cover(screen)
	Kit.box(self, Vector3(0.15, 0.018, 0.025), Vector3(0, 0.009, 0.168), colour.darkened(0.15), 0.004)
	for x in [-0.05, 0.05]:
		add_screw(Vector3(x, 0.022, 0.172))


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
	Kit.box(n, Vector3(0.075 if old else 0.1, 0.01, 0.12 if old else 0.16), Vector3.ZERO, Color("6b6880") if old else Color("4cc26a"), 0.003)
	Kit.label(n, "TIRED" if old else "XL", Vector3(0, 0.0058, 0), 0.02 if old else 0.045, Color("d9dbe6") if old else Color("1d2b22"), true)
