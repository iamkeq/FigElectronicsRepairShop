class_name PrinterDevice extends RepairDevice
## A jammed printer. Ease the crumpled page out slowly, because it tears if you rush, then put the
## right color of ink in every slot.

const COLORS := ["black", "blue", "pink", "yellow"]
const FULL_PULL := 0.15  ## how far the page has to come out
const TUG := 13.0  ## how much each bit of pull strains the paper
const EASE := 1.15  ## how fast that strain goes away

var paper: RepairPart  ## the jammed page, or null
var scraps: Array[RepairPart] = []
var inks: Array = [null, null, null, null]
var pulling := false
var strain := 0.0  ## the page tears at 1
var pulled := 0.0
var _last := 0.0
var _warned := false


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.78
	cover_away = Vector3(-0.58, 0.0, 0.0)
	DeviceModels.put(self, "printer_body")
	for i in 4:
		var s := RepairPart.make(self, "slot", Vector3(0.076, 0.012, 0.085), _home(i) - Vector3(0, 0.026, 0), i)
		DeviceModels.put(s, "printer_slot")
	var empty: Array = [0, 1, 2, 3]
	for i in rng.randi_range(2, 3):
		empty.remove_at(rng.randi_range(0, empty.size() - 1))
	for i in 4:
		_fit(_make(i, i in empty), i)
	paper = RepairPart.make(self, "paper", Vector3(0.22, 0.035, 0.09), Vector3(0, 0.062, 0.075))
	DeviceModels.put(paper, "printer_paper")
	var tray := add_tray("ink", Vector3(0.38, 0, 0.03))
	for i in 4:
		var c := RepairPart.make(tray, "fresh", Vector3(0.036, 0.07, 0.06), Vector3(-0.057 + i * 0.038, 0.02, -0.008), i)
		var small := Node3D.new()
		small.scale = Vector3(0.48, 0.8, 0.62)
		c.add_child(small)
		_ink_model(small, i, false)
	var lid := RepairPart.make(self, "cover", Vector3(0.46, 0.03, 0.33), Vector3(0, 0.099, 0))
	DeviceModels.put(lid, "printer_lid")
	set_cover(lid)
	for x in [-0.205, 0.205]:
		add_screw(Vector3(x, 0.114, 0.14))


func _home(i: int) -> Vector3:
	return Vector3(-0.12 + i * 0.08, 0.054, -0.083)


func _process(delta: float) -> void:
	strain = maxf(0.0, strain - EASE * delta)
	if paper:
		paper.rotation.z = sin(Time.get_ticks_msec() * 0.06) * 0.03 * maxf(0.0, strain - 0.45)


func hint() -> String:
	return "A page is jammed in the rollers. Paper tears if you rush it."


func next_step() -> String:
	if paper:
		return hint()
	if not scraps.is_empty():
		return "Torn bits are still stuck in the rollers."
	for i in 4:
		if inks[i] == null:
			return "The %s slot is empty." % COLORS[i]
	if inks.any(func(c: RepairPart) -> bool: return c.data.empty):
		return "The paper can get through again. Has it got everything it needs to print?"
	return "Test it when you think it is right."


func parts_needed() -> Dictionary:
	var n := 0
	for i in 4:
		if inks[i] == null or inks[i].data.empty:
			n += 1
	return {"ink": n} if n > 0 else {}


func find_problem() -> String:
	if paper:
		return "PAPER JAM. It says so in four languages."
	if not scraps.is_empty():
		return "PAPER JAM, again. A torn bit is stuck in the rollers."
	for i in 4:
		if inks[i] == null:
			return "It wants ink. There is a gap where a cartridge should be."
	for i in 4:
		if inks[i].data.empty:
			return "The test page is so faint it might be a ghost. Some ink has run out."
	for i in 4:
		if inks[i].data.colour != i:
			return "The test page shows a green sunset over a pink sea. Some ink is in the wrong slot."
	return ""


func look_spot() -> Vector3:
	if paper:
		return Vector3(0, 0.07, 0.07)
	if not scraps.is_empty():
		return scraps[0].position
	for i in 4:
		if inks[i] == null or inks[i].data.empty or inks[i].data.colour != i:
			return _home(i)
	return Vector3.INF


