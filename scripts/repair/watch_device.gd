class_name WatchDevice extends RepairDevice
## A smartwatch with a swollen battery. Warm the glue with the heat gun, keeping the needle in the
## green, then ease the screen off and swap the battery.

const HOME := Vector3(0, 0.0375, 0)
const SPOT := Vector3(0, 0.0285, 0.008)
const GUN := Vector3(0.165, 0.004, 0.0)
const STATION := Vector3(0.31, 0.0, -0.1)
const SAFE := [0.5, 0.78]  ## where the green part of the dial begins and ends
const WARM_UP := 0.36  ## how much the needle climbs in a second
const COOL_DOWN := 0.24
const SOFTEN := 2.6  ## seconds in the green
const FULL_PULL := 0.09
const TUG := 17.0  ## how much each bit of pull strains the ribbon
const EASE := 1.25

var glass: RepairPart  ## the screen
var gun: RepairPart
var battery: RepairPart
var heat := 0.0
var soft := 0.0  ## the glue lets go at 1
var heating := false
var pulling := false
var off := false  ## the screen is out of the way
var strain := 0.0
var pulled := 0.0
var _last := 0.0
var _said := 0
var _needle: Node3D
var _glow: Node3D
var _glue: Array[Node3D] = []


func setup(colour: Color) -> void:
	view_distance = 0.62
	stage = Stage.OPEN
	cover_away = Vector3(-0.25, 0.004, 0.0)
	DeviceModels.put(self, "watch_body", Vector3.ZERO, colour)
	var slot := RepairPart.make(self, "slot", Vector3(0.1, 0.008, 0.078), Vector3(SPOT.x, 0.0225, SPOT.z))
	DeviceModels.put(slot, "watch_slot")
	battery = _make(true)
	battery.position = SPOT
	for soft_glue in 2:
		_glue.append(DeviceModels.put(self, "watch_glue_soft" if soft_glue else "watch_glue", Vector3(0, 0.0365, 0)))
	glass = RepairPart.make(self, "glass", Vector3(0.135, 0.014, 0.16), HOME)
	DeviceModels.put(glass, "watch_screen")
	set_cover(glass)
	glass.position.y += 0.007  # pushed up by the battery
	glass.rotation = Vector3(0.045, 0, 0.02)
	DeviceModels.put(bench_only, "heat_station", STATION)
	_needle = DeviceModels.put(bench_only, "heat_needle", STATION + Vector3(0, 0.0285, -0.004))
	gun = RepairPart.make(bench_only, "gun", Vector3(0.13, 0.05, 0.12), GUN + Vector3(0, 0.024, 0.03))
	DeviceModels.put(gun, "heat_gun", Vector3(0, -0.024, -0.03))
	_glow = DeviceModels.put(gun, "heat_glow", Vector3(-0.068, 0.0, -0.03))
	_glow.rotation.z = PI / 2
	_battery_model(add_tray("watch_battery", Vector3(0.36, 0, 0.115)), false)
	_show_heat()


func _process(delta: float) -> void:
	strain = maxf(0.0, strain - EASE * delta)
	if heat == 0.0 and not heating:
		return
	heat = clampf(heat + (WARM_UP if heating else -COOL_DOWN) * delta, 0.0, 1.0)
	if heat >= SAFE[0] and heat <= SAFE[1] and soft < 1.0 and not off:
		soft += delta / SOFTEN
		if soft >= 1.0:
			Sfx.play("good")
			tell("The glue has gone soft. Let go of the heat gun, then drag the screen to the left, slowly.", "good")
		elif soft > 0.5 and _said < 1:
			_said = 1
			tell("The glue is starting to give. Keep the needle in the green.")
	if heat >= 1.0:
		heating = false
		mistakes += 1
		Sfx.play("bad")
		tell("Too hot! The battery hisses, and the owner's tip shrinks. Let the needle fall back to green.", "bad")
	_show_heat()


func _show_heat() -> void:
	_needle.rotation.y = deg_to_rad(210.0 - 240.0 * heat)
	_glow.visible = heating
	_glue[0].visible = soft < 1.0
	_glue[1].visible = soft >= 1.0


func hint() -> String:
	return "The battery has swollen and pushed the screen up. Hold the mouse button on the heat gun, and keep the needle in the green to soften the glue."


