class_name CartridgeDevice extends RepairDevice
## A game cartridge that forgets its saves. Scrub the contacts until they shine, swap the flat save
## battery, and solder its two tabs: let go while the solder is bright.

const PINS := 10
const PIN_Z := 0.119
const BATTERY := Vector3(0.0425, 0.0205, -0.0625)
const TABS := [Vector3(0.014, 0.0205, -0.0625), Vector3(0.071, 0.0205, -0.0625)]
const BRIGHT := [0.9, 1.6]  ## let go between these many seconds
const SCRUB := 0.075  ## how far to rub each contact

var dirt: Array[float] = []
var pins: Array[RepairPart] = []
var battery: RepairPart
var joints: Array[String] = ["cold", "cold"]  ## "", "cold", "good" or "burnt"
var scrubbing := false
var heating := -1
var heat := 0.0
var _grime: Array[Node3D] = []
var _blobs: Array[Node3D] = []
var _spots: Array[RepairPart] = []
var _iron: Node3D
var _swab: Node3D
var _last := Vector3.ZERO
var _noise := 0.0


func setup(colour: Color) -> void:
	view_distance = 0.62
	cover_away = Vector3(-0.36, 0.009, 0.0)
	DeviceModels.put(self, "cart_body", Vector3.ZERO, colour)
	for i in PINS:
		var p := RepairPart.make(self, "pin", Vector3(0.0185, 0.01, 0.05), Vector3((i - (PINS - 1) / 2.0) * 0.0185, 0.0165, PIN_Z), i)
		DeviceModels.put(p, "cart_pin")
		_grime.append(DeviceModels.put(p, "cart_grime", Vector3(0, 0.0016, 0)))
		_grime[i].rotation.y = PI * (i % 2)
		pins.append(p)
		dirt.append(1.0)
	RepairPart.make(self, "slot", Vector3(0.075, 0.004, 0.066), BATTERY - Vector3(0, 0.003, 0))
	battery = _battery(true)
	battery.position = BATTERY
	for i in 2:
		DeviceModels.put(self, "cart_tab", TABS[i] - Vector3(0, 0.003, 0))
		_spots.append(RepairPart.make(self, "tab", Vector3(0.018, 0.014, 0.024), TABS[i] + Vector3((i * 2 - 1) * 0.006, 0.004, 0), i))
		_blobs.append(null)
		_blob(i, "good")
	joints = ["good", "good"]  # the old battery is held on well enough
	var lid := RepairPart.make(self, "cover", Vector3(0.27, 0.02, 0.29), Vector3(0, 0.031, 0))
	DeviceModels.put(lid, "cart_lid", Vector3.ZERO, colour)
	set_cover(lid)
	for x in [-0.115, 0.115]:
		for z in [-0.125, 0.125]:
			add_screw(Vector3(x, 0.047, z))
	_iron = DeviceModels.put(bench_only, "cart_iron")
	_swab = DeviceModels.put(bench_only, "cart_swab")
	_iron.visible = false
	_swab.visible = false
	DeviceModels.put(add_tray("save_battery", Vector3(0.3, 0, 0.05)), "cart_battery", Vector3(0, 0.0, 0))


func _battery(dead: bool) -> RepairPart:
	var p := RepairPart.make(self, "battery", Vector3(0.05, 0.01, 0.05), Vector3.ZERO)
	p.data = {"dead": dead, "item": "save_battery", "turn": 0.0}
	DeviceModels.put(p, "cart_battery_dead" if dead else "cart_battery")
	return p


func _blob(i: int, look: String) -> void:
	if _blobs[i]:
		_blobs[i].queue_free()
		_blobs[i] = null
	if look != "":
		_blobs[i] = DeviceModels.put(self, "cart_solder_" + look, TABS[i] + Vector3(0, 0.0005, 0))


func dirty() -> int:
	return dirt.filter(func(d: float) -> bool: return d > 0.0).size()


func hint() -> String:
	return "The gold contacts are filthy. Hold the button and scrub them until they shine. The save battery is flat, too."


func next_step() -> String:
	if dirty() > 0:
		return "%d contacts are still dirty." % dirty() if dirty() > 1 else "One contact is still dirty."
	if battery == null:
		return "It needs a new save battery from the tray."
	if battery.data.dead:
		return "Pull off the flat save battery."
	for j in joints:
		if j != "good":
			return "Hold the button on a battery tab to melt the solder, and let go while it is bright."
	return "Test it when you think it is right."


