class_name StereoDevice extends RepairDevice
## Every wire must run to the socket of its own colour. One wire has faded, and the fuse may be blown.

const COLOURS := [["R", "e8483f"], ["Y", "f6c431"], ["G", "4cc26a"], ["B", "3f8ff0"], ["P", "b562e0"]]
const LEFT_X := -0.15
const RIGHT_X := 0.13

var order: Array[int] = []  ## colour of each socket, back to front
var joined: Array[int] = []  ## socket each wire is plugged into, -1 when loose
var faded := 0
var fuse_blown := true
var plugs: Array[RepairPart] = []
var fuse: RepairPart
var dragging := -1
var _cables: Array[MeshInstance3D] = []


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.74
	cover_away = Vector3(-0.56, 0.0, -0.12)
	var wood := Color("a8593a")
	Kit.box(self, Vector3(0.52, 0.02, 0.36), Vector3(0, 0.01, 0), wood.darkened(0.3), 0.005)
	for x in [-0.25, 0.25]:
		Kit.box(self, Vector3(0.025, 0.12, 0.36), Vector3(x, 0.06, 0), wood, 0.008)
	Kit.box(self, Vector3(0.5, 0.12, 0.02), Vector3(0, 0.06, -0.17), wood, 0.006)
	Kit.box(self, Vector3(0.5, 0.12, 0.025), Vector3(0, 0.06, 0.17), Color("e9d3a4"), 0.006)
	for x in [-0.17, 0.17]:
		Kit.cyl(self, 0.045, 0.045, 0.012, Vector3(x, 0.06, 0.186), Color("3a3047"), 12).rotation.x = PI / 2
		Kit.cyl(self, 0.02, 0.026, 0.012, Vector3(x, 0.06, 0.194), Color("f0a94a"), 10).rotation.x = PI / 2
	Kit.box(self, Vector3(0.13, 0.035, 0.01), Vector3(0, 0.08, 0.184), Color("59d6c4"), 0.003, 0.7)
	for x in [-0.045, 0.0, 0.045]:
		Kit.cyl(self, 0.013, 0.013, 0.014, Vector3(x, 0.036, 0.188), Color("5b4a68"), 8).rotation.x = PI / 2
	Kit.box(self, Vector3(0.45, 0.006, 0.31), Vector3(0, 0.024, 0), Color("2d6b57"), 0.002)
	for p in [Vector3(-0.1, 0.033, -0.13), Vector3(-0.14, 0.033, -0.132), Vector3(-0.18, 0.033, -0.13)]:
		Kit.cyl(self, 0.012, 0.012, 0.022, p, Color("57b6d8"), 8)
	for i in COLOURS.size():
		order.append(i)
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := order[i]
		order[i] = order[j]
		order[j] = swap
	faded = rng.randi_range(0, COLOURS.size() - 1)
	# Someone rewired it badly: every wire starts one socket away from where it belongs.
	for i in COLOURS.size():
		joined.append((order.find(i) + 1) % COLOURS.size())
	for i in COLOURS.size():
		var col := Color(COLOURS[i][1])
		var a := _left(i)
		Kit.box(self, Vector3(0.05, 0.022, 0.026), a + Vector3(-0.045, -0.005, 0), col, 0.005)
		if i != faded:
			Kit.label(self, COLOURS[i][0], a + Vector3(-0.045, 0.007, 0), 0.022, Color("221a2c"), true)
		var sock_col := Color(COLOURS[order[i]][1])
		var s := RepairPart.make(self, "socket", Vector3(0.07, 0.03, 0.038), _right(i) + Vector3(0.05, 0, 0), i)
		Kit.box(s, Vector3(0.055, 0.026, 0.032), Vector3(0.005, -0.005, 0), sock_col, 0.006)
		Kit.box(s, Vector3(0.012, 0.014, 0.018), Vector3(-0.025, -0.003, 0), Color("1c1a2b"), 0.002)
		Kit.label(s, COLOURS[order[i]][0], Vector3(0.005, 0.009, 0), 0.024, Color("221a2c"), true)
		var m := MeshInstance3D.new()
		var wire := StandardMaterial3D.new()
		wire.albedo_color = Color("a59aa0") if i == faded else col
		wire.cull_mode = BaseMaterial3D.CULL_DISABLED
		wire.roughness = 0.6
		m.material_override = wire
		add_child(m)
		_cables.append(m)
		var plug := RepairPart.make(self, "plug", Vector3(0.05, 0.03, 0.036), Vector3.ZERO, i)
		Kit.box(plug, Vector3(0.034, 0.02, 0.022), Vector3.ZERO, Color("a59aa0") if i == faded else col.lightened(0.15), 0.004)
		Kit.box(plug, Vector3(0.012, 0.01, 0.012), Vector3(0.02, 0, 0), Color("d9dbe6"), 0.001)
		plugs.append(plug)
	_refresh()
	fuse = RepairPart.make(self, "fuse", Vector3(0.09, 0.04, 0.04), Vector3(0.02, 0.042, -0.132))
	_build_fuse(true)
	var lid := RepairPart.make(self, "cover", Vector3(0.52, 0.03, 0.36), Vector3(0, 0.13, 0))
	Kit.box(lid, Vector3(0.525, 0.024, 0.365), Vector3.ZERO, wood.lightened(0.08), 0.008)
	for i in 5:
		Kit.box(lid, Vector3(0.2, 0.004, 0.012), Vector3(0, 0.0125, -0.06 + i * 0.03), wood.darkened(0.45), 0.001)
	set_cover(lid)
	for p in [Vector3(-0.23, 0.146, -0.15), Vector3(0.23, 0.146, -0.15), Vector3(-0.23, 0.146, 0.15), Vector3(0.23, 0.146, 0.15)]:
		add_screw(p)
	var tray := add_tray("fuse", Vector3(0.42, 0, 0.02))
	_fuse_model(tray, false)
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var wood := Color("a8593a")
	var keep: Array[Rect2] = [Rect2(-0.17, -0.112, 0.34, 0.235)]
	Detail.board(self, Rect2(-0.22, -0.15, 0.44, 0.3), 0.027, Color("2d6b57"), 7, keep)
	var d := Detail.new()
	d.case_inside(0.475, 0.32, 0.027, 0.112, wood)
	d.feet(0.52, 0.36)
	d.box(Vector3(0.495, 0.006, 0.004), Vector3(0, 0.112, 0.1835), Color("c89a4a"), 0.0, 0.001, 0.0, 0.4)
	d.box(Vector3(0.495, 0.006, 0.004), Vector3(0, 0.01, 0.1835), Color("c89a4a"), 0.0, 0.001, 0.0, 0.4)
	for x in [-0.17, 0.17]:
		d.cyl(0.05, 0.006, Vector3(x, 0.06, 0.1845), Color("c89a4a"), Detail.FRONT, 18, 0.0, 0.4)
		for i in 8:
			var a := TAU * i / 8
			d.cyl(0.0022, 0.004, Vector3(x + sin(a) * 0.036, 0.06 + cos(a) * 0.036, 0.192), Color("6a5a78"), Detail.FRONT, 6)
	d.box(Vector3(0.142, 0.046, 0.006), Vector3(0, 0.08, 0.1835), Color("2b2233"), 0.0, 0.002)
	for i in 11:
		d.box(Vector3(0.0014, 0.012 if i % 5 == 0 else 0.007, 0.001), Vector3(-0.05 + i * 0.01, 0.087, 0.1895), Color("1c4a48"), 0.0, 0.0002)
	d.box(Vector3(0.002, 0.03, 0.0015), Vector3(0.018, 0.08, 0.19), Color("d9493f"), 0.0, 0.0002, 0.6)
	for x in [-0.045, 0.0, 0.045]:
		d.box(Vector3(0.002, 0.009, 0.002), Vector3(x, 0.041, 0.1955), Color("fff0cf"), 0.0, 0.0003)
	d.build(self)
	var top := Detail.new()
	top.seam(Vector2(0.525, 0.365), 0.0121, wood.darkened(0.25))
	for x in [-0.17, 0.17]:
		for i in 4:
			top.box(Vector3(0.06 + 0.03 * (i % 2), 0.0006, 0.0014), Vector3(x + 0.01 * (i % 3), 0.0121, -0.09 + i * 0.055), wood.darkened(0.12), 0.03, 0.0002)
	top.box(Vector3(0.07, 0.002, 0.022), Vector3(0, 0.0125, 0.125), Color("c89a4a"), 0.0, 0.0006, 0.0, 0.4)
	top.build(cover)
	Kit.label(cover, "HI-FI", Vector3(0, 0.0141, 0.125), 0.018, Color("4a2a1c"), true)


