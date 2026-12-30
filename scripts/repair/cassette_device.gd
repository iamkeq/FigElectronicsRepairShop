class_name CassetteDevice extends RepairDevice
## A cassette player that has eaten a tape. Wind the loose tape back in by circling the marked reel with
## the mouse, then stretch a new belt over the two wheels.

const REELS: Array[Vector3] = [Vector3(-0.125, 0.052, -0.05), Vector3(-0.035, 0.052, -0.05)]
const WHEELS: Array[Vector3] = [Vector3(0.075, 0.044, -0.075), Vector3(0.12, 0.044, 0.06)]
const WHEEL_SIZE: Array[float] = [0.018, 0.027]
const TURNS := 4.0  ## how many times round before the tape is in

var way := 1  ## 1 when the reel winds clockwise, -1 when it goes the other way
var loose := 1.0  ## how much tape is still hanging out
var belt: RepairPart  ## whatever is on the wheels now, or null
var winding := false
var hooked := -1  ## the wheel a new belt has been looped over first
var _angle := 0.0
var _reel: RepairPart
var _full: Node3D
var _tangle := Node3D.new()


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.6
	cover_away = Vector3(-0.47, 0.0, -0.03)
	way = 1 if rng.randf() < 0.5 else -1
	var body := Color("f08a3c")
	Kit.slab(self, Vector3(0.38, 0.02, 0.27), Vector3(0, 0.01, 0), body.darkened(0.3), 0.026)
	Kit.ring(self, Vector3(0.38, 0.065, 0.27), Vector3(0, 0.0325, 0), body, 0.026)
	Kit.box(self, Vector3(0.34, 0.005, 0.23), Vector3(0, 0.0225, 0), Color("2a3f5c"), 0.001)
	# The cassette, with its two reels showing.
	Kit.slab(self, Vector3(0.2, 0.016, 0.125), Vector3(-0.08, 0.035, -0.05), Color("eef2f7"), 0.008)
	Kit.box(self, Vector3(0.17, 0.002, 0.075), Vector3(-0.08, 0.044, -0.05), Color("1c2231"), 0.0005)
	for i in 2:
		var r := RepairPart.make(self, "reel", Vector3(0.076, 0.03, 0.076), REELS[i], i)
		var pack := Kit.cyl(r, 0.034, 0.034, 0.008, Vector3(0, -0.004, 0), Color("6b3f2a"), 20)
		if i == 1:
			_reel = r
			_full = pack
		else:
			pack.scale = Vector3(0.62, 1.0, 0.62)
		Kit.cyl(r, 0.013, 0.013, 0.012, Vector3.ZERO, Color("ffffff"), 12)
		for k in 6:
			var tooth := Kit.box(r, Vector3(0.004, 0.013, 0.006), Vector3(cos(k * TAU / 6), 0, sin(k * TAU / 6)) * 0.0105, Color("8d97a6"), 0.0006)
			tooth.rotation.y = -k * TAU / 6
		if i == 1:
			Kit.box(r, Vector3(0.005, 0.003, 0.011), Vector3(0, 0.007, -0.007), Color("e8483f"), 0.0005)
	_arrow(REELS[1] + Vector3(0, -0.0065, 0))
	# Loops of tape that have spilled out of the front.
	_tangle.position = Vector3(-0.08, 0.034, 0.008)
	add_child(_tangle)
	var tape := Detail.new()
	for k in 5:
		var at := Vector3(-0.055 + k * 0.026, 0.004 * (k % 3), 0.036 + 0.012 * (k % 2))
		var size := Vector2(0.024 + 0.006 * (k % 3), 0.036)
		var last := at + Vector3(size.x, 0, 0)
		for n in range(1, 15):
			var a := TAU * n / 14
			var p: Vector3 = at + Vector3(cos(a) * size.x, sin(a * 2.0 + k) * 0.004, sin(a) * size.y)
			tape.box(Vector3(last.distance_to(p) + 0.002, 0.007, 0.0012), (last + p) / 2, Color("7a4a30"), -atan2(p.z - last.z, p.x - last.x), 0.0002)
			last = p
	tape.build(_tangle)
	for i in 2:
		var w := RepairPart.make(self, "wheel", Vector3(0.07, 0.04, 0.07), WHEELS[i], i)
		Kit.cyl(w, WHEEL_SIZE[i], WHEEL_SIZE[i], 0.012, Vector3(0, -0.006, 0), Color("d9dbe6"), 18, 0.0, 0.3)
		Kit.cyl(w, WHEEL_SIZE[i] + 0.003, WHEEL_SIZE[i] + 0.003, 0.0025, Vector3(0, -0.0135, 0), Color("8d97a6"), 18, 0.0, 0.3)
		Kit.cyl(w, 0.005, 0.005, 0.018, Vector3(0, -0.002, 0), Color("e0a030"), 10, 0.0, 0.3)
	belt = RepairPart.make(self, "belt", Vector3(0.08, 0.02, 0.09), Vector3(0.105, 0.034, 0.0))
	belt.data = {"snapped": true, "item": "belt"}
	var limp := Detail.new()
	var from := Vector3(-0.03, 0, -0.045)
	for n in range(1, 13):
		var to := Vector3(-0.03 + 0.055 * n / 12.0 + 0.014 * sin(n * 1.1), 0.002 * (n % 2), -0.045 + 0.095 * n / 12.0)
		limp.box(Vector3(from.distance_to(to) + 0.002, 0.005, 0.0045), (from + to) / 2, Color("23252f"), -atan2(to.z - from.z, to.x - from.x), 0.0008)
		from = to
	limp.build(belt)
	var tray := add_tray("belt", Vector3(0.32, 0, 0.01))
	_belt_model(tray, Vector3(0, 0.002, -0.03), Vector3(0, 0.002, 0.03), 0.02, 0.02)
	var lid := RepairPart.make(self, "cover", Vector3(0.38, 0.03, 0.27), Vector3(0, 0.077, 0))
	Kit.slab(lid, Vector3(0.385, 0.022, 0.275), Vector3.ZERO, body.lightened(0.08), 0.028)
	Kit.slab(lid, Vector3(0.2, 0.005, 0.12), Vector3(-0.07, 0.0125, -0.05), Color("33415c"), 0.012)
	set_cover(lid)
	for x in [-0.165, 0.165]:
		add_screw(Vector3(x, 0.091, 0.11))
	add_screw(Vector3(0.165, 0.091, -0.11))
	_wind(0.0)
	_dress(body)


