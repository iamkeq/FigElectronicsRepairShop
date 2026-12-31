class_name PadDevice extends RepairDevice
## A controller with stick drift. The tester shows both sticks: find the one that wanders, swap it,
## then press SET as the new one swings through the middle.

const HOMES: Array[Vector3] = [Vector3(-0.075, 0.044, -0.02), Vector3(0.05, 0.044, 0.035)]
const SCREENS: Array[Vector3] = [Vector3(0.32, 0.024, -0.105), Vector3(0.425, 0.024, -0.105)]
const REACH := 0.034  ## how far a dot swings on the tester
const MIDDLE := 0.011  ## how close to the middle still counts

var worn := 0  ## which stick drifts: 0 left, 1 right
var sticks: Array = [null, null]
var centred: Array[bool] = [true, true]
var _dots: Array[Node3D] = []
var _time := 0.0
var _pull := Vector2.RIGHT


func setup(rng: RandomNumberGenerator, colour: Color) -> void:
	view_distance = 0.58
	cover_away = Vector3(-0.4, 0.0, -0.03)
	worn = rng.randi_range(0, 1)
	_pull = Vector2.from_angle(rng.randf() * TAU)
	DeviceModels.put(self, "pad_body", Vector3.ZERO, colour)
	for i in 2:
		var s := RepairPart.make(self, "slot", Vector3(0.056, 0.01, 0.056), Vector3(HOMES[i].x, 0.037, HOMES[i].z), i)
		DeviceModels.put(s, "pad_slot")
		_fit(_make(i == worn), i)
	# The tester, plugged in beside the controller.
	DeviceModels.put(bench_only, "pad_tester")
	for i in 2:
		_dots.append(Kit.cyl(bench_only, 0.0055, 0.0055, 0.0025, SCREENS[i], Color("ffd34d"), 12, 1.4))
	var button_ := RepairPart.make(bench_only, "set", Vector3(0.09, 0.03, 0.036), Vector3(0.3725, 0.026, -0.022))
	DeviceModels.put(button_, "pad_set")
	_stick_model(add_tray("stick", Vector3(0.36, 0, 0.115)), false)
	var lid := RepairPart.make(self, "cover", Vector3(0.3, 0.03, 0.18), Vector3(0, 0.066, 0.01))
	DeviceModels.put(lid, "pad_lid", Vector3.ZERO, colour)
	set_cover(lid)
	for x in [-0.115, 0.115]:
		add_screw(Vector3(x, 0.0725, 0.055))
	add_screw(Vector3(0.0, 0.0725, 0.01))


func _process(delta: float) -> void:
	if not bench_only.visible:
		return
	_time += delta
	for i in 2:
		var p := dot(i)
		_dots[i].position = SCREENS[i] + Vector3(p.x, 0.002, p.y)
		_dots[i].visible = sticks[i] != null


## Where a stick's dot is on the tester, measured from the middle.
func dot(i: int) -> Vector2:
	if sticks[i] == null:
		return Vector2.ZERO
	if sticks[i].data.worn:  # creeps off one way, over and over
		var t := fmod(_time * 0.45, 1.0)
		return _pull * REACH * smoothstep(0.0, 0.7, t) + Vector2(sin(_time * 9.0), cos(_time * 7.0)) * 0.0015
	if not centred[i]:  # swings back and forth through the middle
		return Vector2.from_angle(_time * 0.6) * REACH * sin(_time * 1.9)
	return Vector2(sin(_time * 5.0), cos(_time * 4.0)) * 0.0007


func hint() -> String:
	return "It is plugged into the tester, and nobody is touching the sticks. Watch the two dots for a moment."


func next_step() -> String:
	if parts_needed():
		return hint()
	return "Test it when you think it is right." if centred[0] and centred[1] else "The new stick still has to learn where the middle is."


func parts_needed() -> Dictionary:
	var n := 0
	for s in sticks:
		if s == null or s.data.worn:
			n += 1
	return {"stick": n} if n > 0 else {}


func find_problem() -> String:
	for i in 2:
		if sticks[i] == null:
			return "There is a hole where the %s stick should be." % ["left", "right"][i]
	for i in 2:
		if sticks[i].data.worn:
			return "Nobody is touching it, and the hero has walked into a wall. A stick still drifts."
	for i in 2:
		if not centred[i]:
			return "The new stick has no idea where the middle is. Set it on the tester."
	return ""


func look_spot() -> Vector3:
	for i in 2:
		if sticks[i] == null or sticks[i].data.worn:
			return HOMES[i]
	return SCREENS[0] if not centred[0] else SCREENS[1]


func set_repaired() -> void:
	super()
	for i in 2:
		if sticks[i] == null or sticks[i].data.worn:
			if sticks[i]:
				sticks[i].queue_free()
			_fit(_make(false), i)
	centred = [true, true]


## A healthy stick that was pulled out goes back in; a new one goes back to the tray.
func drop_held() -> void:
	if held and held.data.item == "":
		var s := held
		held = null
		s.collision_layer = 4
		_fit(s, s.data.home)
		return
	super()


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "slot" and sticks[part.index] == null:
			var i := part.index
			var fresh: bool = held.data.item != ""
			var s := place_held(HOMES[i])
			s.index = i
			sticks[i] = s
			if fresh:
				centred[i] = false
				tell("It clicks in. Now press SET when its dot crosses the ring in the middle.")
		elif part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		return
	if part == null:
		return
	match part.kind:
		"stick":
			var s: RepairPart = sticks[part.index]
			sticks[part.index] = null
			if s.data.worn:
				bin(s)
				tell("Worn smooth. Fit a new one from the tray.")
			else:
				s.data.home = part.index
				if s.data.item != "":  # a new one goes back to stock if you let go of it
					centred[part.index] = true
				hold(s, point)
		"slot":
			tell("Take a new stick from the tray to fill that.")
		"tray":
			if sticks[0] and sticks[1]:
				tell("Both sticks are in. Pull out the one that wanders first.")
			elif Shop.take("stick"):
				var s := _make(false)
				s.data.item = "stick"
				grab_from_tray(part, s, 0.0, point)
			else:
				tell("No sticks left. Order one at the computer.", "bad")
		"set":
			_set_middle(part)


func _set_middle(button_: RepairPart) -> void:
	Sfx.play("click")
	var t := create_tween()
	t.tween_property(button_, "position:y", 0.021, 0.05)
	t.tween_property(button_, "position:y", 0.026, 0.1)
	for i in 2:
		if sticks[i] and not sticks[i].data.worn and not centred[i]:
			if dot(i).length() <= MIDDLE:
				centred[i] = true
				Sfx.play("good")
				tell("Dead center. It stays exactly where you leave it.", "good")
			else:
				Sfx.play("bad")
				tell("Too early or too late. Wait for the dot to cross the ring in the middle.", "bad")
			return
	tell("There is nothing to set until a new stick is in." if parts_needed() else "Both sticks are set already.")


func _fit(s: RepairPart, i: int) -> void:
	s.position = HOMES[i]
	s.index = i
	sticks[i] = s


func _make(is_worn: bool) -> RepairPart:
	var s := RepairPart.make(self, "stick", Vector3(0.052, 0.05, 0.052), Vector3.ZERO)
	s.data = {"worn": is_worn, "item": "", "turn": 0.0, "home": 0}
	_stick_model(s, is_worn)
	return s


func _stick_model(n: Node, is_worn: bool) -> void:
	DeviceModels.put(n, "pad_stick_worn" if is_worn else "pad_stick")  # the only outward signs are a bit of dust and a lean
