class_name HandheldDevice extends RepairDevice
## A games handheld with cracked circuit tracks. Hold the mouse and draw solder along each one
## without slipping. One track hides under a metal shield.

const Y := 0.056
const STRAY := 0.017
const TRACKS := [
	[Vector2(-0.13, -0.075), Vector2(-0.06, -0.075), Vector2(-0.02, -0.035), Vector2(0.06, -0.035)],
	[Vector2(-0.13, 0.0), Vector2(-0.08, 0.0), Vector2(-0.045, 0.04), Vector2(0.03, 0.04), Vector2(0.055, 0.015)],
	[Vector2(0.1, -0.08), Vector2(0.14, -0.045), Vector2(0.1, 0.0), Vector2(0.14, 0.045)],
]

var soldered: Array[bool] = [false, false, false]
var shield: RepairPart
var tracing := -1
var slips := 0
var _along := 0.0
var _last := Vector2.ZERO
var _ink: Array[Node3D] = []


func setup(colour: Color) -> void:
	view_distance = 0.56
	set_meta("colour", colour)
	cover_away = Vector3(-0.42, 0.0, -0.05)
	Kit.box(self, Vector3(0.38, 0.05, 0.24), Vector3(0, 0.025, 0), colour, 0.014)
	Kit.box(self, Vector3(0.35, 0.004, 0.21), Vector3(0, 0.051, 0), Color("1f5a48"), 0.001)
	for p in [Vector3(-0.15, 0.056, 0.075), Vector3(-0.1, 0.056, 0.08), Vector3(0.02, 0.056, 0.085), Vector3(0.02, 0.056, -0.085)]:
		Kit.box(self, Vector3(0.028, 0.008, 0.018), p, Color("1c1a2b"), 0.002)
	for i in TRACKS.size():
		var pts: Array = TRACKS[i]
		for k in pts.size() - 1:
			_strip(self, pts[k], pts[k + 1], 0.012, 0.0535, Color("15382e"))
			_strip(self, pts[k], pts[k + 1], 0.0035, 0.0545, Color("7a3d2a"))
		for end in [0, pts.size() - 1]:
			var pad := RepairPart.make(self, "pad", Vector3(0.036, 0.02, 0.036), Vector3(pts[end].x, Y, pts[end].y), i)
			pad.data.end = end != 0
			Kit.cyl(pad, 0.011, 0.011, 0.005, Vector3.ZERO, Color("f5b942") if end == 0 else Color("8fc7ff"), 10, 0.3)
		var ink := Node3D.new()
		add_child(ink)
		_ink.append(ink)
	shield = RepairPart.make(self, "shield", Vector3(0.09, 0.02, 0.17), Vector3(0.12, 0.066, -0.015))
	Kit.box(shield, Vector3(0.088, 0.014, 0.17), Vector3.ZERO, Color("a9adbd"), 0.004, 0.0, 0.3)
	Kit.box(shield, Vector3(0.05, 0.002, 0.1), Vector3(0, 0.007, 0), Color("8a8ea0"), 0.0005)
	var lid := RepairPart.make(self, "cover", Vector3(0.38, 0.03, 0.24), Vector3(0, 0.085, 0))
	Kit.box(lid, Vector3(0.385, 0.026, 0.245), Vector3.ZERO, colour.lightened(0.1), 0.01)
	Kit.box(lid, Vector3(0.18, 0.003, 0.15), Vector3(0, 0.0135, -0.01), Color("bfe08a"), 0.002, 0.25)
	for d in [Vector3(0.036, 0.008, 0.012), Vector3(0.012, 0.008, 0.036)]:
		Kit.box(lid, d, Vector3(-0.14, 0.016, 0), Color("2a2233"), 0.002)
	for p in [Vector3(0.125, 0.016, 0.02), Vector3(0.155, 0.016, -0.015)]:
		Kit.cyl(lid, 0.012, 0.012, 0.008, p, Color("e2574c"), 10)
	set_cover(lid)
	for x in [-0.165, 0.165]:
		add_screw(Vector3(x, 0.101, 0.095))
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var shell: Color = get_meta("colour")
	Detail.board(self, Rect2(-0.172, -0.102, 0.344, 0.204), 0.0531, Color("1f5a48"), 5)
	var d := Detail.new()
	for x in [-0.09, 0.09]:
		d.box(Vector3(0.09, 0.022, 0.01), Vector3(x, 0.036, -0.121), Color("6b6880"), 0.0, 0.003)
	d.box(Vector3(0.05, 0.014, 0.004), Vector3(0, 0.026, 0.121), Color("1c1a2b"), 0.0, 0.001)
	for x in [-0.12, 0.12]:
		d.vents(4, Vector3(0.003, 0.014, 0.003), Vector3(0.007, 0, 0), Vector3(x, 0.026, 0.1205), shell.darkened(0.45))
	d.cyl(0.005, 0.004, Vector3(0.17, 0.036, 0.121), Color("1c1a2b"), Detail.FRONT)
	# Punched holes and spot welds on the metal shield.
	var can := Detail.new()
	for i in 12:
		can.cyl(0.0032, 0.0006, Vector3((i % 3 - 1) * 0.014, 0.0083, (i / 3 - 1.5) * 0.02), Color("5d6172"), Basis(), 8)
	for z in [-0.074, 0.074]:
		for i in 5:
			can.cyl(0.0024, 0.0008, Vector3((i - 2) * 0.017, 0.0072, z), Color("8a8ea0"), Basis(), 8)
	can.build(shield)
	d.build(self)
	var top := Detail.new()
	top.seam(Vector2(0.385, 0.245), 0.0131, shell.darkened(0.2), 0.007)
	top.box(Vector3(0.206, 0.0022, 0.178), Vector3(0, 0.0135, -0.008), Color("3a3547"), 0.0, 0.001)
	for i in 6:
		top.box(Vector3(0.012, 0.0006, 0.012), Vector3(-0.05 + i * 0.012, 0.0152, 0.03 - 0.012 * absi(i % 4 - 2)), Color("8fb35c"), 0.0, 0.0002)
	top.box(Vector3(0.16, 0.0006, 0.004), Vector3(0, 0.0152, 0.046), Color("8fb35c"), 0.0, 0.0002)
	top.cyl(0.0032, 0.002, Vector3(-0.097, 0.0148, -0.05), Color("e2574c"), Basis(), 8, 0.9)
	top.cyl(0.026, 0.0016, Vector3(-0.14, 0.0134, 0), shell.darkened(0.14), Basis(), 18)
	for at in [Vector3(0.125, 0.0134, 0.02), Vector3(0.155, 0.0134, -0.015)]:
		top.cyl(0.0155, 0.0016, at, shell.darkened(0.2), Basis(), 14)
	for x in [-0.02, 0.02]:
		top.box(Vector3(0.024, 0.005, 0.007), Vector3(x, 0.0142, 0.099), Color("3a3547"), 0.35, 0.002)
	top.vents(5, Vector3(0.003, 0.0012, 0.03), Vector3(0.008, 0, 0), Vector3(0.13, 0.0132, 0.075), shell.darkened(0.4))
	top.build(cover)


