class_name PcDevice extends RepairDevice
## A PC lying on its side. In repair mode two things are wrong with it; in build mode the case
## is empty and every part goes in from the trays. In upgrade mode it works, but one part should be better.

const SLOTS := {
	"cpu": {"pos": Vector3(-0.1, 0.04, -0.085), "size": Vector3(0.075, 0.035, 0.075)},
	"ram": {"pos": Vector3(-0.015, 0.04, -0.085), "size": Vector3(0.036, 0.035, 0.12)},
	"ssd": {"pos": Vector3(0.1, 0.035, -0.1), "size": Vector3(0.09, 0.025, 0.07)},
	"gpu": {"pos": Vector3(-0.075, 0.045, 0.035), "size": Vector3(0.22, 0.04, 0.055)},
	"psu": {"pos": Vector3(0.12, 0.055, 0.02), "size": Vector3(0.11, 0.06, 0.1)},
}
const NAMES := {"cpu": "processor", "ram": "memory", "ssd": "drive", "gpu": "graphics card", "psu": "power supply"}

var building := false
var upgrade := ""  ## slot the customer wants improved
var gaming := false
var fitted := {}  ## slot: RepairPart or null
var dust: Array[RepairPart] = []
var cable: RepairPart
var cable_in := true
var gpu_seated := true


func setup(build: bool, for_games: bool, rng: RandomNumberGenerator, improve := "") -> void:
	upgrade = improve
	building = build
	gaming = for_games
	view_distance = 0.76
	cover_away = Vector3(-0.5, 0.0, -0.1)
	var shell := Color("6a48c4") if gaming else Color("dfe5ec")
	Kit.slab(self, Vector3(0.42, 0.02, 0.36), Vector3(0, 0.01, 0), shell.darkened(0.35), 0.022)
	Kit.ring(self, Vector3(0.42, 0.09, 0.36), Vector3(0, 0.045, 0), shell, 0.022)
	for i in 5:
		Kit.box(self, Vector3(0.03, 0.03, 0.006), Vector3(-0.12 + i * 0.06, 0.045, 0.181), Color("ffc22b") if gaming else Color("8fc7ff"), 0.003, 0.8)
	Kit.box(self, Vector3(0.25, 0.006, 0.28), Vector3(-0.065, 0.024, -0.01), Color("1f9068"), 0.002)
	for s in SLOTS:
		# The clickable area hugs the board, so it never covers a part sitting in the slot.
		var slot := RepairPart.make(self, "slot", Vector3(SLOTS[s].size.x, 0.012, SLOTS[s].size.z), Vector3(SLOTS[s].pos.x, 0.026, SLOTS[s].pos.z))
		slot.data.slot = s
		var base := Vector3(SLOTS[s].size.x, 0.005, SLOTS[s].size.z)
		Kit.box(slot, base, Vector3(0, 0.003, 0), Color("171c28"), 0.001)
		var tag := Kit.label(slot, NAMES[s], Vector3(0, 0.008, 0), 0.014, Color("c7cdf0"), true)
		if s == "ram":
			tag.rotation.y = PI / 2
		fitted[s] = null
	cable = RepairPart.make(self, "cable", Vector3(0.06, 0.04, 0.05), Vector3.ZERO)
	Kit.box(cable, Vector3(0.034, 0.02, 0.026), Vector3.ZERO, Color("f6c431"), 0.004)
	for i in 3:
		Kit.box(cable, Vector3(0.05, 0.005, 0.005), Vector3(0.035, 0, (i - 1) * 0.007), Color("e8483f"), 0.001)
	if building:
		cable_in = false
		var at := [Vector3(0.36, 0, -0.17), Vector3(0.56, 0, -0.17), Vector3(0.36, 0, 0.01), Vector3(0.56, 0, 0.01), Vector3(0.36, 0, 0.19), Vector3(0.56, 0, 0.19)]
		var items := ["cpu", "ram", "ssd", "psu", "gpu", "gpu_pro"]
		for i in items.size():
			_tray_with_model(items[i], at[i])
	elif upgrade != "":
		for s in SLOTS:
			_fit(_make_part(s, false), s)
		var old: RepairPart = fitted[upgrade]
		old.data.old = true
		Kit.box(old, Vector3(0.03, 0.002, 0.02), Vector3(0, SLOTS[upgrade].size.y / 2 + 0.004, 0), Color("ffffff"), 0.0005)
		Kit.label(old, "OLD", Vector3(0, SLOTS[upgrade].size.y / 2 + 0.0055, 0), 0.013, Color("c9443c"), true)
		_tray_with_model(_wanted(upgrade), Vector3(0.37, 0, 0))
	else:
		for s in SLOTS:
			_fit(_make_part(s, false), s)
		var faults := ["dust", "ram", "cable", "gpu"]
		for i in 2:
			faults.remove_at(rng.randi_range(0, faults.size() - 1))
		if "ram" in faults:
			fitted.ram.queue_free()
			_fit(_make_part("ram", true), "ram")
		cable_in = not "cable" in faults
		gpu_seated = not "gpu" in faults
		if "dust" in faults:
			for p in [Vector3(-0.1, 0.07, -0.09), Vector3(-0.13, 0.075, 0.04), Vector3(-0.03, 0.075, 0.03)]:
				var d := RepairPart.make(self, "dust", Vector3(0.06, 0.04, 0.05), p, dust.size())
				for k in 4:
					Kit.ball(d, 0.014, Vector3(cos(k * 1.7) * 0.013, 0.004 * k, sin(k * 1.7) * 0.012), Color("b9b0bd"))
				dust.append(d)
		_tray_with_model("ram", Vector3(0.36, 0, 0))
	_place_cable()
	_place_gpu()
	var lid := RepairPart.make(self, "cover", Vector3(0.42, 0.03, 0.36), Vector3(0, 0.1, 0))
	Kit.slab(lid, Vector3(0.425, 0.018, 0.365), Vector3.ZERO, shell.lightened(0.1), 0.024)
	ModernRoom.put(lid, "pc_window", Vector3(-0.04, 0.0114, 0))
	Kit.box(lid, Vector3(0.24, 0.004, 0.2), Vector3(-0.04, 0.009, 0), Color("22304a"), 0.001)
	set_cover(lid)
	add_screw(Vector3(0.185, 0.113, -0.14))
	add_screw(Vector3(0.185, 0.113, 0.14))
	_dress()


