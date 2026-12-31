class_name DriveDevice extends RepairDevice
## An old hard drive full of photos. Free the stuck arm, then swap the scrambled pieces on the rescue
## screen until the lost photo is whole.

const SCREEN := Vector3(0.3, 0.0, -0.01)
const COLS := 4
const ROWS := 3
const TILE := Vector2(0.0755, 0.074)
const ARM := Vector3(0.045, 0.029, 0.062)
const PARKED := 1.3

var arm: RepairPart
var parked := false
var tiles: Array[RepairPart] = []  ## what is in each place; the index of each part is where it belongs
var picked := -1
var swaps := 0


func setup(rng: RandomNumberGenerator) -> void:
	view_distance = 0.62
	cover_away = Vector3(-0.31, 0.0, 0.0)
	DeviceModels.put(self, "drive_body")
	arm = RepairPart.make(self, "arm", Vector3(0.05, 0.02, 0.13), ARM)
	arm.get_child(0).position = Vector3(-0.004, 0, -0.03)
	DeviceModels.put(arm, "drive_arm")
	var lid := RepairPart.make(self, "cover", Vector3(0.17, 0.014, 0.25), Vector3(0, 0.0415, 0))
	DeviceModels.put(lid, "drive_lid")
	set_cover(lid)
	for x in [-0.074, 0.074]:
		for z in [-0.113, 0.113]:
			add_screw(Vector3(x, 0.05, z))
	DeviceModels.put(bench_only, "drive_screen", SCREEN)
	var photo := rng.randi_range(0, 2)
	var order := range(COLS * ROWS)
	while range(order.size()).filter(func(i: int) -> bool: return order[i] == i).size() > 1:
		for i in order.size():
			var k := rng.randi_range(i, order.size() - 1)
			var o: int = order[i]
			order[i] = order[k]
			order[k] = o
	for i in order.size():
		var t := RepairPart.make(bench_only, "tile", Vector3(TILE.x, 0.006, TILE.y), _spot(i), order[i])
		var plane := PlaneMesh.new()
		plane.size = TILE - Vector2(0.0016, 0.0016)
		var m := ShaderMaterial.new()
		m.shader = preload("res://scripts/repair/photo.gdshader")
		m.set_shader_parameter("photo", photo)
		m.set_shader_parameter("cell", Vector2(order[i] % COLS, order[i] / COLS))
		Kit.add(t, plane, Vector3.ZERO, m)
		t.visible = false
		tiles.append(t)


func _spot(i: int) -> Vector3:
	return SCREEN + Vector3((i % COLS - 1.5) * TILE.x, 0.0165, (i / COLS - 1.0) * TILE.y + 0.006)


func whole() -> bool:
	for i in tiles.size():
		if tiles[i].index != i:
			return false
	return true


func hint() -> String:
	return "The little arm is stuck on the disc. Click it to park it, and see what can be saved."


func next_step() -> String:
	if not parked:
		return "Click the arm to park it."
	return "Click two pieces of the photo to swap them. The white frame shows where the edges go." if not whole() else "Test it when you think it is right."


func find_problem() -> String:
	if not parked:
		return "Tick. Tick. Tick. The arm is still stuck on the disc."
	return "" if whole() else "The photo opens, but somebody's ear is in the sky. It is still in the wrong order."


func look_spot() -> Vector3:
	if not parked:
		return Vector3(0.03, 0.03, 0.0)
	for i in tiles.size():
		if tiles[i].index != i:
			return _spot(i)
	return Vector3.INF


func set_repaired() -> void:
	super()
	parked = true
	arm.rotation.y = PARKED
	tiles.sort_custom(func(a: RepairPart, b: RepairPart) -> bool: return a.index < b.index)
	for i in tiles.size():
		tiles[i].position = _spot(i)
		tiles[i].visible = true


func drop_held() -> void:
	_pick(-1)
	super()


func _pick(i: int) -> void:
	if picked >= 0:
		tiles[picked].position = _spot(picked)
	picked = i
	if i >= 0:
		tiles[i].position = _spot(i) + Vector3(0, 0.016, 0)


func _on_press(part: RepairPart, _point: Vector3) -> void:
	if part == null:
		return
	match part.kind:
		"arm":
			if parked:
				tell("The arm is parked, safe and sound.")
				return
			parked = true
			create_tween().tween_property(arm, "rotation:y", PARKED, 0.3)
			Sfx.play("place")
			for t in tiles:
				t.visible = true
			tell("The disc spins up again. It found a photo, but the pieces are scrambled. Click two pieces to swap them.", "good")
		"tile":
			if not parked:
				tell("There is no signal yet. The arm inside the drive is stuck.")
				return
			var i := tiles.find(part)
			if picked < 0:
				_pick(i)
				Sfx.play("click")
			elif picked == i:
				_pick(-1)
				Sfx.play("click")
			else:
				_swap(picked, i)


func _swap(a: int, b: int) -> void:
	picked = -1
	var t := tiles[a]
	tiles[a] = tiles[b]
	tiles[b] = t
	swaps += 1
	for i: int in [a, b]:
		create_tween().tween_property(tiles[i], "position", _spot(i), 0.14)
	Sfx.play("place")
	if whole():
		Sfx.play("good")
		tell("There it is, safe and whole. Somebody is going to cry happy tears.", "good")