## Looks only: nothing here can be clicked.
func _dress(body: Color) -> void:
	Detail.board(self, Rect2(-0.165, -0.11, 0.33, 0.22), 0.025, Color("2a3f5c"), 5, [Rect2(-0.19, -0.12, 0.225, 0.235), Rect2(0.045, -0.11, 0.11, 0.21)], false)
	var d := Detail.new()
	d.case_inside(0.345, 0.23, 0.025, 0.058, body)
	d.feet(0.38, 0.27)
	d.box(Vector3(0.1, 0.0015, 0.2), Vector3(0.1, 0.0258, -0.005), Color("7f8596"), 0.0, 0.0004, 0.0, 0.3)
	# A row of buttons along the front, one of them red.
	for i in 6:
		d.box(Vector3(0.036, 0.018, 0.012), Vector3(-0.11 + i * 0.041, 0.04, 0.138), Color("e8483f") if i == 0 else Color("eef2f7"), 0.0, 0.003)
	d.build(self)
	var top := Detail.new()
	top.seam(Vector2(0.385, 0.275), 0.0111, body.darkened(0.25))
	for x in [-0.11, -0.03]:
		top.cyl(0.015, 0.002, Vector3(x, 0.016, -0.05), Color("eef2f7"), Basis(), 14)
		top.cyl(0.007, 0.0025, Vector3(x, 0.0165, -0.05), Color("1c2231"), Basis(), 8)
	top.vents(9, Vector3(0.004, 0.0012, 0.12), Vector3(0.0105, 0, 0), Vector3(0.11, 0.0112, 0.0), body.darkened(0.45))
	top.box(Vector3(0.2, 0.0018, 0.012), Vector3(-0.07, 0.0115, 0.055), Color("eef2f7"), 0.0, 0.0005)
	top.build(cover)


