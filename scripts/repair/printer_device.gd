class_name PrinterDevice extends RepairDevice
## A jammed printer. Ease the crumpled page out slowly, because it tears if you rush, then put the
## right color of ink in every slot.

const INKS := ["2b2f3b", "1fb6e8", "ec4f9d", "ffd02e"]
const LETTERS := ["K", "C", "M", "Y"]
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
	var body := Color("e6ebf2")
	Kit.slab(self, Vector3(0.46, 0.02, 0.33), Vector3(0, 0.01, 0), Color("5b6782"), 0.022)
	Kit.ring(self, Vector3(0.46, 0.085, 0.33), Vector3(0, 0.0425, 0), body, 0.022)
	Kit.box(self, Vector3(0.42, 0.005, 0.29), Vector3(0, 0.0225, 0), Color("39455f"), 0.001)
	for i in 4:
		var s := RepairPart.make(self, "slot", Vector3(0.076, 0.012, 0.085), _home(i) - Vector3(0, 0.026, 0), i)
		Kit.box(s, Vector3(0.072, 0.004, 0.08), Vector3.ZERO, Color("171c28"), 0.001)
		# The colored edge stays in view with a cartridge in place.
		Kit.box(self, Vector3(0.072, 0.03, 0.012), _home(i) + Vector3(0, -0.012, 0.05), Color(INKS[i]), 0.003)
		Kit.label(self, LETTERS[i], _home(i) + Vector3(0, 0.0036, 0.0505), 0.017, Color.WHITE if i in [0, 2] else Color("16243f"), true)
	var empty: Array = [0, 1, 2, 3]
	for i in rng.randi_range(2, 3):
		empty.remove_at(rng.randi_range(0, empty.size() - 1))
	for i in 4:
		_fit(_make(i, i in empty), i)
	paper = RepairPart.make(self, "paper", Vector3(0.22, 0.035, 0.09), Vector3(0, 0.062, 0.075))
	_crumpled(paper)
	var tray := add_tray("ink", Vector3(0.38, 0, 0.03))
	for i in 4:
		var c := RepairPart.make(tray, "fresh", Vector3(0.036, 0.07, 0.06), Vector3(-0.057 + i * 0.038, 0.02, -0.008), i)
		var small := Node3D.new()
		small.scale = Vector3(0.48, 0.8, 0.62)
		c.add_child(small)
		_ink_model(small, i, false)
	var lid := RepairPart.make(self, "cover", Vector3(0.46, 0.03, 0.33), Vector3(0, 0.099, 0))
	Kit.slab(lid, Vector3(0.465, 0.024, 0.335), Vector3.ZERO, body.lightened(0.3), 0.024)
	Kit.box(lid, Vector3(0.3, 0.004, 0.2), Vector3(-0.05, 0.012, -0.02), Color("33415c"), 0.001)
	set_cover(lid)
	for x in [-0.205, 0.205]:
		add_screw(Vector3(x, 0.114, 0.14))
	_dress(body)


