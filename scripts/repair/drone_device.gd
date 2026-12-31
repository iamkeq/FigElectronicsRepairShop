class_name DroneDevice extends RepairDevice
## A crashed drone. Give every motor the propeller that turns its way, then slide the battery in and
## keep the drone steady by pressing down on whichever arm floats up.

const MOTORS := [Vector3(-0.155, 0.0, -0.115), Vector3(0.155, 0.0, -0.115), Vector3(-0.155, 0.0, 0.115), Vector3(0.155, 0.0, 0.115)]
const WAYS := ["cw", "ccw", "ccw", "cw"]  ## the way each motor turns
const PROP_Y := 0.058
const LEVEL := Vector3(0.36, 0.0, -0.1)
const PACK := Vector3(-0.31, 0.0115, 0.05)
const REST := Vector3(-0.31, 0.012, -0.08)  ## where a spare propeller can lie
const STEADY := 0.36  ## how far off level still counts as steady
const HOLD_FOR := 2.0  ## seconds
const PUSH := 0.85
const FLOAT := 0.3

var props: Array = [null, null, null, null]
var spare: RepairPart  ## lying at REST
var pack: RepairPart
var flying := false
var level := false
var tilt := Vector2.ZERO  ## which way it leans; 1 long is as far as it goes
var calm := 0.0
var pressing := -1
var _drift := Vector2.ZERO
var _until := 0.0
var _craft := Node3D.new()
var _bubble: Node3D
var _spots: Array[RepairPart] = []


func setup(rng: RandomNumberGenerator, colour: Color) -> void:
	view_distance = 0.62
	stage = Stage.OPEN
	add_child(_craft)
	DeviceModels.put(_craft, "drone_body", Vector3.ZERO, colour)
	# One is broken, and two others were put back on each other's motors.
	var broken := rng.randi_range(0, 3)
	var same: Array[int] = []
	var other: Array[int] = []
	for i in 4:
		if i != broken:
			(same if WAYS[i] == WAYS[broken] else other).append(i)
	var swap := [same[0], other[rng.randi_range(0, 1)]]
	for i in 4:
		_spots.append(RepairPart.make(_craft, "motor", Vector3(0.1, 0.046, 0.1), MOTORS[i] + Vector3(0, 0.025, 0), i))
		var way: String = WAYS[i]
		if i in swap:
			way = WAYS[swap[1] if i == swap[0] else swap[0]]
		var p := _prop(way, i == broken)
		p.reparent(_craft, false)
		p.position = MOTORS[i] + Vector3(0, PROP_Y, 0)
		p.rotation.y = rng.randf() * TAU
		props[i] = p
	pack = RepairPart.make(self, "pack", Vector3(0.07, 0.03, 0.08), PACK)
	DeviceModels.put(pack, "drone_battery")
	DeviceModels.put(bench_only, "drone_level", LEVEL)
	_bubble = DeviceModels.put(bench_only, "drone_bubble", LEVEL + Vector3(0, 0.0205, 0))
	var tray := add_tray("propeller", Vector3(0.36, 0, 0.1))
	DeviceModels.put(tray, "drone_prop_cw", Vector3(0, 0.0, 0.0)).rotation.y = 0.7


func _prop(way: String, bad := false, fresh := false) -> RepairPart:
	var p := RepairPart.make(self, "prop", Vector3(0.13, 0.018, 0.13), Vector3.ZERO)
	p.data = {"way": way, "bad": bad, "fresh": fresh, "item": "propeller" if fresh else "", "turn": 1.0 if fresh else 0.0}
	DeviceModels.put(p, "drone_prop_%s%s" % [way, "_bad" if bad else ""])
	return p


func fits(i: int) -> bool:
	return props[i] != null and not props[i].data.bad and props[i].data.way == WAYS[i]


func _props_problem() -> String:
	for i in 4:
		if props[i] == null:
			return "It hops in a circle and lies down. One motor has no propeller."
	for i in 4:
		if props[i].data.bad:
			return "It shakes like a wet dog. One propeller is still snapped."
	for i in 4:
		if not fits(i):
			return "It digs its nose into the mat. A propeller is blowing the wrong way."
	return ""


func hint() -> String:
	return "Match each propeller to the arrow under its motor: yellow tips turn clockwise, blue tips turn the other way. One is snapped."


func next_step() -> String:
	if _props_problem() != "":
		return "The arrows on the propellers and the arrows under the motors should agree."
	if not level:
		return "Click the battery to start it up, then press down on whichever arm floats up."
	return "Test it when you think it is right."


func find_problem() -> String:
	var p := _props_problem()
	if p != "":
		return p
	return "" if level else "It takes off sideways and heads for the door. It has not been leveled yet."


func parts_needed() -> Dictionary:
	return {"propeller": 1} if props.any(func(p) -> bool: return (p == null and not spare) or (p and p.data.bad)) else {}


func look_spot() -> Vector3:
	for i in 4:
		if not fits(i):
			return MOTORS[i]
	return Vector3.INF if level else PACK


func set_repaired() -> void:
	super()
	_land()
	level = true
	for i in 4:
		if not fits(i):
			if props[i]:
				props[i].queue_free()
			props[i] = _prop(WAYS[i], false)
			props[i].reparent(_craft, false)
			props[i].position = MOTORS[i] + Vector3(0, PROP_Y, 0)
	pack.position = Vector3(0, 0.055, -0.005)
	pack.collision_layer = 0


