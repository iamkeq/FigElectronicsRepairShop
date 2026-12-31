class_name RecordDevice extends RepairDevice
## An old record player. Fit a new needle, slide the weight until the arm balances, then set the
## speed until the song sounds right and the dots around the edge stand still.

const PLATTER := Vector3(-0.055, 0.0575, -0.005)
const PIVOT := Vector3(0.115, 0.084, -0.075)
const HEAD := Vector3(-0.036, -0.014, 0.16)  ## where the needle goes, from the pivot
const GAUGE := Vector3(0.35, 0.0, -0.1)
const SPEED := Vector3(0.165, 0.058, 0.075)
const PLAYING := -0.35  ## how far the arm swings over the record
const BALANCED := 0.06
const IN_TUNE := 0.05

var arm := Node3D.new()
var needle: RepairPart
var weight: RepairPart
var grip: RepairPart
var balance := 0.0  ## where the weight is, from 0 to 1
var balance_at := 0.5
var speed := 0.0
var speed_at := 0.5
var dragging := ""
var music := AudioStreamPlayer.new()
var _last := 0.0
var _platter: Node3D
var _dots: Node3D
var _pointer: Node3D


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.64
	stage = Stage.OPEN
	DeviceModels.put(self, "deck_body")
	_platter = DeviceModels.put(self, "deck_platter", PLATTER)
	_dots = DeviceModels.put(self, "deck_dots", PLATTER)
	arm.position = PIVOT
	add_child(arm)
	DeviceModels.put(arm, "deck_arm")
	RepairPart.make(arm, "head", Vector3(0.05, 0.03, 0.06), HEAD + Vector3(0, 0.004, -0.01))
	needle = _needle(true)
	needle.reparent(arm, false)
	needle.position = HEAD
	weight = RepairPart.make(arm, "weight", Vector3(0.05, 0.05, 0.04), Vector3.ZERO)
	DeviceModels.put(weight, "deck_weight")
	grip = RepairPart.make(self, "speed", Vector3(0.036, 0.026, 0.03), SPEED)
	DeviceModels.put(grip, "deck_grip")
	DeviceModels.put(bench_only, "deck_gauge", GAUGE)
	_pointer = DeviceModels.put(bench_only, "deck_pointer", GAUGE + Vector3(0, 0.0275, 0.03))
	DeviceModels.put(add_tray("needle", Vector3(0.35, 0, 0.1)), "deck_needle", Vector3(0, 0.006, 0)).scale = Vector3.ONE * 2.6
	balance_at = rng.randf_range(0.25, 0.75)
	balance = 0.0 if balance_at > 0.5 else 1.0
	speed_at = rng.randf_range(0.25, 0.75)
	speed = 0.0 if speed_at > 0.5 else 1.0
	add_child(music)
	_show()


func balanced() -> bool:
	return absf(balance - balance_at) <= BALANCED


func in_tune() -> bool:
	return absf(speed - speed_at) <= IN_TUNE


func ready_to_play() -> bool:
	return needle != null and not needle.data.bad and balanced()


## 1 is the right speed. Close enough counts as perfect.
func pace() -> float:
	return 1.0 if in_tune() else maxf(0.3, 1.0 + (speed - speed_at) * 1.1)


func _show() -> void:
	weight.position = Vector3(0, 0, lerpf(-0.028, -0.064, balance))
	grip.position = SPEED + Vector3(0, 0, lerpf(0.04, -0.04, speed))
	_pointer.rotation.y = 0.0 if balanced() else clampf((balance_at - balance) * 1.25, -0.8, 0.8)
	arm.rotation.x = 0.0 if balanced() else clampf((balance_at - balance) * 0.1, -0.05, 0.05)


func _process(delta: float) -> void:
	if not bench_only.visible or stage == Stage.CLOSED:
		return
	_platter.rotation.y -= delta * 3.4 * pace()
	_dots.rotation.y -= delta * (pace() - 1.0) * 1.6
	if music.playing:
		music.pitch_scale = pace()


