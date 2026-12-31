class_name CameraDevice extends RepairDevice
## A dropped camera. Stack its four lenses with the widest at the bottom, replace the cracked one,
## then slide the focus until the picture on the test screen is sharp.

const BARREL := Vector3(0.01, 0.0718, 0.012)
const WIDTH := [0.0545, 0.0445, 0.0345, 0.0245]
const STEP := 0.0088
const SPOTS := [Vector3(-0.27, 0.0045, -0.095), Vector3(-0.27, 0.0045, 0.03), Vector3(-0.39, 0.0045, -0.095), Vector3(-0.39, 0.0045, 0.03)]
const SCREEN := Vector3(0.3, 0.0, -0.13)
const SLIDER := Vector3(0.3, 0.0, -0.02)
const REACH := 0.08  ## how far the slider goes either way
const SHARP := 0.045  ## close enough, where 1 is the whole slider

var lenses: Array[RepairPart] = []  ## the ones on the bench or in the camera; the index is the size, widest first
var stack: Array[RepairPart] = []  ## in the barrel, the lowest first
var grip: RepairPart
var focus := 0.0
var target := 0.0
var sliding := false
var _cracked := 0
var _from := 0.0
var _picture := ShaderMaterial.new()


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.62
	stage = Stage.OPEN
	DeviceModels.put(self, "cam_body")
	RepairPart.make(self, "barrel", Vector3(0.13, 0.012, 0.13), BARREL - Vector3(0, 0.006, 0))
	_cracked = rng.randi_range(0, 3)
	var spots := range(4)
	for i in 4:
		var l := _lens(i, i == _cracked)
		l.data.spot = spots.pop_at(rng.randi_range(0, spots.size() - 1))
		l.position = SPOTS[l.data.spot]
		lenses.append(l)
	target = rng.randf_range(0.15, 0.85)
	focus = 0.0 if target > 0.5 else 1.0
	DeviceModels.put(bench_only, "cam_monitor", SCREEN)
	var glass := PlaneMesh.new()
	glass.size = Vector2(0.18, 0.13)
	_picture.shader = preload("res://scripts/repair/focus.gdshader")
	Kit.add(bench_only, glass, SCREEN + Vector3(0, 0.0139, 0), _picture)
	DeviceModels.put(bench_only, "cam_slider", SLIDER)
	grip = RepairPart.make(bench_only, "grip", Vector3(0.034, 0.024, 0.044), SLIDER + Vector3(0, 0.014, 0))
	DeviceModels.put(grip, "cam_grip")
	DeviceModels.put(add_tray("lens", Vector3(0.3, 0, 0.115)), "cam_lens_1", Vector3(0, 0.002, 0))
	_show()


func _lens(size: int, bad: bool) -> RepairPart:
	var p := RepairPart.make(self, "lens", Vector3(WIDTH[size] * 1.9, 0.009, WIDTH[size] * 1.9), Vector3.ZERO, size)
	p.data = {"bad": bad, "item": "", "turn": 0.0, "spot": 0}
	DeviceModels.put(p, "cam_lens_%d" % size)
	if bad:
		DeviceModels.put(p, "cam_crack", Vector3(0, 0.002, 0)).scale = Vector3(WIDTH[size] / 0.03, 1.0, WIDTH[size] / 0.03)
	return p


func _stack_problem() -> String:
	if stack.size() < 4:
		return "Everything is a gray smear. %s." % ("There is no lens in it" if stack.is_empty() else "It needs all four lenses")
	for i in 4:
		if stack[i].index != i:
			return "The picture is upside down in the middle. Those lenses are stacked in the wrong order."
	for l in stack:
		if l.data.bad:
			return "There is a spider web across every photo. One lens is cracked."
	return ""


func in_focus() -> bool:
	return absf(focus - target) <= SHARP


func _show() -> void:
	var good := _stack_problem() == ""
	_picture.set_shader_parameter("blur", (0.0 if in_focus() else 0.012 + 0.16 * absf(focus - target)) if good else 0.3)
	_picture.set_shader_parameter("light", 1.0 if good else 0.25 + 0.12 * stack.size())
	grip.position = SLIDER + Vector3(lerpf(-REACH, REACH, focus), 0.014, 0)