func hint() -> String:
	return "Drag each wire's plug to the socket of its own color. Not every wire is easy to read."


func parts_needed() -> Dictionary:
	return {"fuse": 1} if fuse_blown else {}


func find_problem() -> String:
	var crossed := 0
	for i in joined.size():
		if joined[i] < 0:
			return "Silence. There is a loose wire."
		if order[joined[i]] != i:
			crossed += 1
	if crossed > 0:
		return "SKRRRK! %d wires are in the wrong socket." % crossed
	if fuse_blown:
		return "The wiring is right, but it is still dead. Something in there looks burnt."
	return ""


func set_repaired() -> void:
	super()
	for i in joined.size():
		joined[i] = order.find(i)
	fuse_blown = false
	_build_fuse(false)
	_refresh()


func _on_press(part: RepairPart, _point: Vector3) -> void:
	if part == null:
		return
	match part.kind:
		"plug":
			dragging = part.index
			joined[dragging] = -1
			plugs[dragging].collision_layer = 0
			Sfx.play("click")
		"socket":
			tell("Drag a wire's plug onto this socket.")
		"fuse", "tray":
			if not fuse_blown:
				tell("That fuse is good.")
			elif Shop.take("fuse"):
				fuse_blown = false
				_build_fuse(false)
				Sfx.play("place")
				tell("New fuse fitted.", "good")
			else:
				tell("That fuse is burnt and you have no spares. Order one at the computer.", "bad")