func set_repaired() -> void:
	super()
	if paper:
		paper.queue_free()
		paper = null
	for s in scraps:
		s.queue_free()
	scraps.clear()
	for i in 4:
		if inks[i] == null or inks[i].data.empty or inks[i].data.colour != i:
			if inks[i]:
				inks[i].queue_free()
			_fit(_make(i, false), i)


## A cartridge that came out of the printer goes back in; a new one goes back to the tray.
func drop_held() -> void:
	pulling = false
	if held and held.data.item == "":
		var c := held
		held = null
		c.collision_layer = 4
		_fit(c, c.data.home if inks[c.data.home] == null else inks.find(null))
		return
	super()


func on_move(point: Vector3) -> void:
	if not pulling:
		super(point)
		return
	var step := point.z - _last
	_last = point.z
	if step <= 0.0 or paper == null:
		return
	pulled += step
	strain += step * TUG
	paper.position.z = 0.075 + pulled
	if strain >= 1.0:
		_tear()
	elif pulled >= FULL_PULL:
		pulling = false
		bin(paper)
		paper = null
		Sfx.play("good")
		tell("Out in one piece. It was somebody's homework.", "good")
	elif strain > 0.55 and not _warned:
		_warned = true
		tell("Easy... the paper is starting to give.", "bad")


func on_release(_part: RepairPart, _point: Vector3) -> void:
	if pulling and paper:
		tell("It is coming. Grab it again and keep pulling gently.")
	pulling = false


func _tear() -> void:
	pulling = false
	bin(paper)
	paper = null
	Sfx.play("bad")
	tell("RRRIP! Two torn bits are stuck in the rollers. Pick them out.", "bad")
	for i in 2:
		var s := RepairPart.make(self, "scrap", Vector3(0.05, 0.04, 0.045), Vector3(-0.09 + i * 0.17, 0.07, 0.036), i)
		DeviceModels.put(s, "printer_scrap").rotation.y = i * 2.0
		scraps.append(s)


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "slot" and inks[part.index] == null:
			var i := part.index
			var c := place_held(_home(i))
			c.index = i
			inks[i] = c
			tell("The %s cartridge clicks into place." % COLORS[c.data.colour], "good")
		elif part and part.kind in ["tray", "fresh"]:
			drop_held()
			Sfx.play("click")
		return
	if part == null:
		return
	match part.kind:
		"paper":
			pulling = true
			_warned = false
			_last = point.z
			Sfx.play("click")
		"scrap":
			scraps.erase(part)
			bin(part)
			if scraps.is_empty():
				tell("The rollers are clear.", "good")
		"ink":
			var c: RepairPart = inks[part.index]
			c.data.home = part.index
			inks[part.index] = null
			if c.data.empty:
				bin(c)
				tell("Bone dry. That one is finished. " + next_step())
			else:
				tell("There is plenty of %s left in that one." % COLORS[c.data.colour])
				hold(c, point)
		"slot":
			tell("That slot takes %s ink." % COLORS[part.index])
		"tray":
			tell("Click the color you want.")
		"fresh":
			if inks.find(null) < 0:
				tell("Every slot is full. Take out the one that has run dry first.")
			elif Shop.take("ink"):
				var c := _make(part.index, false)
				c.data.item = "ink"
				hold(c, point)
			else:
				tell("No ink left. Order more at the computer.", "bad")


func _fit(c: RepairPart, i: int) -> void:
	c.position = _home(i)
	c.index = i
	inks[i] = c


func _make(colour: int, empty: bool) -> RepairPart:
	var c := RepairPart.make(self, "ink", Vector3(0.068, 0.045, 0.078), Vector3.ZERO)
	c.data = {"colour": colour, "empty": empty, "item": "", "turn": 0.0, "home": colour}
	_ink_model(c, colour, empty)
	return c


## A big clear window on top shows how much is left. The case is pale, so that even black ink stands out,
## and an empty one is see-through with a red light on.
func _ink_model(n: Node, colour: int, empty: bool) -> void:
	DeviceModels.put(n, "printer_ink_%d%s" % [colour, "_empty" if empty else ""])