func hint() -> String:
	return "Stack the four lenses in the barrel, the widest at the bottom. One is cracked, so it needs new glass."


func next_step() -> String:
	if _stack_problem() != "":
		return "Widest first, narrowest last. Only the top lens can come back out."
	if not in_focus():
		return "Now drag the yellow slider until the picture on the little screen is sharp."
	return "Test it when you think it is right."


func find_problem() -> String:
	var p := _stack_problem()
	if p != "":
		return p
	return "" if in_focus() else "Is that a tree, or somebody's aunt? The picture is still blurry."


func parts_needed() -> Dictionary:
	return {"lens": 1} if lenses.size() < 4 or lenses.any(func(l: RepairPart) -> bool: return l.data.bad) else {}


func look_spot() -> Vector3:
	for l in lenses:
		if l.data.bad:
			return l.position
	return BARREL if _stack_problem() != "" else SLIDER


func set_repaired() -> void:
	super()
	for l in lenses:
		l.queue_free()
	lenses.clear()
	stack.clear()
	for i in 4:
		var l := _lens(i, false)
		lenses.append(l)
		stack.append(l)
		l.position = _place(i)
	focus = target
	_show()


func _place(level: int) -> Vector3:
	return BARREL + Vector3(0, 0.0045 + STEP * level, 0)


func drop_held() -> void:
	sliding = false
	if held and held.data.item == "":
		_lay_down()
	super()


func _lay_down() -> void:
	var p := held
	place_held(SPOTS[p.data.spot])


func on_move(point: Vector3) -> void:
	if sliding:
		focus = clampf(focus + (point.x - _from) / (REACH * 2.0), 0.0, 1.0)
		_from = point.x
		_show()
	else:
		super(point)


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if sliding:
		sliding = false
		if _stack_problem() == "" and in_focus():
			Sfx.play("good")
			tell("Sharp enough to count the figs.", "good")


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray" and held.data.item != "":
			lenses.erase(held)
			drop_held()
			Sfx.play("click")
		elif part and (part.kind == "barrel" or part in stack):
			var p := held
			p.data.item = ""
			stack.append(place_held(_place(stack.size())))
			_show()
			if _stack_problem() == "":
				tell("A perfect stack. Now drag the yellow slider until the picture is sharp.", "good")
			elif stack.size() > 1 and stack[-2].index > p.index:
				tell("It wobbles. That one is wider than the lens under it.")
		else:
			var spot := SPOTS.find_custom(func(s: Vector3) -> bool: return Vector2(s.x - point.x, s.z - point.z).length() < 0.07)
			if spot >= 0:
				if not lenses.any(func(l: RepairPart) -> bool: return l != held and l.data.spot == spot and not l in stack):
					held.data.spot = spot
				held.data.item = ""
				_lay_down()
		return
	if part == null:
		return
	match part.kind:
		"lens":
			if part in stack:
				if part != stack[-1]:
					tell("Only the top lens comes out.")
					return
				stack.pop_back()
				_show()
			if part.data.bad:
				lenses.erase(part)
				bin(part)
				tell("Into the bin with that one. The tray has new glass in the same size.")
			else:
				hold(part, point)
		"barrel":
			tell("The lenses go in here, the widest first.")
		"grip":
			sliding = true
			_from = point.x
			Sfx.play("click")
			if _stack_problem() != "":
				tell("There is nothing to focus until all four lenses are in.")
		"tray":
			if lenses.size() == 4:
				tell("Throw the cracked lens away first. It has a spider web in it.")
			elif Shop.take("lens"):
				var l := _lens(_cracked, false)
				var used := lenses.map(func(o: RepairPart) -> int: return o.data.spot)
				l.data.spot = range(4).filter(func(s: int) -> bool: return not s in used)[0]
				lenses.append(l)
				grab_from_tray(part, l, 0.0, point)
			else:
				tell("No camera lenses left. Order one at the computer.", "bad")
