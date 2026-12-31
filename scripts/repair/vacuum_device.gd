class_name VacuumDevice extends RepairDevice
## A robot vacuum full of hair. Pull the strands off from the top down, look under the roller,
## and give it a new side brush.

const SLOT := Vector3(0, 0.041, -0.045)
const ROLLER_AWAY := Vector3(-0.33, 0.026, 0.06)
const SIDE := Vector3(0.135, 0.0505, -0.1)
const SOCK := Vector3(0.03, 0.036, -0.045)
const COLORS := ["6b3a1e", "e2b04a", "b23a2a", "2b2f3d", "f2f2f2", "ff7fa3", "8a63e8"]

var strands: Array[Dictionary] = []  ## {"line", "part"}, the lowest first
var roller: RepairPart
var sock: RepairPart
var side: RepairPart
var roller_in := true


func setup(rng: RandomNumberGenerator, colour: Color) -> void:
	view_distance = 0.54
	stage = Stage.OPEN
	DeviceModels.put(self, "vac_body", Vector3.ZERO, colour)
	sock = RepairPart.make(self, "sock", Vector3(0.08, 0.02, 0.07), SOCK)
	DeviceModels.put(sock, "vac_sock").rotation.y = 0.9
	RepairPart.make(self, "slot", Vector3(0.25, 0.01, 0.08), SLOT - Vector3(0, 0.022, 0))
	roller = RepairPart.make(self, "roller", Vector3(0.235, 0.05, 0.056), SLOT)
	DeviceModels.put(roller, "vac_brush")
	RepairPart.make(self, "hub", Vector3(0.045, 0.012, 0.045), SIDE - Vector3(0, 0.006, 0))
	side = _side(true)
	side.position = SIDE
	DeviceModels.put(add_tray("vac_brush", Vector3(0.36, 0, 0.08)), "vac_side_brush")
	_tangle(rng)


## Six wavy strands, dealt again until enough of them cross to make a puzzle.
func _tangle(rng: RandomNumberGenerator) -> void:
	var lines: Array[PackedVector2Array] = []
	while true:
		lines.clear()
		for i in 6:
			var from := Vector2(rng.randf_range(-0.105, 0.105), rng.randf_range(-0.07, -0.06))
			var to := Vector2(rng.randf_range(-0.105, 0.105), rng.randf_range(0.06, 0.07))
			if i % 3 == 0:
				from = Vector2(-0.125, rng.randf_range(-0.035, 0.035))
				to = Vector2(0.125, rng.randf_range(-0.035, 0.035))
			var line := PackedVector2Array()
			var side_way := (to - from).orthogonal().normalized()
			var wave := rng.randf_range(0.006, 0.013) * (1.0 if rng.randf() < 0.5 else -1.0)
			for k in 17:
				var f := k / 16.0
				line.append(from.lerp(to, f) + side_way * sin(f * TAU) * wave)
			lines.append(line)
		var crossed := 0
		var alone := false
		for a in 6:
			var mine := range(6).filter(func(b: int) -> bool: return b != a and _cross(lines[a], lines[b])).size()
			crossed += mine
			alone = alone or mine == 0
		if crossed >= 14 and not alone:
			break
	var colors := COLORS.duplicate()
	for i in 6:
		var c := Color(colors.pop_at(rng.randi_range(0, colors.size() - 1)))
		var p := RepairPart.new()
		p.kind = "hair"
		p.index = i
		p.collision_layer = 4
		p.collision_mask = 0
		p.monitoring = false
		p.position = SLOT + Vector3(0, 0.03 + 0.0062 * i, 0)
		var points: Array[Vector3] = []
		for q in lines[i]:
			points.append(Vector3(q.x, 0, q.y))
		for k in range(0, 16, 2):
			var box := Kit.shape(Vector3(0.011, 0.005, points[k].distance_to(points[k + 2]) + 0.002))
			box.position = (points[k] + points[k + 2]) / 2.0
			box.rotation.y = atan2(points[k + 2].x - points[k].x, points[k + 2].z - points[k].z)
			p.add_child(box)
		Kit.add(p, Kit.tube(points, 0.0034), Vector3.ZERO, Kit.mat(c))
		add_child(p)
		strands.append({"line": lines[i], "part": p})


