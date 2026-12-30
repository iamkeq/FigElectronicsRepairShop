class_name Customer extends Node3D
## A low-poly visitor. Main decides where they go; this only builds, walks and talks.

signal arrived

var info := {}
var purpose := ""  ## "repair", "buy", "collect" or "talk"
var job: RepairJob
var waited := 0.0
var greeted := ""  ## the last purpose they announced
var walking := false
var playing := false  ## busy at an arcade cabinet
var worker: Worker  ## set for Sam, who only moves when there is work
var _path: Array[Vector3] = []
var _body := Node3D.new()
var _step := 0.0
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _head := Node3D.new()
var _eyes: Array[Node3D] = []
var _lids: Array[Node3D] = []
var _bubble: Node3D
var _clock := randf() * 10.0


func setup(data: Dictionary) -> void:
	info = data
	purpose = data.purpose
	add_child(_body)
	_build(data)
	_body.scale = Vector3.ONE * float(data.get("size", 1.0))


func _build(d: Dictionary) -> void:
	var skin: Color = d.skin
	var top: Color = d.top
	var hair: Color = d.hair
	var legs: Color = d.get("legs", Color("3b3a55"))
	var shirt := Color("f3ead8") if top.v > 0.35 else Color("8b8798")
	var kind := absi(hash(d.name))
	for x in [-0.085, 0.085]:
		var leg := _joint(Vector3(x, 0.8, 0), _legs)
		_tube(leg, 0.062, 0.078, 0.4, Vector3(0, -0.2, 0), legs)
		_tube(leg, 0.048, 0.06, 0.38, Vector3(0, -0.55, 0), legs.darkened(0.06))
		Kit.box(leg, Vector3(0.105, 0.075, 0.23), Vector3(0, -0.76, 0.045), Color("5a3328"), 0.03)
		Kit.box(leg, Vector3(0.11, 0.02, 0.24), Vector3(0, -0.79, 0.045), Color("2a1c22"), 0.006)
	# Shirt underneath, with a vest, jacket, dungarees or apron on top.
	_oval(0.15, 0.17, 0.12, Vector3(0, 0.84, 0), legs)
	_oval(0.2, 0.155, 0.5, Vector3(0, 1.14, 0), shirt)
	_oval(0.09, 0.2, 0.08, Vector3(0, 1.425, 0), shirt)
	Kit.box(_body, Vector3(0.33, 0.035, 0.235), Vector3(0, 0.905, 0), Color("4a2c22"), 0.01)
	Kit.box(_body, Vector3(0.045, 0.04, 0.02), Vector3(0, 0.905, 0.12), Color("e8b25a"), 0.006)
	var sleeve := shirt
	if d.has("apron"):
		Kit.box(_body, Vector3(0.27, 0.5, 0.03), Vector3(0, 1.02, 0.145), top, 0.012)
		Kit.box(_body, Vector3(0.16, 0.1, 0.02), Vector3(0, 0.95, 0.165), top.darkened(0.2), 0.008)
		for x in [-0.1, 0.1]:
			Kit.box(_body, Vector3(0.03, 0.22, 0.02), Vector3(x, 1.36, 0.115), top, 0.005).rotation.x = -0.25
	elif kind % 3 == 0 or d.get("style", "") == "hat":
		sleeve = top
		for x in [-1, 1]:
			var side := Kit.box(_body, Vector3(0.15, 0.58, 0.29), Vector3(x * 0.115, 1.12, 0.0), top, 0.05)
			side.rotation.z = x * -0.05
			var lapel := Kit.box(_body, Vector3(0.06, 0.26, 0.025), Vector3(x * 0.066, 1.29, 0.142), top.darkened(0.18), 0.008)
			lapel.rotation.z = x * -0.22
		Kit.box(_body, Vector3(0.035, 0.3, 0.02), Vector3(0, 1.24, 0.135), Color("c9443c") if top.v > 0.35 else Color("2a2233"), 0.008)
	else:
		_oval(0.212, 0.172, 0.42, Vector3(0, 1.13, 0), top)
		Kit.box(_body, Vector3(0.075, 0.24, 0.03), Vector3(0, 1.27, 0.128), shirt, 0.008)
		for y in [0.98, 1.05, 1.12]:
			Kit.ball(_body, 0.011, Vector3(0, y, 0.142), Color("e8b25a"))
		if kind % 3 == 1:
			sleeve = top.darkened(0.08)
	for x in [-1, 1]:
		Kit.box(_body, Vector3(0.075, 0.035, 0.05), Vector3(x * 0.04, 1.445, 0.07), shirt.lightened(0.1), 0.01).rotation = Vector3(0.5, 0, x * -0.45)
		var arm := _joint(Vector3(x * 0.215, 1.38, 0), _arms)
		arm.rotation.z = x * 0.1
		Kit.ball(arm, 0.068, Vector3(0, -0.01, 0), sleeve)
		_tube(arm, 0.056, 0.048, 0.27, Vector3(0, -0.14, 0), sleeve)
		var fore := Node3D.new()
		fore.position = Vector3(0, -0.27, 0)
		fore.rotation.x = -0.35
		arm.add_child(fore)
		_tube(fore, 0.047, 0.036, 0.23, Vector3(0, -0.11, 0), sleeve)
		_tube(fore, 0.044, 0.044, 0.035, Vector3(0, -0.215, 0), shirt.lightened(0.1))
		Kit.box(fore, Vector3(0.055, 0.09, 0.07), Vector3(0, -0.27, 0.005), skin, 0.022)
		Kit.box(fore, Vector3(0.022, 0.05, 0.025), Vector3(-x * 0.03, -0.255, 0.03), skin, 0.009)
	Kit.cyl(_body, 0.055, 0.065, 0.12, Vector3(0, 1.47, 0), skin.darkened(0.06), 10)
	_head.position = Vector3(0, 1.52, 0)
	_body.add_child(_head)
	Kit.box(_head, Vector3(0.235, 0.27, 0.25), Vector3(0, 0.16, 0), skin, 0.075)
	Kit.box(_head, Vector3(0.165, 0.1, 0.19), Vector3(0, 0.035, 0.018), skin, 0.045)
	var nose := Kit.box(_head, Vector3(0.036, 0.075, 0.05), Vector3(0, 0.125, 0.132), skin.darkened(0.07), 0.014)
	nose.rotation.x = -0.25
	for x in [-1, 1]:
		Kit.box(_head, Vector3(0.03, 0.07, 0.045), Vector3(x * 0.122, 0.145, 0), skin.darkened(0.08), 0.013)
		Kit.box(_head, Vector3(0.046, 0.036, 0.012), Vector3(x * 0.056, 0.172, 0.121), Color("fffaf0"), 0.006)
		var pupil := Kit.box(_head, Vector3(0.02, 0.03, 0.012), Vector3(x * 0.054, 0.171, 0.126), Color("2a1c2e"), 0.004)
		_eyes.append(pupil)
		var lid := Kit.box(_head, Vector3(0.05, 0.04, 0.014), Vector3(x * 0.056, 0.172, 0.127), skin.darkened(0.05), 0.005)
		lid.visible = false
		_lids.append(lid)
		var brow := Kit.box(_head, Vector3(0.056, 0.013, 0.016), Vector3(x * 0.057, 0.212, 0.126), hair.darkened(0.25), 0.004)
		brow.rotation.z = x * -0.12
		Kit.box(_head, Vector3(0.028, 0.011, 0.012), Vector3(x * 0.027, 0.062, 0.119), skin.darkened(0.5), 0.003).rotation.z = x * 0.35
	Kit.box(_head, Vector3(0.036, 0.011, 0.012), Vector3(0, 0.058, 0.12), skin.darkened(0.5), 0.003)
	_hair(d.get("style", "short"), hair, top, d.get("beard", false))
	if kind % 4 == 1 or d.get("style", "") == "bun":
		for x in [-0.056, 0.056]:
			for part in [[Vector3(0.07, 0.008, 0.01), Vector3(0, 0.031, 0)], [Vector3(0.07, 0.008, 0.01), Vector3(0, -0.031, 0)], [Vector3(0.008, 0.062, 0.01), Vector3(0.033, 0, 0)], [Vector3(0.008, 0.062, 0.01), Vector3(-0.033, 0, 0)]]:
				Kit.box(_head, part[0], Vector3(x, 0.171, 0.142) + part[1], Color("3a2438"), 0.003)