func next_step() -> String:
	if not off:
		return "The glue is soft. Drag the screen to the left, slowly." if soft >= 1.0 else "Hold the button on the heat gun, and let go before the needle leaves the green."
	if battery == null:
		return "It needs a new battery from the tray."
	return "That swollen battery has to go." if battery.data.old else "Test it when you think it is right."


func parts_needed() -> Dictionary:
	return {} if battery and not battery.data.old else {"watch_battery": 1}


func find_problem() -> String:
	if battery == null:
		return "It has never been so quiet. There is no battery in it."
	if battery.data.old:
		return "It is ticking. It should not tick. That battery is still swollen."
	return ""


func look_spot() -> Vector3:
	return GUN if soft < 1.0 and not off else SPOT


func set_repaired() -> void:
	super()
	if battery and battery.data.old:
		battery.queue_free()
		battery = null
	if battery == null:
		battery = _make(false)
		battery.position = SPOT
	heat = 0.0
	heating = false
	pulling = false
	glass.transform = _cover_home
	_show_heat()
	for g in _glue:
		g.visible = false


func _close_up() -> void:
	heating = false
	for g in _glue:
		g.visible = false
	super()


func drop_held() -> void:
	heating = false
	if pulling:
		_let_go()
	super()


func on_move(point: Vector3) -> void:
	if not pulling:
		super(point)
		return
	var step := _last - point.x
	_last = point.x
	if step <= 0.0:
		return
	pulled += step
	strain += step * TUG
	glass.position = HOME + Vector3(-pulled * 0.6, 0.007 + pulled * 0.32, 0)
	glass.rotation = Vector3(0, 0, -pulled * 3.2)
	if strain >= 1.0:
		mistakes += 1
		strain = 0.0
		Sfx.play("bad")
		tell("Crack! Too fast. A corner has chipped, and there goes some of the tip.", "bad")
		_let_go()
	elif pulled >= FULL_PULL:
		pulling = false
		off = true
		glass.collision_layer = 0
		Sfx.play("place")
		var t := create_tween()
		t.tween_property(glass, "position", cover_away + Vector3(0, 0.08, 0), 0.18)
		t.parallel().tween_property(glass, "rotation", Vector3.ZERO, 0.18)
		t.tween_property(glass, "position", cover_away, 0.15)
		tell("Off in one piece. Now the battery: that swollen one has to go.", "good")
	elif strain > 0.55 and _said < 2:
		_said = 2
		tell("Slower... the glass is creaking.", "bad")


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if heating:
		heating = false
		_show_heat()
	if pulling:
		tell("It is lifting. Grab it again and keep going gently.")
		pulling = false


## The screen settles back where it was.
func _let_go() -> void:
	pulling = false
	pulled = 0.0
	var t := create_tween()
	t.tween_property(glass, "position", HOME + Vector3(0, 0.007, 0), 0.2)
	t.parallel().tween_property(glass, "rotation", Vector3(0.045, 0, 0.02), 0.2)


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind == "slot" and battery == null:
			battery = place_held(SPOT)
			tell("Flat as a pancake, just as it should be.", "good")
		return
	if part == null:
		return
	match part.kind:
		"gun":
			if off:
				tell("The screen is already off. No more heat needed.")
			else:
				heating = true
				_show_heat()
				Sfx.play("click")
		"glass":
			if soft < 1.0:
				tell("The glue is still holding it down. Warm it with the heat gun first.")
			else:
				pulling = true
				_said = 1
				_last = point.x
				Sfx.play("click")
		"pack":
			var p := battery
			battery = null
			if p.data.old:
				bin(p)
				tell("Gone, very carefully. Fit a new one from the tray.")
			else:
				hold(p, point)
		"slot":
			tell("The battery goes here.")
		"tray":
			if not off:
				tell("The screen has to come off first.")
			elif battery:
				tell("Take the swollen battery out first.")
			elif Shop.take("watch_battery"):
				grab_from_tray(part, _make(false), 0.0, point)
			else:
				tell("No watch batteries left. Order one at the computer.", "bad")


func _make(old: bool) -> RepairPart:
	var p := RepairPart.make(self, "pack", Vector3(0.092, 0.016, 0.07), Vector3.ZERO)
	p.data = {"old": old, "item": "watch_battery", "turn": 0.0}
	_battery_model(p, old)
	return p


func _battery_model(n: Node, old: bool) -> void:
	DeviceModels.put(n, "watch_battery_bad" if old else "watch_battery")
