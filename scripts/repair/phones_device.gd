class_name PhonesDevice extends RepairDevice
## Headphones with a break hidden somewhere in the cable. Poke the cable to hear whether the signal
## gets that far, close in on the break, twist the wires together and slide a sleeve over them.

const BODY := Vector3(0, 0, -0.1)
const TESTER := Vector3(0.38, 0.0, 0.1)
const SLEEVE := Vector3(0.36, 0.01, -0.06)
const LINKS := 15
const FREE_POKES := 5  ## after these, every hole costs a little
const TWISTS := 3
const BENDS := [Vector3(-0.118, 0.014, -0.04), Vector3(-0.2, 0.007, -0.03), Vector3(-0.275, 0.007, 0.02), Vector3(-0.285, 0.007, 0.095), Vector3(-0.225, 0.007, 0.14), Vector3(-0.17, 0.007, 0.095),
	Vector3(-0.145, 0.007, 0.04), Vector3(-0.085, 0.007, 0.025), Vector3(-0.045, 0.007, 0.08), Vector3(-0.01, 0.007, 0.14), Vector3(0.05, 0.007, 0.14), Vector3(0.08, 0.007, 0.08), Vector3(0.115, 0.007, 0.03),
	Vector3(0.17, 0.007, 0.04), Vector3(0.2, 0.007, 0.085), Vector3(0.262, 0.009, 0.1)]

var broken := 0  ## which link has the break
var pokes := 0
var found := false
var twisted := 0
var mended := false
var links: Array[RepairPart] = []
var sleeve: RepairPart
var _poked := {}
var _ends: Node3D
var _lamps: Array[Node3D] = []
var _tint: Color


func setup(rng: RandomNumberGenerator, colour: Color) -> void:
	view_distance = 0.62
	stage = Stage.OPEN
	_tint = colour
	DeviceModels.put(self, "phones_body", BODY, colour)
	broken = rng.randi_range(1, LINKS - 2)
	var curve := Curve3D.new()
	curve.bake_interval = 0.004
	for i in BENDS.size():
		var out: Vector3 = (BENDS[mini(i + 1, BENDS.size() - 1)] - BENDS[maxi(i - 1, 0)]) / 6.0
		curve.add_point(BENDS[i], -out, out)
	var long := curve.get_baked_length()
	for i in LINKS:
		var points: Array[Vector3] = []
		for k in 7:
			points.append(curve.sample_baked(long * (i + k / 6.0) / LINKS))
		var mid := points[3]
		var link := RepairPart.make(self, "link", Vector3(0.03, 0.014, long / LINKS), mid, i)
		var along := points[6] - points[0]
		link.rotation.y = atan2(along.x, along.z)
		link.data.along = along.normalized()
		for k in 7:
			points[k] = link.transform.affine_inverse() * points[k]
		var wire := Kit.add(link, Kit.tube(points, 0.0062), Vector3.ZERO, Kit.mat(_tint.lightened(0.35)))
		wire.name = "wire"
		links.append(link)
	DeviceModels.put(self, "phones_plug", Vector3(0.28, 0, 0.1), colour)
	DeviceModels.put(bench_only, "phones_tester", TESTER)
	for id in ["good", "dead"]:
		_lamps.append(DeviceModels.put(bench_only, "phones_lamp_" + id, TESTER + Vector3(0, 0.0305, 0.013)))
	sleeve = RepairPart.make(self, "sleeve", Vector3(0.06, 0.024, 0.034), SLEEVE)
	sleeve.data = {"item": "", "turn": 0.0}
	DeviceModels.put(sleeve, "phones_sleeve")
	_light("")


func _light(which: String) -> void:
	_lamps[0].visible = which == "good"
	_lamps[1].visible = which == "dead"


func hint() -> String:
	return "The wire is snapped somewhere inside the cable. Click the cable to poke it: green means the signal gets that far from the plug, red means it does not."


func next_step() -> String:
	if not found:
		return "The break is somewhere between a green pin and a red one. Every poke makes a hole, so aim for the middle."
	if twisted < TWISTS:
		return "Click the bare wires to twist them together."
	if not mended:
		return "Drag the sleeve onto the join, to keep it safe."
	return "Test it when you think it is right."


func find_problem() -> String:
	if not found:
		return "You hear half a song. The other half is stuck in the cable."
	if twisted < TWISTS:
		return "Crackle, crackle. The bare wires are not joined."
	return "" if mended else "It plays, and then it tickles your neck. Those bare wires need a sleeve."


func look_spot() -> Vector3:
	return links[broken].position


func set_repaired() -> void:
	super()
	if not found:
		_open_up()
	twisted = TWISTS
	mended = true
	_pull_together()
	sleeve.collision_layer = 0
	sleeve.position = links[broken].position
	sleeve.rotation.y = links[broken].rotation.y - PI / 2.0
	_tidy()


func _tidy() -> void:
	for pin in _poked.values():
		pin.queue_free()
	_poked.clear()


func _close_up() -> void:
	_tidy()
	_light("good")
	super()


func drop_held() -> void:
	if held:
		place_held(SLEEVE)


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "link" and part.index == broken and found and twisted >= TWISTS:
			var p := place_held(links[broken].position + Vector3(0, 0.002, 0))
			p.rotation.y = links[broken].rotation.y - PI / 2.0
			p.collision_layer = 0
			mended = true
			_light("good")
			tell("Snug. Both ears are back.", "good")
		else:
			drop_held()
			tell("The sleeve goes over the join, once the wires are twisted together.")
		return
	if part == null:
		return
	match part.kind:
		"sleeve":
			hold(part, point)
		"link":
			if mended:
				tell("The signal gets all the way through now.")
			elif found:
				if part.index != broken:
					tell("The break is already found. It is where the copper is showing.")
				elif twisted < TWISTS:
					twisted += 1
					Sfx.play("screw")
					_pull_together()
					if twisted == TWISTS:
						tell("Twisted tight. Now drag the sleeve over it.", "good")
			else:
				_poke(part)


func _poke(link: RepairPart) -> void:
	if _poked.has(link.index):
		tell("There is already a pin there. Try somewhere else.")
		return
	pokes += 1
	if link.index == broken:
		_open_up()
		Sfx.play("good")
		tell("Crackle! That is the spot. You open it up: the wires have snapped. Click them to twist them together.", "good")
		return
	var works := link.index > broken
	_poked[link.index] = DeviceModels.put(link, "phones_pin_good" if works else "phones_pin_dead", Vector3(0, 0.004, 0))
	_light("good" if works else "dead")
	Sfx.play("coin" if works else "place")
	if pokes > FREE_POKES:
		mistakes += 1
		tell("Another hole. The cable looks like Swiss cheese, and the owner will notice.", "bad")
	else:
		tell("Beep! The signal gets this far, so the break is closer to the headphones." if works else "Silence. The break is somewhere between here and the plug.")


func _open_up() -> void:
	found = true
	links[broken].get_node("wire").visible = false
	_ends = DeviceModels.put(links[broken], "phones_break")
	_ends.rotation.y = PI / 2.0
	for s: float in [-1.0, 1.0]:
		var half := Kit.cyl(links[broken], 0.0062, 0.0062, 0.013, Vector3(0, 0, s * 0.0215), _tint.lightened(0.35), 8)
		half.rotation.x = PI / 2.0


func _pull_together() -> void:
	_ends.scale = Vector3(1.0, 1.0 - 0.2 * twisted, 1.0 - 0.22 * twisted)
	_ends.rotation.x = twisted * 1.1