func _hair(style: String, hair: Color, top: Color, beard: bool) -> void:
	match style:
		"hat":
			Kit.cyl(_head, 0.235, 0.24, 0.022, Vector3(0, 0.265, 0.01), hair, 14)
			Kit.cyl(_head, 0.115, 0.14, 0.13, Vector3(0, 0.335, 0), hair, 12)
			Kit.cyl(_head, 0.142, 0.143, 0.03, Vector3(0, 0.29, 0), Color("8f3a34"), 12)
			Kit.box(_head, Vector3(0.23, 0.052, 0.016), Vector3(0, 0.172, 0.137), Color("14101c"), 0.012)
			return
		"cap":
			Kit.box(_head, Vector3(0.262, 0.12, 0.272), Vector3(0, 0.285, -0.005), top.lightened(0.15), 0.055)
			Kit.box(_head, Vector3(0.2, 0.018, 0.13), Vector3(0, 0.245, 0.17), top, 0.008).rotation.x = 0.12
			Kit.box(_head, Vector3(0.25, 0.1, 0.09), Vector3(0, 0.19, -0.095), hair, 0.03)
			return
	Kit.box(_head, Vector3(0.262, 0.11, 0.27), Vector3(0, 0.285, -0.012), hair, 0.05)
	Kit.box(_head, Vector3(0.258, 0.2, 0.1), Vector3(0, 0.2, -0.095), hair, 0.04)
	for x in [-1, 1]:
		Kit.box(_head, Vector3(0.022, 0.1, 0.09), Vector3(x * 0.12, 0.215, 0.03), hair, 0.009)
	match style:
		"bun":
			Kit.ball(_head, 0.075, Vector3(0, 0.375, -0.045), hair.lightened(0.05))
			for x in [-0.055, 0.055]:
				Kit.box(_head, Vector3(0.12, 0.05, 0.05), Vector3(x, 0.268, 0.105), hair.lightened(0.05), 0.02).rotation.z = signf(x) * -0.3
		"long":
			Kit.box(_head, Vector3(0.27, 0.36, 0.11), Vector3(0, 0.08, -0.1), hair, 0.045)
			for x in [-1, 1]:
				Kit.box(_head, Vector3(0.05, 0.3, 0.1), Vector3(x * 0.128, 0.1, -0.015), hair.lightened(0.04), 0.02)
			Kit.box(_head, Vector3(0.17, 0.05, 0.05), Vector3(0.035, 0.262, 0.11), hair.lightened(0.05), 0.02).rotation.z = -0.2
		_:
			for i in 4:
				var tuft := Kit.box(_head, Vector3(0.075, 0.06, 0.1), Vector3(-0.085 + i * 0.057, 0.315, 0.06), hair.lightened(0.03 * (i % 2)), 0.024)
				tuft.rotation = Vector3(-0.3, 0, 0.25 - i * 0.16)
	if beard:
		Kit.box(_head, Vector3(0.19, 0.11, 0.1), Vector3(0, 0.015, 0.075), hair, 0.035)
		Kit.box(_head, Vector3(0.12, 0.024, 0.03), Vector3(0, 0.085, 0.128), hair.lightened(0.05), 0.01)