## Shows which way the reel winds.
func _arrow(at: Vector3) -> void:
	var d := Detail.new()
	for k in 9:
		var a := (-2.6 + k * 0.26) if way > 0 else (-0.54 - k * 0.26)
		d.box(Vector3(0.004, 0.0015, 0.0112), at + Vector3(cos(a), 0, sin(a)) * 0.0405, Color("ffd34d"), -a, 0.0003, 0.4)
	var end := (-2.6 + 9 * 0.26) if way > 0 else (-0.54 - 9 * 0.26)
	for s in [-1, 1]:
		var tip := at + Vector3(cos(end), 0, sin(end)) * 0.0405
		var back: Vector3 = at + Vector3(cos(end - way * 0.24), 0, sin(end - way * 0.24)) * (0.0405 + s * 0.0075)
		var mid: Vector3 = (tip + back) / 2
		d.box(Vector3(tip.distance_to(back) + 0.003, 0.0015, 0.004), mid, Color("ffd34d"), -atan2(back.z - tip.z, back.x - tip.x), 0.0003, 0.4)
	d.build(self)


func hint() -> String:
	return "The tape has spilled out all over the place. It has to go back in before anything else."


func next_step() -> String:
	if loose > 0.0:
		return hint()
	if belt == null:
		return "Nothing joins the two wheels now."
	return "The tape is safe. See if anything else in there has given up." if belt.data.snapped else "Test it when you think it is right."


func parts_needed() -> Dictionary:
	return {} if belt and not belt.data.snapped else {"belt": 1}


func find_problem() -> String:
	if loose > 0.0:
		return "Crunch, crunch. It is chewing the tape that is hanging out."
	if belt == null:
		return "The motor hums, but nothing turns. There is no belt on the wheels."
	if belt.data.snapped:
		return "The motor hums, but nothing turns. That belt has snapped."
	return ""


func look_spot() -> Vector3:
	if loose > 0.0:
		return _tangle.position + Vector3(0, 0, 0.03)
	return (WHEELS[0] + WHEELS[1]) / 2


func set_repaired() -> void:
	super()
	loose = 0.0
	_wind(0.0)
	if belt and belt.data.snapped:
		belt.queue_free()
		belt = null
	if belt == null:
		belt = _new_belt()
		_lay_belt(belt, WHEELS[1])


func drop_held() -> void:
	winding = false
	hooked = -1
	super()


func on_move(point: Vector3) -> void:
	if winding:
		var now := atan2(point.z - REELS[1].z, point.x - REELS[1].x)
		var turned := wrapf(now - _angle, -PI, PI)
		_angle = now
		if Vector2(point.x - REELS[1].x, point.z - REELS[1].z).length() > 0.006:
			_wind(turned)
	elif held and hooked >= 0:
		_lay_belt(held, Vector3(point.x, WHEELS[0].y, point.z), hooked)
	else:
		super(point)


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if winding and loose > 0.0:
		tell("Keep going round. There is still some hanging out." if loose < 0.95 else "Hold the button down and circle round the reel, the way the arrow points.")
	winding = false