func turn_held() -> void:
	if held and held.data.get("fresh", false):
		held.data.way = "ccw" if held.data.way == "cw" else "cw"
		held.get_child(held.get_child_count() - 1).free()
		DeviceModels.put(held, "drone_prop_" + held.data.way)
		Sfx.play("click")
	elif held:
		tell("An old one only blows one way. The new ones can be flipped over.")


func drop_held() -> void:
	_land()
	if held and not held.data.get("fresh", false):
		_lay_down()
	super()


func aim(part: RepairPart, _point: Vector3) -> RepairPart:
	if part and part.kind == "prop" and flying:
		return _spots[part.get_meta("at")]
	return part


func on_release(_part: RepairPart, _point: Vector3) -> void:
	pressing = -1


func _fit(i: int) -> void:
	var p := held
	place_held(MOTORS[i] + Vector3(0, PROP_Y, 0))
	p.reparent(_craft, false)
	props[i] = p
	p.data.item = ""


func _lay_down() -> void:
	if spare == null:
		spare = place_held(REST)
		return
	for i in 4:
		if props[i] == null:
			_fit(i)
			return


func _on_press(part: RepairPart, point: Vector3) -> void:
	if part == null:
		if held and spare == null and point.x < -0.22:
			held.data.item = ""
			_lay_down()
		return
	if flying:
		if part.kind == "motor" or part.kind == "prop":
			pressing = part.index if part.kind == "motor" else props.find(part)
		return
	if held:
		if part.kind == "tray" and held.data.get("fresh", false):
			drop_held()
			Sfx.play("click")
		elif part.kind == "motor" and props[part.index] == null:
			_fit(part.index)
			if _props_problem() == "":
				tell("All four agree with their arrows.", "good")
		elif part.kind == "prop" and props.has(part):
			tell("There is already a propeller there. Take that one off first.")
		return
	match part.kind:
		"prop":
			var i := props.find(part)
			if i < 0:
				spare = null
				if part.data.fresh:
					part.data.item = "propeller"
				hold(part, point)
				return
			props[i] = null
			level = false
			if part.data.bad:
				bin(part)
				tell("Snapped clean off. Take a new one from the tray, and right click to flip it over.")
			else:
				part.reparent(self, false)
				if part.data.fresh:
					part.data.item = "propeller"
				hold(part, point)
		"motor":
			tell("This motor turns %s. Look at its arrow." % ("clockwise" if WAYS[part.index] == "cw" else "the other way, against the clock"))
		"tray":
			if spare:
				tell("There is a spare propeller lying on the left. Use that one first.")
			elif not props.has(null):
				tell("Every motor has a propeller. Take the bad one off first.")
			elif Shop.take("propeller"):
				grab_from_tray(part, _prop("cw", false, true), 1.0, point)
			else:
				tell("No propellers left. Order one at the computer.", "bad")
		"pack":
			_take_off()


func _take_off() -> void:
	if level:
		tell("It is level already. Test it.")
		return
	var p := _props_problem()
	if p != "":
		mistakes += 1
		Sfx.play("bad")
		tell(p, "bad")
		return
	flying = true
	calm = 0.0
	_until = 0.0
	tilt = Vector2.from_angle(randf() * TAU) * 0.6
	for i in 4:
		props[i].set_meta("at", i)
	create_tween().tween_property(pack, "position", Vector3(0, 0.055, -0.005), 0.2)
	pack.reparent(_craft, false)
	pack.collision_layer = 0
	Sfx.play("place")
	tell("It hovers! Hold the button on the arm that floats up to push it down. Keep the bubble inside the white ring.")


func _land() -> void:
	if not flying:
		return
	flying = false
	pressing = -1
	pack.reparent(self, false)
	if not level:
		pack.position = PACK
		pack.collision_layer = 4
	tilt = Vector2.ZERO
	_show_tilt()


func _process(delta: float) -> void:
	if not flying:
		return
	_until -= delta
	if _until <= 0.0:
		_until = randf_range(1.2, 2.2)
		_drift = Vector2.from_angle(randf() * TAU) * FLOAT
	var push := Vector2.ZERO
	if pressing >= 0:
		push = Vector2(MOTORS[pressing].x, MOTORS[pressing].z).normalized() * PUSH
	tilt += (_drift + push) * delta  # tilt points at the low side
	for i in 4:
		props[i].rotation.y += delta * (-26.0 if WAYS[i] == "cw" else 26.0)
	if tilt.length() >= 1.0:
		tilt *= 0.45
		mistakes += 1
		Sfx.play("bad")
		tell("Bump! It clipped the bench. Press on the high side, a little at a time.", "bad")
	calm = calm + delta if tilt.length() < STEADY else maxf(0.0, calm - delta)
	_show_tilt()
	if calm >= HOLD_FOR:
		level = true
		_land()
		pack.position = Vector3(0, 0.055, -0.005)
		Sfx.play("good")
		tell("Steady as a table. It remembers that now.", "good")


func _show_tilt() -> void:
	_craft.position.y = 0.035 if flying else 0.0
	_craft.rotation = Vector3(tilt.y * 0.2, 0, -tilt.x * 0.2)
	_bubble.position = LEVEL + Vector3(0, 0.0205, 0) - Vector3(tilt.x, 0, tilt.y) * 0.047