func find_problem() -> String:
	if dirty() > 0:
		return "The screen shows a wall of nonsense letters. Some contacts are still dirty."
	if battery == null:
		return "It starts, but it cannot remember a thing. There is no save battery."
	if battery.data.dead:
		return "It starts, and then it asks for your name. Again. The save battery is flat."
	for j in joints:
		if j != "good":
			return "The save vanishes when you sneeze. The battery is not soldered on properly."
	return ""


func parts_needed() -> Dictionary:
	return {} if battery and not battery.data.dead else {"save_battery": 1}


func look_spot() -> Vector3:
	for i in PINS:
		if dirt[i] > 0.0:
			return pins[i].position
	return BATTERY


func set_repaired() -> void:
	super()
	for i in PINS:
		dirt[i] = 0.0
		_grime[i].visible = false
	if battery == null or battery.data.dead:
		if battery:
			battery.queue_free()
		battery = _battery(false)
		battery.position = BATTERY
	for i in 2:
		joints[i] = "good"
		_blob(i, "good")


func drop_held() -> void:
	_let_go()
	super()


func _let_go() -> void:
	scrubbing = false
	heating = -1
	_iron.visible = false
	_swab.visible = false


func aim(part: RepairPart, _point: Vector3) -> RepairPart:
	return null if scrubbing else part


func on_move(point: Vector3) -> void:
	if not scrubbing:
		super(point)
		return
	var at := under_mouse(point, 0.018)
	_swab.position = at
	var moved := Vector2(at.x - _last.x, at.z - _last.z).length()
	_last = at
	if absf(at.z - PIN_Z) > 0.032:
		return
	for i in PINS:
		if dirt[i] > 0.0 and absf(pins[i].position.x - at.x) < 0.011:
			dirt[i] = maxf(0.0, dirt[i] - moved / SCRUB)
			_grime[i].scale = Vector3(1.0, 1.0, maxf(0.05, dirt[i]))
			_noise += moved
			if _noise > 0.04:
				_noise = 0.0
				Sfx.play("scrub")
			if dirt[i] == 0.0:
				_grime[i].visible = false
				Sfx.play("click")
				if dirty() == 0:
					Sfx.play("good")
					tell("They shine like new. Nobody even had to blow on it.", "good")


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if heating >= 0:
		var i := heating
		joints[i] = "cold" if heat < BRIGHT[0] else ("good" if heat <= BRIGHT[1] else "burnt")
		_blob(i, joints[i])
		if joints[i] == "cold":
			tell("Dull and lumpy. It needs longer under the iron.")
		elif joints[i] == "good":
			Sfx.play("good")
			tell("A bright, shiny joint." if joints.count("good") < 2 else "Two bright, shiny joints. It will remember everything.", "good")
	_let_go()


func _process(delta: float) -> void:
	if heating < 0:
		return
	var before := heat
	heat += delta
	if before < BRIGHT[0] and heat >= BRIGHT[0]:
		_blob(heating, "good")
		Sfx.play("coin")
	elif heat > BRIGHT[1]:
		var i := heating
		joints[i] = "burnt"
		_blob(i, "burnt")
		_let_go()
		mistakes += 1
		Sfx.play("bad")
		tell("Sizzle! Too long. It is burnt, so do that one again.", "bad")


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part and part.kind in ["slot", "tab"] and battery == null:
			battery = place_held(BATTERY)
			tell("Now solder both tabs. Hold the button on a tab, and let go while the solder is bright.", "good")
		return
	if part == null:
		return
	match part.kind:
		"pin":
			scrubbing = true
			_last = under_mouse(point, 0.018)
			_swab.position = _last
			_swab.visible = true
		"battery":
			var p := battery
			battery = null
			for i in 2:
				joints[i] = ""
				_blob(i, "")
			if p.data.dead:
				bin(p)
				tell("Flat since 1994. Fit a new one from the tray.")
			else:
				hold(p, point)
		"tab":
			if battery == null:
				tell("The save battery goes here first.")
			elif battery.data.dead:
				tell("Click the flat battery to pull it off first.")
			elif joints[part.index] == "good":
				tell("That joint is already perfect.")
			else:
				heating = part.index
				heat = 0.0
				_blob(heating, "cold")
				_iron.position = TABS[heating] + Vector3(0, 0.006, 0)
				_iron.visible = true
				Sfx.play("scrub")
		"slot":
			tell("The save battery goes here.")
		"tray":
			if battery:
				tell("Pull off the flat battery first.")
			elif Shop.take("save_battery"):
				grab_from_tray(part, _battery(false), 0.0, point)
			else:
				tell("No save batteries left. Order one at the computer.", "bad")