## The stock item a slot should end up with.
func _wanted(slot: String) -> String:
	return "gpu_pro" if slot == "gpu" and (gaming or upgrade == "gpu") else slot


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var shell := Color("6a48c4") if gaming else Color("dfe5ec")
	Detail.board(self, Rect2(-0.186, -0.146, 0.242, 0.272), 0.0272, Color("1f9068"), 13, [Rect2(0.01, 0.08, 0.09, 0.07), Rect2(0.0, -0.05, 0.1, 0.06)])
	var d := Detail.new()
	d.case_inside(0.385, 0.32, 0.027, 0.082, shell)
	d.feet(0.42, 0.36)
	# Rear plate, drive cage and a bundle of cables tied to the wall.
	d.vents(5, Vector3(0.003, 0.05, 0.012), Vector3(0, 0, 0.02), Vector3(-0.194, 0.055, 0.05), Detail.STEEL)
	d.vents(7, Vector3(0.004, 0.03, 0.005), Vector3(0, 0, 0.011), Vector3(0.216, 0.05, 0.09), shell.darkened(0.5))
	d.box(Vector3(0.1, 0.002, 0.085), Vector3(0.12, 0.0205, -0.1), Color("7f8596"), 0.0, 0.0005, 0.0, 0.3)
	for i in 4:
		d.box(Vector3(0.0045, 0.0045, 0.17), Vector3(0.178 + i * 0.0045, 0.03 + 0.004 * (i % 2), 0.0), [Color("d9493f"), Color("2b2f3b"), Color("f2c14e"), Color("2b2f3b")][i], 0.0, 0.001)
	for z in [-0.05, 0.03]:
		d.box(Vector3(0.024, 0.012, 0.005), Vector3(0.185, 0.032, z), Color("ffffff"), 0.0, 0.001)
	d.cyl(0.011, 0.004, Vector3(0.17, 0.06, 0.181), Detail.STEEL, Detail.FRONT, 14, 0.0, 0.4)
	d.cyl(0.007, 0.006, Vector3(0.17, 0.06, 0.181), Color("7ff0c0"), Detail.FRONT, 12, 0.8)
	for x in [-0.185, -0.165]:
		d.box(Vector3(0.012, 0.006, 0.004), Vector3(x, 0.06, 0.1805), Detail.BLACK, 0.0, 0.0008)
	d.build(self)
	var top := Detail.new()
	top.seam(Vector2(0.425, 0.365), 0.0091, shell.darkened(0.2))
	top.box(Vector3(0.254, 0.003, 0.214), Vector3(-0.04, 0.0089, 0), shell.darkened(0.35), 0.0, 0.0008)
	for i in 3:
		top.box(Vector3(0.012, 0.0006, 0.17 - i * 0.03), Vector3(-0.09 + i * 0.022, 0.0112, 0), Color("3d5478"), 0.5, 0.0002)
	top.vents(8, Vector3(0.055, 0.0012, 0.005), Vector3(0, 0, 0.012), Vector3(0.145, 0.0092, 0), shell.darkened(0.45))
	top.build(cover)


