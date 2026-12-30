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
	var grey := Color("c3ccd9")
	Kit.slab(self, Vector3(0.42, 0.03, 0.3), Vector3(0, 0.015, 0), grey, 0.028)
	Kit.box(self, Vector3(0.36, 0.003, 0.155), Vector3(0, 0.0305, -0.045), Color("1d2432"), 0.001)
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
			Kit.cyl(s, 0.007, 0.007, 0.004, Vector3.ZERO, Color("76839a"), 8)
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
		Kit.cyl(spill, 0.02, 0.024, 0.005, p, Color("8a4a24"), 9)
	spill.data.letter = loose[0]
	var lid := RepairPart.make(self, "cover", Vector3(0.42, 0.024, 0.3), Vector3(0, 0.066, 0))
	Kit.slab(lid, Vector3(0.425, 0.018, 0.305), Vector3.ZERO, grey.lightened(0.12), 0.03)
	Kit.cyl(lid, 0.028, 0.028, 0.003, Vector3(0, 0.0095, 0), Color("ffc22b"), 10, 0.3)
	set_cover(lid)
	for x in [-0.19, 0.19]:
		add_screw(Vector3(x, 0.079, -0.13))
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var grey := Color("c3ccd9")
	var d := Detail.new()
	d.feet(0.42, 0.3)
	d.box(Vector3(0.372, 0.0012, 0.167), Vector3(0, 0.0303, -0.045), grey.darkened(0.25), 0.0, 0.0004)
	d.box(Vector3(0.126, 0.0014, 0.076), Vector3(0, 0.0303, 0.09), grey.darkened(0.25), 0.0, 0.0004)
	d.box(Vector3(0.12, 0.0006, 0.0014), Vector3(0, 0.0325, 0.111), grey.darkened(0.1), 0.0, 0.0002)
	d.box(Vector3(0.0014, 0.0006, 0.013), Vector3(0, 0.0325, 0.118), grey.darkened(0.1), 0.0, 0.0002)
	for x in [-0.14, 0.14]:
		for i in 24:
			d.cyl(0.0016, 0.0006, Vector3(x + (i % 8 - 3.5) * 0.007, 0.0302, 0.085 + (i / 8) * 0.007), grey.darkened(0.45), Basis(), 6)
	for x in [-0.13, 0.13]:
		d.cyl(0.0085, 0.07, Vector3(x, 0.034, -0.143), Color("8d99ad"), Basis(Vector3(0, 0, 1), PI / 2), 12)
	for i in 3:
		d.cyl(0.0022, 0.0012, Vector3(0.165 + i * 0.01, 0.0305, 0.138), [Color("4cc26a"), Color("f2c14e"), Color("5b6072")][i], Basis(), 8, 0.7 if i < 2 else 0.0)
	d.box(Vector3(0.028, 0.0008, 0.02), Vector3(-0.182, 0.0304, 0.132), Color("3f8ff0"), 0.0, 0.0003)
	d.box(Vector3(0.028, 0.0008, 0.007), Vector3(-0.182, 0.0306, 0.139), Color("ffffff"), 0.0, 0.0003)
	for z in [-0.08, -0.05, -0.01]:
		for x in [-0.2105, 0.2105]:
			d.box(Vector3(0.003, 0.008, 0.02), Vector3(x, 0.017, z), Color("171c28"), 0.0, 0.0008)
	d.build(self)
	var top := Detail.new()
	top.seam(Vector2(0.425, 0.305), 0.0091, grey.darkened(0.1), 0.01)
	top.cyl(0.034, 0.0016, Vector3(0, 0.0092, 0), grey.darkened(0.2), Basis(), 22)
	top.box(Vector3(0.05, 0.0012, 0.034), Vector3(-0.14, 0.0094, 0.09), Color("f2c14e"), 0.2, 0.0004)
	top.box(Vector3(0.036, 0.0016, 0.006), Vector3(-0.14, 0.0096, 0.09), Color("1d2432"), 0.2, 0.0004)
	top.cyl(0.02, 0.0012, Vector3(-0.09, 0.0094, 0.1), Color("4fb3a5"), Basis(), 12)
	top.cyl(0.013, 0.0016, Vector3(-0.09, 0.0096, 0.1), Color("ffffff"), Basis(), 5)
	for x in [-0.13, 0.13]:
		top.box(Vector3(0.075, 0.012, 0.01), Vector3(x, 0.0, -0.152), Color("8d99ad"), 0.0, 0.003)
	top.build(cover)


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


func look_spot() -> Vector3:
	if wipes_left > 0:
		return spill.position
	for letter in slots:
		if slots[letter] == null or slots[letter].data.letter != letter:
			return homes[letter]
	return Vector3.INF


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
	Kit.box(k, Vector3(KEY - 0.003, 0.013, KEY - 0.003), Vector3.ZERO, Color("ffffff") if fixed else Color("ffcf7a"), 0.004)
	Kit.label(k, letter, Vector3(0, 0.0075, 0), 0.03, Color("2a2233"), true)
	return k
