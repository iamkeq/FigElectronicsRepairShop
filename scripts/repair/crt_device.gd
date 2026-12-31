class_name CrtDevice extends RepairDevice
## An old box television. Turn three knobs, by dragging around them, until the picture stands still
## and its red and blue sit exactly on top of the green. Take the magnet off the glass too.

const NAMES := ["HOLD", "RED", "BLUE"]
const KNOBS := [Vector3(0.16, 0.043, -0.088), Vector3(0.16, 0.043, -0.016), Vector3(0.16, 0.043, 0.056)]
const LIMIT := 150.0  ## how far a knob turns either way, in degrees
const CLOSE_ENOUGH := 7.0
const DRIFT := 0.006  ## how far the colors slide apart for each degree
const TUBE := Vector3(-0.048, 0.053, -0.008)
const MAGNET := Vector3(0.028, 0.068, -0.062)

var knobs: Array[RepairPart] = []
var value: Array[float] = [0.0, 0.0, 0.0]
var target: Array[float] = [0.0, 0.0, 0.0]
var magnet: RepairPart
var turning := -1
var _last := 0.0
var _turned := 0.0
var _tick := 0.0
var _roll := 0.0
var _picture := ShaderMaterial.new()
var _front: MeshInstance3D  ## the same picture on the front of the set, once it works


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.72
	cover_away = Vector3(-0.56, 0.0, 0.03)
	DeviceModels.put(self, "crt_body")
	_picture.shader = preload("res://scripts/repair/crt.gdshader")
	_glass(self, TUBE)
	for i in 3:
		target[i] = rng.randf_range(45.0, 125.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		var k := RepairPart.make(self, "knob", Vector3(0.058, 0.034, 0.058), KNOBS[i], i)
		DeviceModels.put(k, "crt_knob_" + NAMES[i].to_lower())
		knobs.append(k)
	magnet = RepairPart.make(self, "magnet", Vector3(0.055, 0.025, 0.055), MAGNET)
	DeviceModels.put(magnet, "crt_magnet").rotation.y = 0.6
	var lid := RepairPart.make(self, "cover", Vector3(0.44, 0.03, 0.34), Vector3(0, 0.095, 0))
	DeviceModels.put(lid, "crt_lid")
	_front = _glass(lid, Vector3(TUBE.x, 0.0145, TUBE.z))
	_front.scale = Vector3(0.975, 1.0, 0.975)
	_front.visible = false
	set_cover(lid)
	for x in [-0.2, 0.2]:
		for z in [-0.152, 0.152]:
			add_screw(Vector3(x, 0.109, z))
	_show_picture()


func _glass(parent: Node, at: Vector3) -> MeshInstance3D:
	var g := DeviceModels.put(parent, "crt_glass", at)
	g.material_override = _picture
	return g


func _process(delta: float) -> void:
	if is_right(0):
		_roll = lerpf(_roll, roundf(_roll), minf(1.0, delta * 6.0))
	else:
		_roll = wrapf(_roll + (value[0] - target[0]) * 0.007 * delta, -0.5, 0.5)
	_picture.set_shader_parameter("roll", _roll)


## How far off a knob is, in degrees. Close enough counts as perfect.
func off(i: int) -> float:
	var d := value[i] - target[i]
	return 0.0 if absf(d) <= CLOSE_ENOUGH else d


func is_right(i: int) -> bool:
	return off(i) == 0.0


func _show_picture() -> void:
	_picture.set_shader_parameter("red", Vector2(off(1) * DRIFT * 0.33, 0.0))
	_picture.set_shader_parameter("blue", Vector2(0.0, off(2) * DRIFT * 0.33))
	_picture.set_shader_parameter("magnet", 1.0 if magnet else 0.0)
	_picture.set_shader_parameter("scenery", 1.0 if stage == Stage.DONE else 0.0)
	_front.visible = stage == Stage.DONE


func hint() -> String:
	return "Hold the mouse button on a knob and drag around it. White stops the rolling. Red and blue slide their own lines onto the green ones."


func next_step() -> String:
	if magnet:
		return "That purple stain is not on the tape. Is something sitting on the glass?"
	if not is_right(0):
		return "The picture is still rolling."
	if not is_right(1) or not is_right(2):
		return "There are still colored ghosts beside the white lines."
	return "Test it when you think it is right."


func find_problem() -> String:
	if magnet:
		return "Everyone on the news has a purple head. Something is pulling at the picture."
	if not is_right(0):
		return "The picture keeps rolling, and now you feel seasick."
	if not is_right(1):
		return "There is a red ghost beside everything. It looks angry."
	if not is_right(2):
		return "There is a blue ghost under everything. It looks sad."
	return ""


func look_spot() -> Vector3:
	if magnet:
		return MAGNET
	for i in 3:
		if not is_right(i):
			return KNOBS[i]
	return Vector3.INF


func set_repaired() -> void:
	super()
	if magnet:
		magnet.queue_free()
		magnet = null
	for i in 3:
		value[i] = target[i]
		knobs[i].rotation.y = -deg_to_rad(value[i])
	_roll = 0.0
	_show_picture()


func _close_up() -> void:
	super()
	_show_picture()


func drop_held() -> void:
	turning = -1
	super()


func _angle(point: Vector3) -> float:
	var v: Vector3 = point - KNOBS[turning]
	return rad_to_deg(atan2(v.z, v.x))  # clockwise as you look down on it


func on_move(point: Vector3) -> void:
	if turning < 0:
		return
	var a := _angle(point)
	var step := wrapf(a - _last, -180.0, 180.0)
	_last = a
	var was := value[turning]
	value[turning] = clampf(was + step, -LIMIT, LIMIT)
	knobs[turning].rotation.y = -deg_to_rad(value[turning])
	_turned += absf(step)
	_tick += absf(value[turning] - was)
	if _tick > 20.0:
		_tick = 0.0
		Sfx.play("click")
	_show_picture()


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if turning < 0:
		return
	var i := turning
	turning = -1
	if _turned < 2.0:
		tell("Keep the button down and drag around the knob to turn it.")
	elif is_right(i):
		tell(["The picture stands still.", "The red lines up.", "The blue lines up."][i], "good")


func _on_press(part: RepairPart, point: Vector3) -> void:
	if part == null:
		return
	match part.kind:
		"knob":
			turning = part.index
			_last = _angle(point)
			_turned = 0.0
		"magnet":
			bin(magnet)
			magnet = null
			_show_picture()
			tell("A fridge magnet. Magnets and old televisions do not get along.", "good")