## The arm moves over the record as soon as everything on it is right, and off again when it is not.
func _swing() -> void:
	var play := ready_to_play() and dragging != "weight"
	if play and not music.playing and is_inside_tree():
		music.stream = Sfx.song()
		music.pitch_scale = pace()
		music.play()
		tell("It plays! But %s Slide the speed until the song sounds right and the white dots stand still." % ("the singer sounds like a mouse." if pace() > 1.0 else "the singer sounds half asleep."), "info")
	elif not play:
		music.stop()
	create_tween().tween_property(arm, "rotation:y", PLAYING if play else 0.0, 0.35)


func hint() -> String:
	return "The needle is bent flat. Pull it off and fit a new one from the tray, then slide the weight on the back of the arm until it balances."


func next_step() -> String:
	if needle == null or needle.data.bad:
		return "It needs a good needle at the end of the arm."
	if not balanced():
		return "Drag the weight on the back of the arm until the gauge points at the green."
	if not in_tune():
		return "Drag the yellow speed slider until the white dots around the record stand still."
	return "Test it when you think it is right."


func find_problem() -> String:
	if needle == null:
		return "The arm waves politely over the record. There is no needle."
	if needle.data.bad:
		return "It sounds like a cat on a chalkboard. That needle is still bent."
	if not balanced():
		return "The needle digs a new song into the record. The arm is too heavy." if balance < balance_at else "The arm floats off like a balloon. It is too light."
	if not in_tune():
		return "The whole band sounds like chipmunks. It is too fast." if speed > speed_at else "The whole band sounds sleepy. It is too slow."
	return ""


func parts_needed() -> Dictionary:
	return {} if needle and not needle.data.bad else {"needle": 1}


func look_spot() -> Vector3:
	if needle == null or needle.data.bad:
		return arm.position + HEAD
	return PIVOT if not balanced() else SPEED


func set_repaired() -> void:
	super()
	if needle == null or needle.data.bad:
		if needle:
			needle.queue_free()
		needle = _needle(false)
		needle.reparent(arm, false)
		needle.position = HEAD
	balance = balance_at
	speed = speed_at
	_show()


func _close_up() -> void:
	super()
	get_tree().create_timer(1.3).timeout.connect(func() -> void:
		music.stop()
		arm.rotation.y = 0.0)


func drop_held() -> void:
	dragging = ""
	music.stop()
	arm.rotation.y = 0.0
	super()


func on_move(point: Vector3) -> void:
	if dragging == "":
		super(point)
		return
	var by := (_last - point.z) / 0.13
	_last = point.z
	if dragging == "weight":
		balance = clampf(balance + by, 0.0, 1.0)
	else:
		speed = clampf(speed + by, 0.0, 1.0)
	_show()


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if dragging == "":
		return
	var was := dragging
	dragging = ""
	_swing()
	if was == "speed" and ready_to_play() and in_tune():
		Sfx.play("good")
		tell("There it is. That is how it is meant to sound.", "good")


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind == "head" and needle == null:
			needle = place_held(HEAD)
			needle.reparent(arm, false)
			tell("Sharp and straight. Now balance the arm with the weight at its back.", "good")
			_swing()
		return
	if part == null:
		return
	match part.kind:
		"needle", "head":
			if needle == null:
				tell("The needle goes here.")
				return
			var p := needle
			needle = null
			if p.data.bad:
				bin(p)
				tell("Bent like a paper clip. The tray has new ones.")
			else:
				p.reparent(self, false)
				hold(p, point)
			_swing()
		"weight", "speed":
			if part.kind == "weight" and music.playing:
				arm.rotation.y = 0.0
			dragging = part.kind
			_last = point.z
			music.stop() if part.kind == "weight" else null
			Sfx.play("click")
		"tray":
			if needle:
				tell("Pull the bent needle off the arm first.")
			elif Shop.take("needle"):
				grab_from_tray(part, _needle(false), 0.0, point)
			else:
				tell("No record needles left. Order one at the computer.", "bad")


func _needle(bad: bool) -> RepairPart:
	var p := RepairPart.make(self, "needle", Vector3(0.03, 0.02, 0.034), Vector3.ZERO)
	p.data = {"bad": bad, "item": "needle", "turn": 0.0}
	DeviceModels.put(p, "deck_needle_bad" if bad else "deck_needle").rotation.y = -0.45
	return p