func _joint(pos: Vector3, into: Array[Node3D]) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	_body.add_child(n)
	into.append(n)
	return n


func _tube(parent: Node, top: float, bottom: float, height: float, pos: Vector3, colour: Color) -> void:
	Kit.cyl(parent, top, bottom, height, pos, colour, 9)


## A body section, wider than it is deep.
func _oval(top: float, bottom: float, height: float, pos: Vector3, colour: Color) -> void:
	Kit.cyl(_body, top, bottom, height, pos, colour, 12).scale.z = 0.68


## Shows a short line over the customer's head.
func speak(text: String) -> void:
	if _bubble:
		_bubble.queue_free()
		_bubble = null
	if text == "":
		return
	_bubble = Node3D.new()
	_bubble.position.y = 0.22 + 1.95 * _body.scale.y
	add_child(_bubble)
	var width := 0.14 + text.length() * 0.042
	Kit.box(_bubble, Vector3(width + 0.03, 0.19, 0.012), Vector3(0, 0, -0.006), Color("4b3566"), 0.03)
	Kit.box(_bubble, Vector3(width, 0.16, 0.016), Vector3.ZERO, Color("fff0cf"), 0.03, 0.35)
	Kit.box(_bubble, Vector3(0.055, 0.055, 0.012), Vector3(0, -0.085, 0), Color("fff0cf"), 0.004, 0.35).rotation.z = PI / 4
	Kit.label(_bubble, text, Vector3(0, 0, 0.0095), 0.085, Color("3a2438"))
	for m in _bubble.get_children():
		if m is MeshInstance3D:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func walk(points: Array[Vector3]) -> void:
	_path = points.duplicate()
	walking = not _path.is_empty()


