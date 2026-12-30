class_name Customer extends Node3D
## A low-poly visitor. Main decides where they go; this only builds, walks and talks.

signal arrived

var info := {}
var purpose := ""  ## "repair", "buy", "collect" or "talk"
var job: RepairJob
var waited := 0.0
var walking := false
var _path: Array[Vector3] = []
var _body := Node3D.new()
var _step := 0.0
var _legs: Array[Node3D] = []


func setup(data: Dictionary) -> void:
	info = data
	purpose = data.purpose
	add_child(_body)
	var skin: Color = data.skin
	var top: Color = data.top
	var hair: Color = data.hair
	var s: float = data.get("size", 1.0)
	for x in [-0.1, 0.1]:
		var leg := Node3D.new()
		leg.position = Vector3(x, 0.75, 0)
		_body.add_child(leg)
		Kit.box(leg, Vector3(0.16, 0.7, 0.18), Vector3(0, -0.35, 0), data.get("legs", Color("3b3a55")), 0.03)
		Kit.box(leg, Vector3(0.17, 0.1, 0.27), Vector3(0, -0.7, 0.04), Color("2a2233"), 0.03)
		_legs.append(leg)
	Kit.cyl(_body, 0.19, 0.25, 0.62, Vector3(0, 1.03, 0), top, 8)
	Kit.box(_body, Vector3(0.52, 0.16, 0.26), Vector3(0, 1.31, 0), top, 0.06)
	for x in [-0.29, 0.29]:
		Kit.box(_body, Vector3(0.12, 0.5, 0.15), Vector3(x, 1.12, 0.02), top.darkened(0.12), 0.04)
		Kit.box(_body, Vector3(0.1, 0.12, 0.12), Vector3(x, 0.82, 0.03), skin, 0.04)
	Kit.cyl(_body, 0.07, 0.08, 0.1, Vector3(0, 1.42, 0), skin, 8)
	Kit.box(_body, Vector3(0.3, 0.34, 0.3), Vector3(0, 1.62, 0), skin, 0.07)
	Kit.box(_body, Vector3(0.06, 0.08, 0.06), Vector3(0, 1.6, 0.17), skin.darkened(0.1), 0.02)
	for x in [-0.07, 0.07]:
		Kit.box(_body, Vector3(0.035, 0.05, 0.02), Vector3(x, 1.66, 0.15), Color("1d1626"), 0.005)
		Kit.box(_body, Vector3(0.07, 0.016, 0.02), Vector3(x, 1.715, 0.152), hair.darkened(0.2), 0.004)
	Kit.box(_body, Vector3(0.1, 0.018, 0.02), Vector3(0, 1.525, 0.15), skin.darkened(0.45), 0.004)
	match data.get("style", "short"):
		"bun":
			Kit.box(_body, Vector3(0.33, 0.14, 0.33), Vector3(0, 1.79, -0.015), hair, 0.05)
			Kit.ball(_body, 0.1, Vector3(0, 1.9, -0.08), hair)
			Kit.box(_body, Vector3(0.25, 0.07, 0.01), Vector3(0, 1.66, 0.165), Color(0.75, 0.9, 1.0, 0.35), 0.002)
		"hat":
			Kit.cyl(_body, 0.27, 0.27, 0.03, Vector3(0, 1.77, 0), hair, 10)
			Kit.cyl(_body, 0.15, 0.17, 0.15, Vector3(0, 1.85, 0), hair, 10)
			Kit.box(_body, Vector3(0.26, 0.06, 0.02), Vector3(0, 1.66, 0.17), Color("14101c"), 0.01)
		"long":
			Kit.box(_body, Vector3(0.34, 0.13, 0.34), Vector3(0, 1.79, -0.01), hair, 0.05)
			Kit.box(_body, Vector3(0.36, 0.42, 0.12), Vector3(0, 1.58, -0.13), hair, 0.05)
		"cap":
			Kit.box(_body, Vector3(0.33, 0.12, 0.33), Vector3(0, 1.79, 0), top.lightened(0.15), 0.05)
			Kit.box(_body, Vector3(0.26, 0.03, 0.16), Vector3(0, 1.75, 0.22), top.lightened(0.05), 0.01)
		_:
			Kit.box(_body, Vector3(0.33, 0.13, 0.33), Vector3(0, 1.79, -0.01), hair, 0.04)
			if data.get("beard", false):
				Kit.box(_body, Vector3(0.28, 0.12, 0.08), Vector3(0, 1.48, 0.13), hair, 0.03)
	_body.scale = Vector3.ONE * s


func walk(points: Array[Vector3]) -> void:
	_path = points.duplicate()
	walking = not _path.is_empty()


func _process(delta: float) -> void:
	if not walking:
		_body.position.y = sin(Time.get_ticks_msec() * 0.002 + get_instance_id() % 7) * 0.006
		for l in _legs:
			l.rotation.x = lerpf(l.rotation.x, 0.0, delta * 10)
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
	_step += delta * 9.0
	_legs[0].rotation.x = sin(_step) * 0.5
	_legs[1].rotation.x = -sin(_step) * 0.5
	_body.position.y = absf(sin(_step)) * 0.03


func face(point: Vector3, delta := 1.0) -> void:
	var d := point - position
	rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, delta * 9.0))
