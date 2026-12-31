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
var sockets: Array[RepairPart] = []
var fuse: RepairPart
var dragging := -1
var _cables: Array[MeshInstance3D] = []


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.74
	cover_away = Vector3(-0.56, 0.0, -0.12)
	DeviceModels.put(self, "stereo_body")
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
		DeviceModels.put(self, "stereo_term", a + Vector3(-0.045, -0.005, 0), col)
		if i != faded:
			Kit.label(self, COLOURS[i][0], a + Vector3(-0.045, 0.007, 0), 0.022, Color("221a2c"), true)
		var sock_col := Color(COLOURS[order[i]][1])
		var s := RepairPart.make(self, "socket", Vector3(0.07, 0.03, 0.038), _right(i) + Vector3(0.05, 0, 0), i)
		sockets.append(s)
		DeviceModels.put(s, "stereo_jack", Vector3.ZERO, sock_col)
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
		DeviceModels.put(plug, "stereo_plug", Vector3.ZERO, Color("a59aa0") if i == faded else col)
		plugs.append(plug)
	_refresh()
	fuse = RepairPart.make(self, "fuse", Vector3(0.09, 0.04, 0.04), Vector3(0.02, 0.042, -0.132))
	_build_fuse(true)
	var lid := RepairPart.make(self, "cover", Vector3(0.52, 0.03, 0.36), Vector3(0, 0.13, 0))
	DeviceModels.put(lid, "stereo_lid")
	set_cover(lid)
	for p in [Vector3(-0.23, 0.146, -0.15), Vector3(0.23, 0.146, -0.15), Vector3(-0.23, 0.146, 0.15), Vector3(0.23, 0.146, 0.15)]:
		add_screw(p)
	var tray := add_tray("fuse", Vector3(0.42, 0, 0.02))
	_fuse_model(tray, false)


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


func look_spot() -> Vector3:
	for i in joined.size():
		if joined[i] < 0 or order[joined[i]] != i:
			return plugs[i].position
	return fuse.position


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
		plugs[dragging].position = under_mouse(point, 0.09)
		_draw_cable(dragging)


## With a wire in hand, the socket that lights up is always the one it would go into.
func aim(part: RepairPart, point: Vector3) -> RepairPart:
	if dragging < 0:
		return part
	var row := _row(point)
	_swell(row)
	return sockets[row] if row >= 0 else null


## The glow alone is hard to see on the pale sockets, so the chosen one also grows.
func _swell(row: int) -> void:
	for i in sockets.size():
		sockets[i].scale = Vector3.ONE * (1.22 if i == row else 1.0)


## The socket nearest the mouse, so the drop does not need to be exact. -1 when it is not near any.
func _row(point: Vector3) -> int:
	var at := under_mouse(point, _right(0).y + 0.01)
	var row := (at.z - _right(0).z) / (_right(1).z - _right(0).z)
	if at.x < 0.06 or at.x > 0.24 or row < -1.2 or row > joined.size() + 0.2:
		return -1
	return clampi(roundi(row), 0, joined.size() - 1)


func on_release(_part: RepairPart, point: Vector3) -> void:
	if dragging < 0:
		return
	var i := dragging
	dragging = -1
	_swell(-1)
	plugs[i].collision_layer = 4
	var row := _row(point)
	if row >= 0:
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
	DeviceModels.put(parent, "fuse_burnt" if burnt else "fuse_new")