## Looks only: nothing here can be clicked.
func _dress(body: Color) -> void:
	var d := Detail.new()
	d.case_inside(0.425, 0.29, 0.025, 0.078, body)
	d.feet(0.46, 0.33)
	# Rollers across the middle, with the rail the ink rides on behind them.
	var across := Basis(Vector3(0, 0, 1), PI / 2)
	d.cyl(0.011, 0.38, Vector3(0, 0.046, 0.018), Color("c3c8d2"), across, 12, 0.0, 0.4)
	d.cyl(0.011, 0.38, Vector3(0, 0.072, 0.018), Color("3a4152"), across, 12)
	for x in [-0.14, -0.05, 0.05, 0.14]:
		d.cyl(0.0145, 0.03, Vector3(x, 0.072, 0.018), Color("1c2231"), across, 12)
	for s in [-1, 1]:
		d.box(Vector3(0.014, 0.06, 0.04), Vector3(s * 0.197, 0.055, 0.018), Color("8d97a6"), 0.0, 0.002)
	d.cyl(0.02, 0.012, Vector3(0.208, 0.06, 0.018), Color("5ad08a"), across, 14)
	d.cyl(0.005, 0.38, Vector3(0, 0.05, -0.135), Color("c3c8d2"), across, 10, 0.0, 0.4)
	d.box(Vector3(0.3, 0.02, 0.006), Vector3(0, 0.03, 0.1655), Color("171c28"), 0.0, 0.001)
	d.build(self)
	var top := Detail.new()
	top.seam(Vector2(0.465, 0.335), 0.0121, Color("aeb8c8"))
	top.box(Vector3(0.05, 0.004, 0.09), Vector3(0.175, 0.0125, -0.02), Color("1f63d8"), 0.0, 0.001)
	for i in 3:
		top.cyl(0.008, 0.005, Vector3(0.175, 0.014, -0.048 + i * 0.027), [Color("5ad08a"), Color("ffc22b"), Color("ffffff")][i], Basis(), 12, 0.3)
	top.box(Vector3(0.26, 0.0045, 0.006), Vector3(-0.05, 0.0125, 0.105), Color("aeb8c8"), 0.0, 0.0005)
	top.build(cover)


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
		var d := Detail.new()
		for k in 4:
			d.box(Vector3(0.022, 0.0015, 0.024), Vector3((k % 2) * 0.016 - 0.008, 0.003 * k, (k / 2) * 0.012 - 0.004), Color("ffffff").darkened(0.05 * (k % 3)), 0.5 * k, 0.0003)
		d.build(s)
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
	Kit.box(n, Vector3(0.062, 0.036, 0.074), Vector3.ZERO, Color("dfe5ed"), 0.004)
	Kit.box(n, Vector3(0.052, 0.003, 0.05), Vector3(0, 0.0175, 0.006), Color("6b7690"), 0.001)
	if empty:
		Kit.box(n, Vector3(0.046, 0.0035, 0.044), Vector3(0, 0.0183, 0.006), Color("f7fafd"), 0.0005, 0.1)
		Kit.box(n, Vector3(0.046, 0.0037, 0.005), Vector3(0, 0.0185, 0.0255), Color(INKS[colour]), 0.0005)
		Kit.label(n, "EMPTY", Vector3(0, 0.0206, 0.003), 0.0135, Color("d8342a"), true)
	else:
		Kit.box(n, Vector3(0.046, 0.0035, 0.044), Vector3(0, 0.0183, 0.006), Color(INKS[colour]), 0.0005, 0.0 if colour == 0 else 0.15)
		Kit.box(n, Vector3(0.006, 0.0037, 0.03), Vector3(-0.015, 0.0185, 0.004), Color(INKS[colour]).lightened(0.45), 0.0005)
	Kit.box(n, Vector3(0.03, 0.006, 0.01), Vector3(0, 0.02, -0.03), Color("8d97a6"), 0.002)
	Kit.cyl(n, 0.0032, 0.0032, 0.004, Vector3(0.024, 0.0185, -0.03), Color("ff4a3d") if empty else Color("5ad08a"), 10, 1.2)


## A page folded up like an accordion, with a few lines of print on it.
func _crumpled(n: Node) -> void:
	var d := Detail.new()
	for k in 6:
		var y := 0.007 if k % 2 == 0 else -0.003
		for x in 3:
			d.box(Vector3(0.07, 0.0016, 0.021), Vector3(-0.068 + x * 0.068, y + 0.003 * ((x + k) % 2), -0.045 + k * 0.018), Color("ffffff").darkened(0.03 + 0.05 * ((k + x) % 3)), 0.12 * (x - 1) * (1 if k % 2 == 0 else -1), 0.0003)
			if k % 2 == 0:
				d.box(Vector3(0.045, 0.0008, 0.0025), Vector3(-0.068 + x * 0.068, y + 0.003 * ((x + k) % 2) + 0.0012, -0.045 + k * 0.018), Color("8f9bab"), 0.12 * (x - 1), 0.0001)
	d.build(n)
