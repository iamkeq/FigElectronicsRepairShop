class_name TvDevice extends RepairDevice
## Swap the bulging capacitors, then turn the tuning knobs until the test picture is straight.

const CAPS := [Vector3(-0.13, 0.05, -0.08), Vector3(-0.05, 0.05, -0.08), Vector3(0.03, 0.05, -0.08),
	Vector3(-0.13, 0.05, 0.0), Vector3(-0.05, 0.05, 0.0), Vector3(0.03, 0.05, 0.0)]
const STEPS := 6
const BARS := ["fff0cf", "f6c431", "59d6c4", "4cc26a", "e87fa8", "e8483f", "3f8ff0"]

var caps: Array = []
var knobs: Array[RepairPart] = []
var error: Array[int] = [0, 0]  ## clicks away from correct, for the two knobs
var _bars: Array[Node3D] = []


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.76
	cover_away = Vector3(-0.58, 0.0, 0.05)
	DeviceModels.put(self, "tv_body")
	var bad: Array[int] = [rng.randi_range(0, 2), rng.randi_range(3, 5)]
	for i in CAPS.size():
		var s := RepairPart.make(self, "slot", Vector3(0.06, 0.012, 0.06), Vector3(CAPS[i].x, 0.03, CAPS[i].z), i)
		DeviceModels.put(s, "tv_slot")
		caps.append(null)
		_seat(_make_cap(i in bad), i)
	for i in 2:
		error[i] = rng.randi_range(1, STEPS - 1)
		var k := RepairPart.make(self, "knob", Vector3(0.07, 0.04, 0.06), Vector3(-0.09 + i * 0.13, 0.045, 0.085), i)
		knobs.append(k)
		DeviceModels.put(k, "tv_knob")
		Kit.label(self, ["LEAN", "ROLL"][i], Vector3(-0.0285 + i * 0.13, 0.029, 0.085), 0.0185, Color("ffffff"), true)
	# A little test screen beside the TV shows what the picture looks like.
	DeviceModels.put(bench_only, "tv_tester")
	for i in BARS.size():
		var b := Kit.box(bench_only, Vector3(0.021, 0.002, 0.1), Vector3.ZERO, Color(BARS[i]), 0.0005, 0.5)
		_bars.append(b)
	_cap_model(add_tray("capacitor", Vector3(0.36, 0, 0.1)), false)
	var lid := RepairPart.make(self, "cover", Vector3(0.44, 0.03, 0.34), Vector3(0, 0.1, 0))
	DeviceModels.put(lid, "tv_lid")
	set_cover(lid)
	for x in [-0.19, 0.19]:
		for z in [-0.14, 0.14]:
			add_screw(Vector3(x, 0.114, z))
	_show_picture()


func hint() -> String:
	return "Bulging, leaky capacitors are bad: bin them and fit new ones. Click the knobs until the test picture is straight."


func parts_needed() -> Dictionary:
	var n := 0
	for c in caps:
		if c == null or c.data.bad:
			n += 1
	return {"capacitor": n} if n > 0 else {}


func find_problem() -> String:
	for c in caps:
		if c == null:
			return "No power at all. A capacitor is missing."
	for c in caps:
		if c.data.bad:
			return "Pop! Fizz! There is still a bulging capacitor in there."
	if error[0] != 0 or error[1] != 0:
		return "There is a picture, but it is all crooked. Watch the test screen and turn the knobs."
	return ""


func look_spot() -> Vector3:
	for i in caps.size():
		if caps[i] == null or caps[i].data.bad:
			return CAPS[i]
	return knobs[0].position if error[0] != 0 else knobs[1].position


func set_repaired() -> void:
	super()
	for i in caps.size():
		if caps[i] == null or caps[i].data.bad:
			if caps[i]:
				caps[i].queue_free()
			_seat(_make_cap(false), i)
	error = [0, 0]
	_show_picture()


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind == "slot" and caps[part.index] == null:
			var i := part.index
			var c := place_held(CAPS[i])
			c.index = i
			caps[i] = c
			_show_picture()
		return
	if part == null:
		return
	match part.kind:
		"cap":
			if part.data.bad:
				caps[part.index] = null
				bin(part)
				_show_picture()
			elif part.data.item != "" and part.data.fresh:
				caps[part.index] = null
				hold(part, point)
			else:
				tell("That one looks healthy: flat on top and dry.")
		"tray":
			if not Shop.take("capacitor"):
				tell("No capacitors left. Order more at the computer.", "bad")
				return
			var c := _make_cap(false)
			c.data.fresh = true
			grab_from_tray(part, c, 0.0, point)
		"knob":
			error[part.index] = (error[part.index] + 1) % STEPS
			part.rotation.y -= TAU / STEPS
			Sfx.play("click")
			_show_picture()


func _show_picture() -> void:
	var powered := caps.all(func(c) -> bool: return c != null and not c.data.bad)
	for i in _bars.size():
		var lean: float = [0, 1, 2, 3, -2, -1][error[0]] * 0.13
		var roll: float = [0, 1, 2, 3, -2, -1][error[1]] * 0.009
		_bars[i].visible = powered
		_bars[i].rotation.y = lean
		_bars[i].position = Vector3(0.37 + (i - 3) * 0.022, 0.0225, -0.12 + roll * (1 if i % 2 == 0 else -1))


func _seat(c: RepairPart, i: int) -> void:
	c.position = CAPS[i]
	c.index = i
	caps[i] = c


func _make_cap(bad: bool) -> RepairPart:
	var c := RepairPart.make(self, "cap", Vector3(0.05, 0.05, 0.05), Vector3.ZERO)
	c.data = {"bad": bad, "item": "capacitor", "turn": 0.0, "fresh": false}
	_cap_model(c, bad)
	return c


func _cap_model(n: Node, bad: bool) -> void:
	DeviceModels.put(n, "tv_cap_bad" if bad else "tv_cap")