func _wind(turned: float) -> void:
	_reel.rotation.y -= turned
	var before := loose
	if loose > 0.0:
		loose = clampf(loose - turned * way / (TAU * TURNS), 0.0, 1.0)
	_tangle.scale = Vector3(0.35 + 0.65 * loose, 1.0, loose) if loose > 0.02 else Vector3.ONE * 0.001
	_full.scale = Vector3(1.0 - 0.45 * loose, 1.0, 1.0 - 0.45 * loose)
	if before > 0.0 and int(before * 12) != int(loose * 12):
		Sfx.play("click")
	if before > 0.0 and loose <= 0.0:
		winding = false
		Sfx.play("good")
		tell("All wound in, and not a crease in it.", "good")


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind == "wheel" and belt == null:
			if hooked < 0:
				hooked = part.index
				_lay_belt(held, Vector3(point.x, WHEELS[0].y, point.z), hooked)
				Sfx.play("click")
				tell("That end is on. Now stretch it over the other wheel.")
			elif part.index != hooked:
				belt = held
				held = null
				belt.collision_layer = 4
				_lay_belt(belt, WHEELS[1])
				hooked = -1
				Sfx.play("place")
				tell("Snug and springy.", "good")
		return
	if part == null:
		return
	match part.kind:
		"reel":
			if part.index == 0:
				tell("That one only lets tape out. Wind the reel with the arrow.")
			elif loose <= 0.0:
				tell("The tape is in. It doesn't need any more winding.")
			else:
				winding = true
				_angle = atan2(point.z - REELS[1].z, point.x - REELS[1].x)
		"belt":
			if part.data.snapped:
				belt = null
				bin(part)
				tell("Perished right through. " + next_step())
			else:
				tell("The new belt is on and running true.")
		"wheel":
			if belt == null:
				tell("Take a new belt from the tray first.")
			elif belt.data.snapped:
				tell("The old belt is in the way. Click it to throw it out.")
		"tray":
			if belt:
				tell("The old belt is still in there. Throw it out first." if belt.data.snapped else "There is a new belt on already.")
			elif Shop.take("belt"):
				grab_from_tray(part, _new_belt(), 0.0, point)
				tell("Loop it over one wheel, then the other.")
			else:
				tell("No belts left. Order one at the computer.", "bad")


func _new_belt() -> RepairPart:
	var b := RepairPart.make(self, "belt", Vector3(0.05, 0.012, 0.09), Vector3.ZERO)
	b.data = {"snapped": false, "item": "belt"}
	_belt_model(b, Vector3(0, 0, -0.025), Vector3(0, 0, 0.025), 0.018, 0.018)
	return b


## Stretches a belt from one wheel to a point, or to the other wheel.
func _lay_belt(b: RepairPart, to: Vector3, wheel := 0) -> void:
	for c in b.get_children():
		if not c is CollisionShape3D:
			c.free()
	var from := WHEELS[wheel]
	b.position = (from + to) / 2
	b.position.y = WHEELS[0].y - 0.005
	var half := (to - from) / 2
	half.y = 0.0
	_belt_model(b, -half, half, WHEEL_SIZE[wheel] + 0.002, (WHEEL_SIZE[1 - wheel] if hooked < 0 else 0.008) + 0.002)


## Two straight runs and a bend round each end. The straight boxes are stretched, so no new mesh is made for every length.
func _belt_model(parent: Node, a: Vector3, b: Vector3, ra: float, rb: float) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	var along := (b - a)
	var length := maxf(along.length(), 0.001)
	var dir := along / length
	var side := Vector3(-dir.z, 0, dir.x)
	for s in [-1, 1]:
		var p: Vector3 = a + side * ra * s
		var q: Vector3 = b + side * rb * s
		var run := Kit.box(n, Vector3(0.1, 0.006, 0.003), (p + q) / 2, Color("23252f"), 0.0006)
		run.scale.x = p.distance_to(q) / 0.1
		run.rotation.y = -atan2(q.z - p.z, q.x - p.x)
	for e in [[a, ra, -1.0], [b, rb, 1.0]]:
		for k in 7:
			var t: float = -PI / 2 + PI * (k + 0.5) / 7
			var out: Vector3 = dir * e[2] * cos(t) + side * sin(t)
			var bit := Kit.box(n, Vector3(0.1, 0.006, 0.003), e[0] + out * e[1], Color("23252f"), 0.0006)
			bit.scale.x = e[1] * PI / 7 * 11.5
			bit.rotation.y = -atan2(out.x, -out.z)