func hint() -> String:
	if upgrade != "":
		return "The %s marked OLD has to go. Bin it and fit the better one from the tray." % NAMES[upgrade]
	if building:
		return "Fit every part from the trays into its marked slot, then plug in the yellow power lead. This one is for %s." % ("gaming" if gaming else "everyday work")
	return "Look for what is wrong: dust, burnt parts, loose cards and loose plugs. Click things to fix them."


func parts_needed() -> Dictionary:
	var need := {}
	for s in SLOTS:
		var p = fitted[s]
		if p == null:
			need[_wanted(s)] = 1
		elif p.data.burnt or p.data.old:
			need[_wanted(s)] = 1
	return need


func find_problem() -> String:
	for s in SLOTS:
		if fitted[s] == null:
			return "Nothing on the screen. It has no %s." % NAMES[s]
	if not cable_in:
		return "Completely dead. Is the yellow power lead plugged in?"
	if fitted.ram.data.burnt:
		return "Beep. Beep. Beep. That is the sound of bad memory."
	if upgrade != "" and fitted[upgrade].data.old:
		return "It runs exactly as slowly as before. The old %s is still in there." % NAMES[upgrade]
	if not gpu_seated:
		return "The fans spin, but there is no picture. Something is sitting crooked."
	if dust.size() > 0:
		return "It starts, overheats and shuts down. It is full of dust."
	if gaming and fitted.gpu.data.item != "gpu_pro":
		return "It boots, but games run like a slideshow. They asked for a gaming PC."
	return ""


func look_spot() -> Vector3:
	for s in SLOTS:
		if fitted[s] == null:
			return SLOTS[s].pos
	if not cable_in:
		return cable.position
	if fitted.ram.data.burnt:
		return SLOTS.ram.pos
	if upgrade != "" and fitted[upgrade].data.old:
		return SLOTS[upgrade].pos
	if dust.size() > 0:
		return dust[0].position
	return SLOTS.gpu.pos


func set_repaired() -> void:
	super()
	var need := parts_needed()
	for item in need:
		var s: String = "gpu" if item == "gpu_pro" else item
		if fitted[s]:
			fitted[s].queue_free()
		_fit(_make_part(item, false), s)
	for d in dust:
		d.queue_free()
	dust.clear()
	cable_in = true
	gpu_seated = true
	_place_cable()
	_place_gpu()


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part == null:
			return
		if part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif part.kind == "slot":
			if part.data.slot != held.data.slot:
				tell("That does not fit there. It goes in the slot marked %s." % NAMES[held.data.slot])
			elif fitted[part.data.slot] == null:
				var p := place_held(SLOTS[part.data.slot].pos)
				fitted[part.data.slot] = p
		return
	if part == null:
		return
	match part.kind:
		"tray":
			var item: String = part.data.item
			if not Shop.take(item):
				tell("None left: %s. Order more at the computer." % Shop.ITEMS[item].name.to_lower(), "bad")
				return
			grab_from_tray(part, _make_part(item, false), 0.0, point)
		"piece":
			if part.data.slot == "gpu" and not gpu_seated:
				gpu_seated = true
				_place_gpu()
				Sfx.play("place")
				tell("The graphics card clicks into place.", "good")
			elif part.data.burnt or part.data.old:
				fitted[part.data.slot] = null
				bin(part)
			elif building or part.data.fresh:
				fitted[part.data.slot] = null
				hold(part, point)
			else:
				tell("The %s looks fine." % NAMES[part.data.slot])
		"cable":
			if fitted.psu == null:
				tell("Fit the power supply first.")
				return
			cable_in = not cable_in
			_place_cable()
			Sfx.play("place")
		"dust":
			dust.erase(part)
			Sfx.play("scrub")
			part.collision_layer = 0
			var t := create_tween()
			t.tween_property(part, "position", part.position + Vector3(0.1, 0.15, -0.1), 0.25)
			t.parallel().tween_property(part, "scale", Vector3.ONE * 0.05, 0.25)
			t.tween_callback(part.queue_free)
		"slot":
			tell("This slot takes the %s." % NAMES[part.data.slot])