func on_move(point: Vector3) -> void:
	if dragging >= 0:
		plugs[dragging].position = Vector3(point.x, 0.09, point.z)
		_draw_cable(dragging)


func on_release(_part: RepairPart, point: Vector3) -> void:
	if dragging < 0:
		return
	var i := dragging
	dragging = -1
	plugs[i].collision_layer = 4
	# Snap to the nearest row, so the drop does not need to be exact.
	var row := roundi((point.z - _right(0).z) / (_right(1).z - _right(0).z))
	if point.x > 0.06 and row >= 0 and row < joined.size():
		var other := joined.find(row)
		if other >= 0:
			joined[other] = -1
		joined[i] = row
		Sfx.play("place")
	_refresh()


func drop_held() -> void:
	on_release(null, Vector3.ZERO)


func _left(i: int) -> Vector3:
	return Vector3(LEFT_X, 0.04, -0.085 + i * 0.042)


func _right(i: int) -> Vector3:
	return Vector3(RIGHT_X, 0.04, -0.085 + i * 0.042)


func _refresh() -> void:
	for i in plugs.size():
		if joined[i] >= 0:
			plugs[i].position = _right(joined[i]) + Vector3(-0.012, 0, 0)
		else:
			plugs[i].position = _left(i) + Vector3(0.1, 0.012 + i * 0.004, 0)
		_draw_cable(i)


func _draw_cable(i: int) -> void:
	_cables[i].mesh = Kit.cable_mesh(_left(i) + Vector3(-0.02, 0, 0), plugs[i].position + Vector3(-0.015, 0, 0), 0.02 + i * 0.007, 0.0065)


func _build_fuse(burnt: bool) -> void:
	for c in fuse.get_children():
		if c is Node3D and not c is CollisionShape3D:
			c.queue_free()
	_fuse_model(fuse, burnt)


func _fuse_model(parent: Node, burnt: bool) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	Kit.cyl(n, 0.011, 0.011, 0.045, Vector3.ZERO, Color("241d22") if burnt else Color("bff3ff"), 8, 0.0 if burnt else 0.3).rotation.z = PI / 2
	for x in [-0.028, 0.028]:
		Kit.cyl(n, 0.013, 0.013, 0.014, Vector3(x, 0, 0), Color("d8c089"), 8, 0.0, 0.3).rotation.z = PI / 2
	if burnt:
		Kit.box(n, Vector3(0.075, 0.002, 0.045), Vector3(0, -0.0135, 0), Color("17261f"), 0.0005)