static func _cross(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for i in a.size() - 1:
		for k in b.size() - 1:
			if Geometry2D.segment_intersects_segment(a[i], a[i + 1], b[k], b[k + 1]) != null:
				return true
	return false


## True when another strand lies across this one.
func is_pinned(i: int) -> bool:
	for k in range(i + 1, strands.size()):
		if strands[k].part and _cross(strands[i].line, strands[k].line):
			return true
	return false


func hair_left() -> int:
	return strands.filter(func(s: Dictionary) -> bool: return s.part != null).size()


func hint() -> String:
	return "Its brush is knotted with hair. Pull off one strand at a time, always one that has nothing lying across it."


func next_step() -> String:
	if hair_left() > 0:
		return "Find a strand that lies on top of all the others it touches."
	if sock and roller_in:
		return "The roller still sounds stuck. Lift it out and look underneath."
	if sock:
		return "There is something in there that is not a part."
	if not roller_in:
		return "Click the roller to put it back."
	if side == null or side.data.bad:
		return "The little yellow side brush has lost its arms."
	return "Test it when you think it is right."


func find_problem() -> String:
	if hair_left() > 0:
		return "It coughs, and stops. There is still hair around the roller."
	if not roller_in:
		return "It drives around very nicely and cleans nothing. The roller is on the bench."
	if sock:
		return "It hums, and jams. Something soft is stuck under the roller."
	if side == null:
		return "It leaves every corner dirty. The side brush is missing."
	if side.data.bad:
		return "It pats the corners with a stump. The side brush is worn out."
	return ""


func parts_needed() -> Dictionary:
	return {} if side and not side.data.bad else {"vac_brush": 1}


func look_spot() -> Vector3:
	return SLOT if hair_left() > 0 or sock or not roller_in else SIDE


func set_repaired() -> void:
	super()
	for s in strands:
		if s.part:
			s.part.queue_free()
			s.part = null
	if sock:
		sock.queue_free()
		sock = null
	roller.position = SLOT
	roller_in = true
	if side == null or side.data.bad:
		if side:
			side.queue_free()
		side = _side(false)
		side.position = SIDE


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind == "hub" and side == null:
			side = place_held(SIDE)
			tell("Three good arms. Corners, beware.", "good")
		return
	if part == null:
		return
	match part.kind:
		"hair":
			if is_pinned(part.index):
				mistakes += 1
				Sfx.play("bad")
				tell("It snags and pulls tighter. Another strand lies across that one.", "bad")
				var t := create_tween()
				t.tween_property(part, "position:x", 0.008, 0.05)
				t.tween_property(part, "position:x", 0.0, 0.12)
				return
			strands[part.index].part = null
			bin(part)
			Sfx.play("scrub")
			if hair_left() == 0:
				tell("That is the last of it. You could knit a cat.", "good")
		"roller":
			if hair_left() > 0:
				tell("The hair is holding the roller in. Pull that off first.")
			elif roller_in:
				roller_in = false
				create_tween().tween_property(roller, "position", ROLLER_AWAY, 0.25)
				Sfx.play("place")
				tell("A sock! It ate a sock." if sock else "The roller is out.")
			elif sock:
				tell("Take that sock out first.")
			else:
				_put_back()
		"slot":
			if not roller_in and sock == null:
				_put_back()
		"sock":
			bin(sock)
			sock = null
			tell("One sock, slightly chewed. Now put the roller back.", "good")
		"side":
			var p := side
			side = null
			if p.data.bad:
				bin(p)
				tell("All stump, no brush. Fit a new one from the tray.")
			else:
				hold(p, point)
		"hub":
			tell("The side brush goes here.")
		"tray":
			if side:
				tell("Take the worn side brush off first.")
			elif Shop.take("vac_brush"):
				grab_from_tray(part, _side(false), 0.0, point)
			else:
				tell("No vacuum brushes left. Order one at the computer.", "bad")


func _put_back() -> void:
	roller_in = true
	create_tween().tween_property(roller, "position", SLOT, 0.25)
	Sfx.play("place")
	tell("The roller spins freely.", "good")


func _side(bad: bool) -> RepairPart:
	var p := RepairPart.make(self, "side", Vector3(0.06, 0.012, 0.06), Vector3.ZERO)
	p.data = {"bad": bad, "item": "vac_brush", "turn": 0.0}
	DeviceModels.put(p, "vac_side_brush_bad" if bad else "vac_side_brush")
	return p