func _fit(p: RepairPart, slot: String) -> void:
	p.position = SLOTS[slot].pos
	p.data.fresh = false
	fitted[slot] = p


func _place_cable() -> void:
	cable.position = Vector3(0.045, 0.05, -0.02) if cable_in else Vector3(0.05, 0.05, 0.115)
	cable.rotation.y = 0.0 if cable_in else -0.7


func _place_gpu() -> void:
	if fitted.gpu:
		fitted.gpu.rotation = Vector3.ZERO if gpu_seated else Vector3(0, 0.16, 0.12)
		fitted.gpu.position = SLOTS.gpu.pos + (Vector3.ZERO if gpu_seated else Vector3(0, 0.022, 0.012))


func _tray_with_model(item: String, pos: Vector3) -> void:
	var t := add_tray(item, pos)
	var n := Node3D.new()
	n.scale = Vector3.ONE * (0.68 if item.begins_with("gpu") else 1.0)
	t.add_child(n)
	_model(n, item, false)


func _make_part(item: String, burnt: bool) -> RepairPart:
	var slot := "gpu" if item == "gpu_pro" else item
	var p := RepairPart.make(self, "piece", SLOTS[slot].size, Vector3.ZERO)
	p.data = {"item": item, "slot": slot, "burnt": burnt, "old": false, "fresh": true, "turn": 0.0}
	_model(p, item, burnt)
	return p


func _model(n: Node, item: String, burnt: bool) -> void:
	_model_shape(n, item, burnt)
	var d := Detail.new()
	match item:
		"cpu":
			for i in 7:
				d.box(Vector3(0.0022, 0.012, 0.066), Vector3((i - 3) * 0.0095, 0.004, 0), Detail.STEEL, 0.0, 0.0004, 0.0, 0.4)
			d.cyl(0.0335, 0.012, Vector3(0, 0.008, 0), Color("262430"), Basis(), 18)
			d.cyl(0.0085, 0.004, Vector3(0, 0.0205, 0), Color("ffffff"), Basis(), 12)
			for x in [-1, 1]:
				for z in [-1, 1]:
					d.cyl(0.0035, 0.01, Vector3(x * 0.03, 0.004, z * 0.03), Detail.BLACK, Basis(), 8)
		"ram":
			for x in [-0.008, 0.008]:
				for i in 14:
					d.box(Vector3(0.0098, 0.005, 0.0045), Vector3(x, -0.0125, -0.05 + i * 0.0077), Detail.GOLD, 0.0, 0.0003, 0.0, 0.4)
			for z in [-1, 1]:
				d.box(Vector3(0.03, 0.02, 0.005), Vector3(0, -0.004, z * 0.0605), Color("ffffff"), 0.0, 0.001)
		"ssd":
			d.box(Vector3(0.03, 0.0008, 0.004), Vector3(-0.006, 0.0077, -0.008), Color("1d2432"), 0.0, 0.0002)
			d.box(Vector3(0.042, 0.0008, 0.002), Vector3(0, 0.0077, 0.002), Color("8a5a1c"), 0.0, 0.0002)
			d.box(Vector3(0.036, 0.0008, 0.002), Vector3(-0.003, 0.0077, 0.008), Color("8a5a1c"), 0.0, 0.0002)
			for x in [-1, 1]:
				for z in [-1, 1]:
					d.cyl(0.0022, 0.001, Vector3(x * 0.037, 0.0062, z * 0.026), Detail.STEEL, Basis(), 8, 0.0, 0.4)
			d.box(Vector3(0.006, 0.006, 0.034), Vector3(0.043, -0.001, 0), Detail.BLACK, 0.0, 0.001)
		"psu":
			for r in [0.018, 0.027]:
				for i in 14:
					var a := TAU * i / 14
					d.box(Vector3(r * 0.46, 0.002, 0.0018), Vector3(sin(a) * r, 0.0312, cos(a) * r), Color("a9a6bd"), a, 0.0003)
			d.cyl(0.007, 0.003, Vector3(0, 0.032, 0), Color("a9a6bd"), Basis(), 10)
			for x in [-1, 1]:
				for z in [-1, 1]:
					d.cyl(0.0032, 0.001, Vector3(x * 0.045, 0.0278, z * 0.04), Detail.STEEL, Basis(), 8, 0.0, 0.4)
			d.box(Vector3(0.05, 0.02, 0.001), Vector3(0, 0, 0.0478), Color("f2c14e"), 0.0, 0.0003)
		_:
			var pro := item == "gpu_pro"
			d.box(Vector3(0.218, 0.003, 0.054), Vector3(0, -0.0145, 0), Color("1f4f40"), 0.0, 0.0006)
			d.box(Vector3(0.004, 0.034, 0.054), Vector3(-0.109, 0.002, 0), Detail.STEEL, 0.0, 0.0008, 0.0, 0.4)
			for i in 12:
				d.box(Vector3(0.0055, 0.0032, 0.004), Vector3(-0.045 + i * 0.0075, -0.0145, 0.0265), Detail.GOLD, 0.0, 0.0003, 0.0, 0.4)
			for x in ([-0.07, 0.0, 0.07] if pro else [-0.04]):
				d.cyl(0.0238, 0.003, Vector3(x, 0.0148, 0), Color("ffffff") if pro else Color("5d6a8c"), Basis(), 18)
				for i in 4:
					d.box(Vector3(0.034, 0.0022, 0.005), Vector3(x, 0.019, 0), Color("b9bcc9"), i * PI / 4, 0.0005)
				d.cyl(0.006, 0.003, Vector3(x, 0.0205, 0), Color("3a3047"), Basis(), 10)
			if not pro:
				d.vents(9, Vector3(0.0025, 0.0014, 0.036), Vector3(0.008, 0, 0), Vector3(0.045, 0.0152, 0), Color("4d5877"))
	if burnt:
		for at in [Vector3(0.012, 0.0158, 0.022), Vector3(-0.012, 0.0158, 0.018), Vector3(0.0, 0.0158, 0.036)]:
			d.cyl(0.007, 0.002, at, Color("15110f"), Basis(), 7)
	d.build(n)


