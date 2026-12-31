class_name CabinetDevice extends RepairDevice
## A tabletop arcade game whose board is made of tiles. Turn them until power gets from the plug
## with the bolt to all three lamps, and get the stuck coin out of the slot.

const COLS := 4
const ROWS := 3
const PLUG_ROW := 1
const SIDES := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]  ## right, towards you, left, away
const SHAPES := {"line": [0, 2], "bend": [0, 1], "tee": [0, 1, 2], "cross": [0, 1, 2, 3]}
const COIN := Vector3(0.105, 0.045, 0.122)

var tiles: Array[RepairPart] = []
var coin: RepairPart
var lit: Array[bool] = [false, false, false]
var _live := {}  ## the tiles power reaches
var _lamps: Array[Node3D] = []


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.7
	cover_away = Vector3(-0.54, 0.0, 0.03)
	DeviceModels.put(self, "arc_body")
	var needs := _route(rng)
	for y in ROWS:
		for x in COLS:
			var sides: Array = needs.get(Vector2i(x, y), [0, 2] if rng.randf() < 0.5 else [0, 1])
			var t := RepairPart.make(self, "tile", Vector3(0.056, 0.014, 0.056), Vector3(-0.138 + x * 0.062, 0.0335, -0.097 + y * 0.062), tiles.size())
			t.data = _match(sides)
			t.data.right = t.data.turns
			t.data.at = Vector2i(x, y)
			t.data.used = needs.has(Vector2i(x, y))
			t.data.off = DeviceModels.put(t, "arc_tile_" + t.data.shape)
			t.data.on = DeviceModels.put(t, "arc_tile_%s_on" % t.data.shape)
			tiles.append(t)
	for y in ROWS:
		for on in 2:
			_lamps.append(DeviceModels.put(self, "arc_lamp_on" if on else "arc_lamp", Vector3(0.121, 0.0315, -0.097 + y * 0.062)))
	_scramble(rng)
	coin = RepairPart.make(self, "coin", Vector3(0.06, 0.05, 0.035), COIN)
	DeviceModels.put(coin, "arc_coin")
	var lid := RepairPart.make(self, "cover", Vector3(0.42, 0.03, 0.37), Vector3(0, 0.085, 0))
	DeviceModels.put(lid, "arc_lid")
	set_cover(lid)
	for x in [-0.19, 0.19]:
		for z in [-0.163, 0.163]:
			add_screw(Vector3(x, 0.099, z))


## Joins the plug to all three lamps along a random route, and returns which sides each tile on it needs.
func _route(rng: RandomNumberGenerator) -> Dictionary:
	var from := {}
	var start := Vector2i(0, PLUG_ROW)
	var stack: Array[Vector2i] = [start]
	from[start] = start
	while not stack.is_empty():
		var at: Vector2i = stack.back()
		var ways := SIDES.filter(func(s: Vector2i) -> bool: return _inside(at + s) and not from.has(at + s))
		if ways.is_empty():
			stack.pop_back()
			continue
		var next: Vector2i = at + ways[rng.randi_range(0, ways.size() - 1)]
		from[next] = at
		stack.append(next)
	var needs := {start: [2]}
	for y in ROWS:
		var at := Vector2i(COLS - 1, y)
		_need(needs, at, 0)
		while at != start:
			var back: int = SIDES.find(from[at] - at)
			_need(needs, at, back)
			_need(needs, from[at], (back + 2) % 4)
			at = from[at]
	return needs


func _need(needs: Dictionary, at: Vector2i, side: int) -> void:
	if not needs.has(at):
		needs[at] = []
	if not side in needs[at]:
		needs[at].append(side)


func _inside(at: Vector2i) -> bool:
	return at.x >= 0 and at.x < COLS and at.y >= 0 and at.y < ROWS


## The shape with exactly these sides, and how many quarter turns it needs.
func _match(sides: Array) -> Dictionary:
	for shape: String in SHAPES:
		if SHAPES[shape].size() != sides.size():
			continue
		for turns in 4:
			if SHAPES[shape].all(func(s: int) -> bool: return (s + turns) % 4 in sides):
				return {"shape": shape, "turns": turns}
	return {}


## At least two of the lamps are dark to begin with.
func _scramble(rng: RandomNumberGenerator) -> void:
	while true:
		for t in tiles:
			t.data.turns = rng.randi_range(0, 3)
		_flow()
		if lit.count(true) <= 1:
			break
	for t in tiles:
		t.rotation.y = -t.data.turns * PI / 2


func _open_sides(t: RepairPart) -> Array:
	return SHAPES[t.data.shape].map(func(s: int) -> int: return (s + t.data.turns) % 4)


## Follows the power from the plug and lights whatever it reaches.
func _flow() -> void:
	_live.clear()
	lit = [false, false, false]
	var start := Vector2i(0, PLUG_ROW)
	var todo: Array[Vector2i] = []
	if 2 in _open_sides(tiles[PLUG_ROW * COLS]):
		todo.append(start)
		_live[start] = true
	while not todo.is_empty():
		var at: Vector2i = todo.pop_back()
		for side: int in _open_sides(tiles[at.y * COLS + at.x]):
			var next: Vector2i = at + SIDES[side]
			if side == 0 and at.x == COLS - 1:
				lit[at.y] = true
			elif _inside(next) and not _live.has(next) and (side + 2) % 4 in _open_sides(tiles[next.y * COLS + next.x]):
				_live[next] = true
				todo.append(next)
	for t in tiles:
		t.data.on.visible = _live.has(t.data.at)
		t.data.off.visible = not t.data.on.visible
	for y in ROWS:
		_lamps[y * 2].visible = not lit[y]
		_lamps[y * 2 + 1].visible = lit[y]


func hint() -> String:
	return "Click the tiles to turn them. Power has to get from the plug with the bolt to all three lamps."


func next_step() -> String:
	if lit.has(false):
		var dark := lit.count(false)
		return "%d lamp%s still dark." % [dark, " is" if dark == 1 else "s are"]
	return "All three lamps are lit. Is anything else stuck in there?" if coin else "Test it when you think it is right."


func find_problem() -> String:
	if lit.count(false) == 3:
		return "Dead. No power is getting across the board."
	if not lit[0]:
		return "It plays, but there is no picture. One of the lamps is dark."
	if not lit[1]:
		return "The spaceship will not move. One of the lamps is dark."
	if not lit[2]:
		return "It plays in total silence. One of the lamps is dark."
	if coin:
		return "INSERT COIN, it says. It cannot. There is already one stuck in the slot."
	return ""


func look_spot() -> Vector3:
	if lit.has(false):
		# The first tile on the way to a dark lamp that has no power yet.
		for t in tiles:
			if t.data.used and not _live.has(t.data.at):
				return t.position
		return tiles[PLUG_ROW * COLS].position
	return COIN


func set_repaired() -> void:
	super()
	for t in tiles:
		t.data.turns = t.data.right
		t.rotation.y = -t.data.turns * PI / 2
	_flow()
	if coin:
		coin.queue_free()
		coin = null


func _on_press(part: RepairPart, _point: Vector3) -> void:
	if part == null:
		return
	match part.kind:
		"tile":
			var before := lit.count(true)
			part.data.turns = (part.data.turns + 1) % 4
			create_tween().tween_property(part, "rotation:y", part.rotation.y - PI / 2, 0.1)
			Sfx.play("click")
			_flow()
			if lit.count(true) > before:
				Sfx.play("place")
				if not lit.has(false):
					tell(next_step(), "good")
		"coin":
			bin(coin)
			coin = null
			tell("Out it pops. It is a chocolate coin.", "good")