func _process(delta: float) -> void:
	_clock += delta
	var cam := get_viewport().get_camera_3d()
	if _bubble and cam:
		var to_cam := cam.global_position - _bubble.global_position
		_bubble.global_rotation = Vector3(0, atan2(to_cam.x, to_cam.z), 0)
	var shut := fmod(_clock, 3.7) < 0.12
	for l in _lids:
		l.visible = shut
	if not walking:
		_stand(delta)
		return
	var to := _path[0] - position
	to.y = 0
	if to.length() < 0.05:
		_path.pop_front()
		if _path.is_empty():
			walking = false
			arrived.emit()
		return
	position += to.normalized() * minf(to.length(), 1.7 * delta)
	face(position + to, delta)
	_step += delta * 8.0
	for i in 2:
		var swing := sin(_step) * (1 if i == 0 else -1)
		_legs[i].rotation.x = swing * 0.5
		_arms[i].rotation.x = -swing * 0.45
	_body.position.y = absf(cos(_step)) * 0.03 - 0.015
	_body.rotation.z = sin(_step) * 0.02


func _stand(delta: float) -> void:
	var busy_hands := playing or (worker != null and worker.job != null)
	_body.position.y = sin(_clock * 2.0) * 0.005
	_body.rotation.z = lerpf(_body.rotation.z, sin(_clock * 0.7) * 0.02, delta * 4)
	_head.rotation.y = sin(_clock * 0.45) * 0.14
	_head.rotation.z = sin(_clock * 0.8) * 0.05
	_head.rotation.x = lerpf(_head.rotation.x, 0.25 if busy_hands and worker else 0.02, delta * 4)
	for i in 2:
		_legs[i].rotation.x = lerpf(_legs[i].rotation.x, 0.0, delta * 10)
		var goal := -0.12 + sin(_clock * 1.1 + i * 2.0) * 0.05
		if busy_hands:
			goal = -0.85 + sin(_clock * 13.0 + i * 2.1) * 0.09
		_arms[i].rotation.x = lerpf(_arms[i].rotation.x, goal, delta * 8)


func face(point: Vector3, delta := 1.0) -> void:
	var d := point - position
	rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, delta * 9.0))