func _model_shape(n: Node, item: String, burnt: bool) -> void:
	match item:
		"cpu":
			Kit.box(n, Vector3(0.07, 0.012, 0.07), Vector3(0, -0.005, 0), Color("d9dbe6"), 0.003, 0.0, 0.3)
			Kit.cyl(n, 0.03, 0.03, 0.02, Vector3(0, 0.008, 0), Color("3a3047"), 12)
			for i in 4:
				var b := Kit.box(n, Vector3(0.05, 0.003, 0.009), Vector3(0, 0.019, 0), Color("7ff0e0"), 0.001)
				b.rotation.y = i * PI / 4
		"ram":
			for x in [-0.008, 0.008]:
				Kit.box(n, Vector3(0.009, 0.03, 0.115), Vector3(x, 0, 0), Color("241d22") if burnt else Color("4cc26a"), 0.002)
				for i in 4:
					Kit.box(n, Vector3(0.011, 0.012, 0.018), Vector3(x, 0.008, -0.04 + i * 0.027), Color("443a35") if burnt else Color("171c28"), 0.001)
			if burnt:
				Kit.box(n, Vector3(0.03, 0.004, 0.03), Vector3(0.0, 0.016, 0.02), Color("ff7a3c"), 0.001, 0.6)
		"ssd":
			Kit.box(n, Vector3(0.085, 0.012, 0.062), Vector3.ZERO, Color("3a3a4c"), 0.004)
			Kit.box(n, Vector3(0.055, 0.002, 0.035), Vector3(0, 0.0065, 0), Color("f0a94a"), 0.001)
		"psu":
			Kit.box(n, Vector3(0.105, 0.055, 0.095), Vector3.ZERO, Color("76839a"), 0.006)
			Kit.cyl(n, 0.035, 0.035, 0.004, Vector3(0, 0.028, 0), Color("2a2233"), 12)
			for i in 3:
				var b := Kit.box(n, Vector3(0.066, 0.003, 0.004), Vector3(0, 0.031, 0), Color("a9a6bd"), 0.001)
				b.rotation.y = i * PI / 3
		_:
			var pro := item == "gpu_pro"
			Kit.box(n, Vector3(0.215, 0.03, 0.05), Vector3.ZERO, Color("c9443c") if pro else Color("7d8bb0"), 0.006)
			for x in ([-0.07, 0.0, 0.07] if pro else [-0.04]):
				Kit.cyl(n, 0.021, 0.021, 0.004, Vector3(x, 0.0165, 0), Color("171c28"), 10)
				Kit.box(n, Vector3(0.036, 0.003, 0.005), Vector3(x, 0.019, 0), Color("d9dbe6"), 0.001)
			if pro:
				Kit.box(n, Vector3(0.2, 0.006, 0.004), Vector3(0, 0.01, 0.026), Color("ffc22b"), 0.001, 1.0)
