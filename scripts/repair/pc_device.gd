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
	DeviceModels.put(self, "pc_body", Vector3.ZERO, shell, Color("ffc22b") if gaming else Color("8fc7ff"))
	for s in SLOTS:
		# The clickable area hugs the board, so it never covers a part sitting in the slot.
		var slot := RepairPart.make(self, "slot", Vector3(SLOTS[s].size.x, 0.012, SLOTS[s].size.z), Vector3(SLOTS[s].pos.x, 0.026, SLOTS[s].pos.z))
		slot.data.slot = s
		DeviceModels.put(slot, "pc_slot_" + s)
		var tag := Kit.label(slot, NAMES[s], Vector3(0, 0.008, 0), 0.014, Color("c7cdf0"), true)
		if s == "ram":
			tag.rotation.y = PI / 2
		fitted[s] = null
	cable = RepairPart.make(self, "cable", Vector3(0.06, 0.04, 0.05), Vector3.ZERO)
	DeviceModels.put(cable, "pc_cable")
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
				DeviceModels.put(d, "pc_dust").rotation.y = dust.size() * 2.0
				dust.append(d)
		_tray_with_model("ram", Vector3(0.36, 0, 0))
	_place_cable()
	_place_gpu()
	var lid := RepairPart.make(self, "cover", Vector3(0.42, 0.03, 0.36), Vector3(0, 0.1, 0))
	DeviceModels.put(lid, "pc_lid", Vector3.ZERO, shell)
	set_cover(lid)
	add_screw(Vector3(0.185, 0.113, -0.14))
	add_screw(Vector3(0.185, 0.113, 0.14))


## The stock item a slot should end up with.
func _wanted(slot: String) -> String:
	return "gpu_pro" if slot == "gpu" and (gaming or upgrade == "gpu") else slot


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
	DeviceModels.put(n, "pc_ram_burnt" if burnt else "pc_" + item)
