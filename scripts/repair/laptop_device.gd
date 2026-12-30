class_name LaptopDevice extends RepairDevice
## Keys have popped off after a spill. Wipe up the soda and put each key back where it belongs.

const ROWS := ["QWERTYU", "ASDFGHJ", "ZXCVBNM"]
const KEY := 0.044
const MISSING := 5

var slots := {}  ## letter whose home it is: RepairPart sitting there, or null
var homes := {}
var spill: RepairPart
var wipes_left := 3


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.64
	cover_away = Vector3(-0.5, 0.0, -0.12)
	var grey := Color("8d93ad")
	Kit.box(self, Vector3(0.42, 0.03, 0.3), Vector3(0, 0.015, 0), grey, 0.01)
	Kit.box(self, Vector3(0.36, 0.003, 0.155), Vector3(0, 0.0305, -0.045), Color("2a2738"), 0.001)
	Kit.box(self, Vector3(0.12, 0.003, 0.07), Vector3(0, 0.031, 0.09), grey.lightened(0.2), 0.001)
	var letters: Array = []
	for r in ROWS.size():
		for c in ROWS[r].length():
			var letter: String = ROWS[r][c]
			letters.append(letter)
			homes[letter] = Vector3((c - 3) * (KEY + 0.004) + (r - 1) * 0.008, 0.04, -0.093 + r * (KEY + 0.004))
			slots[letter] = null
			var s := RepairPart.make(self, "slot", Vector3(KEY, 0.012, KEY), homes[letter] - Vector3(0, 0.006, 0))
			s.data.letter = letter
			Kit.cyl(s, 0.007, 0.007, 0.004, Vector3.ZERO, Color("6b6880"), 8)
	var loose: Array = []
	for i in MISSING:
		loose.append(letters.pop_at(rng.randi_range(0, letters.size() - 1)))
	for letter in letters:
		var k := _make_key(letter, true)
		k.position = homes[letter]
		slots[letter] = k
	for i in loose.size():
		var k := _make_key(loose[i], false)
		k.data.pile = Vector3(0.3 + (i % 2) * 0.075, 0.012, -0.1 + i * 0.045)
		k.position = k.data.pile
		k.rotation.y = rng.randf_range(-0.5, 0.5)
		remove_child(k)
		bench_only.add_child(k)
	var at: Vector3 = homes[loose[0]]
	spill = RepairPart.make(self, "spill", Vector3(0.07, 0.03, 0.06), at + Vector3(0, 0.004, 0))
	for p in [Vector3(0, -0.004, 0), Vector3(0.018, -0.005, 0.012), Vector3(-0.016, -0.005, -0.008)]:
		Kit.cyl(spill, 0.02, 0.024, 0.005, p, Color("c25a2e"), 9)
	spill.data.letter = loose[0]
	var lid := RepairPart.make(self, "cover", Vector3(0.42, 0.024, 0.3), Vector3(0, 0.066, 0))
	Kit.box(lid, Vector3(0.425, 0.018, 0.305), Vector3.ZERO, grey.lightened(0.12), 0.007)
	Kit.cyl(lid, 0.028, 0.028, 0.003, Vector3(0, 0.0095, 0), Color("ff9ad5"), 10, 0.3)
	set_cover(lid)
	for x in [-0.19, 0.19]:
		add_screw(Vector3(x, 0.079, -0.13))


func hint() -> String:
	return "Wipe up the spill, then put the loose keys back where they belong. No peeking at your own keyboard."


func find_problem() -> String:
	var wrong := 0
	for letter in slots:
		if slots[letter] == null:
			return "It starts, but there are still keys missing."
		if slots[letter].data.letter != letter:
			wrong += 1
	if wrong > 0:
		return "You type a test line and get nonsense. %d keys are in the wrong place." % wrong
	return ""


func set_repaired() -> void:
	super()
	wipes_left = 0
	if is_instance_valid(spill):
		spill.queue_free()
	for k in find_children("*", "", true, false):
		if k is RepairPart and k.kind == "key":
			k.reparent(self, false)
			k.position = homes[k.data.letter]
			k.rotation = Vector3.ZERO
			slots[k.data.letter] = k


func drop_held() -> void:
	if held:
		var k := held
		held = null
		k.collision_layer = 4
		k.reparent(bench_only, false)
		k.position = k.data.pile


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "slot" and slots[part.data.letter] == null:
			held.rotation = Vector3.ZERO
			slots[part.data.letter] = place_held(homes[part.data.letter])
		elif part and part.kind == "spill":
			tell("That spot is still sticky. Put the key down and wipe it first.")
		elif point.x > 0.23:
			drop_held()
			Sfx.play("click")
		return
	if part == null:
		return
	match part.kind:
		"key":
			if part.data.fixed:
				tell("That key is fine where it is.")
				return
			for letter in slots:
				if slots[letter] == part:
					slots[letter] = null
			if part.get_parent() == bench_only:
				part.reparent(self, false)
			hold(part, point)
		"spill":
			wipes_left -= 1
			Sfx.play("scrub")
			part.scale = Vector3.ONE * maxf(0.05, 0.4 + wipes_left * 0.2)
			if wipes_left <= 0:
				part.collision_layer = 0
				part.queue_free()
				tell("Spotless.", "good")


func _make_key(letter: String, fixed: bool) -> RepairPart:
	var k := RepairPart.make(self, "key", Vector3(KEY, 0.016, KEY), Vector3.ZERO)
	k.data = {"letter": letter, "fixed": fixed, "turn": 0.0}
	Kit.box(k, Vector3(KEY - 0.003, 0.013, KEY - 0.003), Vector3.ZERO, Color("fff0cf") if fixed else Color("ffcf7a"), 0.004)
	Kit.label(k, letter, Vector3(0, 0.0075, 0), 0.03, Color("2a2233"), true)
	return k
