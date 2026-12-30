class_name PhoneSwapDevice extends RepairDevice
## Upgrade job: move a customer from an old phone to a new one. Unbox the new phone, carry the
## SIM card across, then join the two with the cable so everything copies over.

const OLD := Vector3(-0.15, 0.0, 0.0)
const NEW := Vector3(0.1, 0.0, 0.0)

var new_phone: Node3D
var sim: RepairPart
var sim_moved := false
var copied := false
var _bar: MeshInstance3D


func setup() -> void:
	view_distance = 0.58
	stage = Stage.OPEN
	_phone(self, OLD, Color("8a8ea0"), Color("39495f"))
	for a in [0.4, 1.7, 2.9]:
		var c := Kit.box(self, Vector3(0.05, 0.001, 0.002), OLD + Vector3(0.02, 0.0232, -0.06) + Vector3(cos(a), 0, -sin(a)) * 0.025, Color("dfeaf5"), 0.0003)
		c.rotation.y = a
	var spot := RepairPart.make(self, "spot", Vector3(0.16, 0.012, 0.29), NEW + Vector3(0, 0.006, 0))
	Kit.box(spot, Vector3(0.15, 0.002, 0.28), Vector3(0, -0.004, 0), Color("34507f"), 0.0005)
	sim = RepairPart.make(self, "sim", Vector3(0.05, 0.03, 0.05), OLD + Vector3(0.075, 0.018, -0.08))
	Kit.box(sim, Vector3(0.026, 0.004, 0.032), Vector3.ZERO, Color("f5b942"), 0.001, 0.2)
	Kit.box(sim, Vector3(0.014, 0.002, 0.016), Vector3(0, 0.0025, 0), Color("a8762a"), 0.0005)
	sim.data = {"turn": 0.0, "item": ""}
	var cable := RepairPart.make(self, "cable", Vector3(0.12, 0.03, 0.05), Vector3(-0.025, 0.015, 0.185))
	Kit.box(cable, Vector3(0.022, 0.012, 0.03), Vector3(-0.05, 0, 0), Color("ffffff"), 0.003)
	Kit.box(cable, Vector3(0.022, 0.012, 0.03), Vector3(0.05, 0, 0), Color("ffffff"), 0.003)
	Kit.box(cable, Vector3(0.08, 0.006, 0.006), Vector3(0, 0, 0.008), Color("5ad08a"), 0.002)
	var n := Node3D.new()
	n.scale = Vector3.ONE * 0.5
	add_tray("new_phone", Vector3(0.36, 0, 0)).add_child(n)
	_phone(n, Vector3.ZERO, Color("3f6fb0"), Color("5ad1e6"))
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var d := Detail.new()
	for s in [[OLD, Color("6b6f82")], [NEW, Color("34507f")]]:
		var at: Vector3 = s[0]
		if at == OLD:
			for z in [-0.06, -0.025]:
				d.box(Vector3(0.004, 0.007, 0.026), at + Vector3(-0.077, 0.011, z), s[1], 0.0, 0.001)
			for i in 5:
				d.box(Vector3(0.012, 0.0006, 0.0012), at + Vector3(0.02 + (i - 2) * 0.012, 0.0231, -0.09 + 0.01 * (i % 3)), Color("b9c8da"), i * 0.8, 0.0002)
		else:
			# Corner marks showing where the new phone goes.
			for x in [-1, 1]:
				for z in [-1, 1]:
					d.box(Vector3(0.024, 0.0012, 0.004), at + Vector3(x * 0.066, 0.0035, z * 0.141), Color("ffffff"), 0.0, 0.0003)
					d.box(Vector3(0.004, 0.0012, 0.024), at + Vector3(x * 0.076, 0.0035, z * 0.131), Color("ffffff"), 0.0, 0.0003)
	d.build(self)
	var chip := Detail.new()
	for x in [-1, 1]:
		for i in 3:
			chip.box(Vector3(0.006, 0.0012, 0.0035), Vector3(x * 0.0055, 0.0036, (i - 1) * 0.005), Detail.GOLD, 0.0, 0.0003, 0.0, 0.5)
	chip.build(sim)


func hint() -> String:
	return "Take a new phone from the tray, move the gold SIM card across, then click the cable to copy everything over."


func parts_needed() -> Dictionary:
	return {} if new_phone else {"new_phone": 1}


func find_problem() -> String:
	if new_phone == null:
		return "There is no new phone here yet."
	if not sim_moved:
		return "\"No service.\" The SIM card is still in the old phone."
	if not copied:
		return "It works, but all the photos of their dog are missing. Use the cable."
	return ""


func look_spot() -> Vector3:
	if new_phone == null:
		return NEW
	return sim.position if not sim_moved else Vector3(-0.025, 0.02, 0.185)


func set_repaired() -> void:
	super()
	_unbox()
	sim_moved = true
	copied = true


func drop_held() -> void:
	if held:
		held = null
		sim.collision_layer = 4
		sim.position = OLD + Vector3(0.075, 0.018, -0.08)


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if new_phone and absf(point.x - NEW.x) < 0.1 and absf(point.z) < 0.17:
			var s := place_held(NEW + Vector3(0.075, 0.018, -0.08))
			s.collision_layer = 0
			sim_moved = true
			tell("SIM card in. Now the cable.", "good")
		elif part and part.kind == "sim" or point.x < -0.05:
			drop_held()
		else:
			tell("Unbox the new phone first." if new_phone == null else "The SIM card goes in the new phone.")
		return
	if part == null:
		return
	match part.kind:
		"tray", "spot":
			if new_phone:
				tell("The new phone is already out of its box.")
			elif Shop.take("new_phone"):
				_unbox()
				Sfx.play("place")
				tell("Fresh out of the box. Now move the SIM card.")
			else:
				tell("No new phones in stock. Order one at the computer.", "bad")
		"sim":
			hold(part, point)
		"cable":
			if new_phone == null:
				tell("There is nothing to copy to yet.")
			elif not copied:
				copied = true
				Sfx.play("good")
				tell("Copying 14,212 photos of a dog... done.", "good")
				if _bar:
					create_tween().tween_property(_bar, "scale:x", 1.0, 0.9)


func _unbox() -> void:
	if new_phone:
		return
	new_phone = Node3D.new()
	add_child(new_phone)
	_phone(new_phone, NEW, Color("3f6fb0"), Color("5ad1e6"))
	_bar = Kit.box(new_phone, Vector3(0.1, 0.002, 0.012), NEW + Vector3(0, 0.024, 0.06), Color("ffffff"), 0.0005, 0.8)
	_bar.scale.x = 0.05


func _phone(parent: Node, at: Vector3, body: Color, glass: Color) -> void:
	Kit.box(parent, Vector3(0.15, 0.02, 0.28), at + Vector3(0, 0.01, 0), body, 0.008)
	Kit.box(parent, Vector3(0.134, 0.003, 0.25), at + Vector3(0, 0.0212, 0), glass, 0.001, 0.35 if glass.v > 0.6 else 0.0)
	Kit.cyl(parent, 0.005, 0.005, 0.002, at + Vector3(0, 0.0235, -0.115), Color("11151e"), 8)