func hint() -> String:
	return "Hold the left button on a gold dot and draw solder along the cracked track to the blue dot. Go steady."


func find_problem() -> String:
	if not (soldered[0] and soldered[1]):
		return "The screen flickers. A track is still cracked."
	if not soldered[2]:
		return "It turns on, but the buttons are dead. Check under that metal shield."
	return ""


func quality() -> float:
	return maxf(0.4, super() - 0.04 * slips)


func set_repaired() -> void:
	super()
	for i in 3:
		soldered[i] = true
		_draw(i, _length(i))


func drop_held() -> void:
	_stop()


func _on_press(part: RepairPart, _point: Vector3) -> void:
	if part == null:
		return
	if part.kind == "shield":
		bin(part)
		tell("Aha. Another cracked track under the shield.")
	elif part.kind == "pad" and not soldered[part.index]:
		if part.data.end:
			tell("Start from the gold dot.")
			return
		tracing = part.index
		_along = 0.0
		_last = TRACKS[tracing][0]
		Sfx.play("click")


func on_move(point: Vector3) -> void:
	if tracing < 0:
		return
	var to := Vector2(point.x, point.z)
	var from := _last
	var steps := maxi(1, int(from.distance_to(to) / 0.004))
	for i in steps:
		var p := from.lerp(to, float(i + 1) / steps)
		var best := _nearest(tracing, p)
		if best.y > STRAY:
			slips += 1
			Sfx.play("bad")
			tell("Slipped! Start that track again from the gold dot.", "bad")
			_stop()
			return
		if best.x > _along and best.x < _along + 0.03:
			_along = best.x
	_last = to
	_draw(tracing, _along)
	if _along >= _length(tracing) - 0.008:
		soldered[tracing] = true
		_draw(tracing, _length(tracing))
		tracing = -1
		Sfx.play("good")
		tell("A clean joint.", "good")


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if tracing >= 0:
		tell("Keep holding until you reach the blue dot.")
		_stop()


func _stop() -> void:
	if tracing >= 0:
		_draw(tracing, 0.0)
	tracing = -1


func _length(i: int) -> float:
	var total := 0.0
	for k in TRACKS[i].size() - 1:
		total += TRACKS[i][k].distance_to(TRACKS[i][k + 1])
	return total


## x: how far along the track the nearest point is; y: how far away it is.
func _nearest(i: int, p: Vector2) -> Vector2:
	var best := Vector2(0, INF)
	var run := 0.0
	for k in TRACKS[i].size() - 1:
		var a: Vector2 = TRACKS[i][k]
		var b: Vector2 = TRACKS[i][k + 1]
		var c := Geometry2D.get_closest_point_to_segment(p, a, b)
		if c.distance_to(p) < best.y:
			best = Vector2(run + a.distance_to(c), c.distance_to(p))
		run += a.distance_to(b)
	return best


func _draw(i: int, upto: float) -> void:
	for c in _ink[i].get_children():
		c.queue_free()
	var left := upto
	for k in TRACKS[i].size() - 1:
		var a: Vector2 = TRACKS[i][k]
		var b: Vector2 = TRACKS[i][k + 1]
		var seg := minf(left, a.distance_to(b))
		if seg <= 0.001:
			return
		_strip(_ink[i], a, a + (b - a).normalized() * seg, 0.008, 0.0565, Color("e6e8f2"))
		left -= seg


func _strip(parent: Node, a: Vector2, b: Vector2, width: float, y: float, colour: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(a.distance_to(b) + width * 0.6, 0.002, width)
	var mid := (a + b) / 2.0
	var m := Kit.add(parent, mesh, Vector3(mid.x, y, mid.y), Kit.mat(colour))
	m.rotation.y = -(b - a).angle()
