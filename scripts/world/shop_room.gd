class_name ShopRoom extends Node3D
## Builds the shop: walls, counter, workbench, shelf, street outside and lighting.

const WALL := Color("1f6b63")
const COUNTER_TOP := Color("dba05e")
const TRIM := Color("e8b25a")
const WOOD := Color("c57a3f")
const DARK_WOOD := Color("7a4329")
const PURPLE := Color("4b3566")
const CABINETS: Array[Vector3] = [Vector3(-3.62, 0, 0.75), Vector3(-3.62, 0, 1.6), Vector3(4.38, 0, -4.95), Vector3(4.38, 0, -5.8)]  ## the last two only fit in a bigger shop
const COFFEE := Vector3(-0.95, 0, 3.34)
const READER := Vector3(-0.13, 0.94, -0.06)
const BELL := Vector3(-1.05, 1.01, -0.15)
const VENDING := Vector3(-3.6, 0, 2.47)
const PRESS := Vector3(3.65, 0, -2.25)
const PRESS_WING := Vector3(4.37, 0, -3.95)
const LOCKERS := Vector3(1.2, 0, -0.35)
const SAM_DESK := Vector3(-3.65, 0, -5.1)
const RAY_DESK := Vector3(2.3, 0, -3.78)
const BACK := Vector3(-0.9, 0, -3.7)  ## from the front workbench to the one in the workroom
const WALL_Z := -3.4  ## the wall between the two

var stock_spots := {}
var door_sign: Label3D
var door_sign_node := Node3D.new()
var computer := Node3D.new()
var day_book := Node3D.new()
var reader_text: Label3D
var reader_light: MeshInstance3D
var screens: Array[Node3D] = []
var clock_hands := {}
var locker_doors: Array[Node3D] = []
var rings := 0  ## times the counter bell has rung today
var _time := 0.0


## The press stands against the old right-hand wall, or round the corner from it in a bigger shop.
static func press_spot() -> Vector3:
	return PRESS_WING if Places.bigger() else PRESS


## The card reader shows the price, then goes green.
func locker_shelf(i: int) -> Vector3:
	return LOCKERS + Vector3(-0.26 if i % 2 == 0 else 0.26, 0.655 if i < 2 else 0.125, 0.0)


func open_locker(i: int, wide: bool) -> void:
	if i >= locker_doors.size():
		return
	var t := create_tween()
	t.tween_property(locker_doors[i], "rotation:y", -1.9 if wide else 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	Sfx.play("place" if wide else "click")


func reader_shows(text: String, paid := false) -> void:
	if reader_text:
		reader_text.text = text
		reader_text.pixel_size = (0.026 if text.length() < 6 else 0.016) / reader_text.font_size
		reader_light.material_override = Kit.mat(Color("5ad08a") if paid else Color("35a7ff"), 1.6 if paid else 0.6)


## Turns the sign on the door round.
func flip_sign(to_open: bool, slowly := true) -> void:
	var show_text := func() -> void:
		door_sign.text = "OPEN" if to_open else "CLOSED"
		door_sign.modulate = Color("1f63d8") if to_open else Color("d9443a")
	if not slowly:
		show_text.call()
		return
	var t := create_tween()
	t.tween_property(door_sign_node, "scale:x", 0.02, 0.14)
	t.tween_callback(show_text)
	t.tween_property(door_sign_node, "scale:x", 1.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _ready() -> void:
	_shell()
	_front()
	_counter()
	_workbench()
	_back_room()
	_shelf()
	_decor()
	_clutter()
	_lights()
	Shop.changed.connect(show_stock)
	Shop.upgraded.connect(show_upgrade)
	for id in Shop.owned:
		show_upgrade(id)
	show_stock()


func _shell() -> void:
	for i in 16:
		var shade := [WOOD.darkened(0.28), WOOD.darkened(0.34), WOOD.darkened(0.24)][i % 3] as Color
		Kit.box(self, Vector3(0.495, 0.1, 7.0), Vector3(-3.75 + i * 0.5, -0.05, 0.2), shade, 0.008)
	Kit.box(self, Vector3(8.6, 0.1, 7.6), Vector3(0, -0.09, 0.2), DARK_WOOD.darkened(0.4), 0.01)
	for i in 16:
		# Board ends, staggered like a real floor.
		for k in 3:
			Kit.box(self, Vector3(0.48, 0.002, 0.012), Vector3(-3.75 + i * 0.5, 0.0005, -2.6 + k * 2.3 + (i * 7 % 5) * 0.35), DARK_WOOD.darkened(0.35), 0.0005)
	Kit.solid(self, Vector3(9, 0.2, 8), Vector3(0, -0.1, 0.2))
	Kit.box(self, Vector3(8.2, 0.1, 7.2), Vector3(0, 3.05, 0.2), Color("3a2b4d"), 0.01)
	for x in [-2.7, 0.0, 2.7]:
		Kit.box(self, Vector3(0.18, 0.16, 7.0), Vector3(x, 2.94, 0.2), DARK_WOOD, 0.02)
	Kit.box(self, Vector3(8.2, 3.0, 0.1), Vector3(0, 1.5, -3.35), WALL, 0.01)
	Kit.solid(self, Vector3(8.2, 3.0, 0.2), Vector3(0, 1.5, -3.4))
	for x in [-4.05, 4.05]:
		Kit.box(self, Vector3(0.1, 3.0, 7.2), Vector3(x, 1.5, 0.2), WALL, 0.01)
		Kit.solid(self, Vector3(0.2, 3.0, 7.2), Vector3(x, 1.5, 0.2))
		var inner := signf(x) * 3.985
		for y in [0.09, 1.0, 2.82]:
			Kit.box(self, Vector3(0.05, 0.16 if y < 0.5 else 0.06, 7.0), Vector3(inner, y, 0.2), DARK_WOOD if y < 0.5 else TRIM, 0.012)
		_panelling(Vector3(inner, 0, 0.2), 7.0, -signf(x) * PI / 2)
		_wallpaper(Vector3(signf(x) * 3.996, 0, 0.2), 6.8, -signf(x) * PI / 2)
	for y in [0.09, 1.0, 2.82]:
		Kit.box(self, Vector3(8.0, 0.16 if y < 0.5 else 0.06, 0.05), Vector3(0, y, -3.285), DARK_WOOD if y < 0.5 else TRIM, 0.012)
	_panelling(Vector3(0, 0, -3.29), 8.0, 0.0)
	_wallpaper(Vector3(0, 0, -3.296), 7.8, 0.0)


## Wood panels below the rail.
func _panelling(at: Vector3, width: float, turn: float) -> void:
	var n := Node3D.new()
	n.position = at
	n.rotation.y = turn
	add_child(n)
	var wood := Color("8f4f30")
	Kit.box(n, Vector3(width, 0.84, 0.03), Vector3(0, 0.56, 0), wood, 0.004)
	var count := int(width / 0.8)
	for i in count:
		var x := (i - (count - 1) / 2.0) * width / count
		Kit.box(n, Vector3(width / count - 0.14, 0.6, 0.03), Vector3(x, 0.57, 0.014), wood.lightened(0.07), 0.014)
		Kit.box(n, Vector3(width / count - 0.26, 0.46, 0.02), Vector3(x, 0.57, 0.026), wood.darkened(0.08), 0.008)


## A quiet lightning-bolt pattern above the rail, drawn as one batch.
func _wallpaper(at: Vector3, width: float, turn: float) -> void:
	var cols := int(width / 0.34)
	var spots: Array[Transform3D] = []
	for c in cols:
		for row in 5:
			var p := Vector3((c - (cols - 1) / 2.0) * 0.34, 1.2 + row * 0.36 + (0.18 if c % 2 == 1 else 0.0), 0)
			if p.y > 2.74:
				continue
			# Three strokes make a bolt: down, across, down.
			spots.append(Transform3D(Basis(Vector3.BACK, -0.4), p + Vector3(0.004, 0.036, 0)))
			spots.append(Transform3D(Basis(Vector3.BACK, 1.45) * Basis.from_scale(Vector3(1, 0.62, 1)), p + Vector3(0.002, 0.0, 0)))
			spots.append(Transform3D(Basis(Vector3.BACK, -0.4), p + Vector3(0.0, -0.036, 0)))
	var quad := QuadMesh.new()
	quad.size = Vector2(0.018, 0.075)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = quad
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = Kit.mat(WALL.lightened(0.12))
	mi.position = at + Vector3(sin(turn), 0, cos(turn)) * 0.004
	mi.rotation.y = turn
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _front() -> void:
	var z := 3.7
	Kit.solid(self, Vector3(8.2, 3.0, 0.2), Vector3(0, 1.5, z + 0.05))
	# Door frame at x = -2.6, big window from -1.6 to 3.4.
	for w in [[0.95, -3.55], [0.45, -1.75], [0.65, 3.7]]:
		Kit.box(self, Vector3(w[0], 3.0, 0.12), Vector3(w[1], 1.5, z), WALL, 0.01)
	Kit.box(self, Vector3(1.15, 0.75, 0.12), Vector3(-2.52, 2.63, z), WALL, 0.01)
	Kit.box(self, Vector3(4.95, 0.75, 0.12), Vector3(0.93, 0.375, z), WALL.darkened(0.2), 0.01)
	Kit.box(self, Vector3(4.95, 0.5, 0.12), Vector3(0.93, 2.75, z), WALL, 0.01)
	Kit.box(self, Vector3(5.0, 0.07, 0.24), Vector3(0.93, 0.77, z - 0.05), TRIM, 0.015)
	Kit.box(self, Vector3(5.0, 0.07, 0.18), Vector3(0.93, 2.5, z), TRIM, 0.015)
	for x in [-1.52, 0.1, 1.75, 3.38]:
		Kit.box(self, Vector3(0.07, 1.75, 0.16), Vector3(x, 1.64, z), TRIM, 0.015)
	for x in [-3.06, -1.98]:
		Kit.box(self, Vector3(0.08, 2.26, 0.18), Vector3(x, 1.13, z), TRIM, 0.015)
	# Door, half glazed.
	Kit.box(self, Vector3(1.0, 1.0, 0.07), Vector3(-2.52, 0.5, z), Color("a3413a"), 0.02)
	Kit.box(self, Vector3(1.0, 0.14, 0.07), Vector3(-2.52, 2.16, z), Color("a3413a"), 0.02)
	for x in [-2.95, -2.09]:
		Kit.box(self, Vector3(0.13, 1.1, 0.07), Vector3(x, 1.55, z), Color("a3413a"), 0.02)
	Kit.ball(self, 0.045, Vector3(-2.12, 1.0, z - 0.07), TRIM)
	door_sign_node.position = Vector3(-2.52, 1.6, z - 0.06)
	door_sign_node.rotation.y = PI
	add_child(door_sign_node)
	Kit.box(door_sign_node, Vector3(0.46, 0.22, 0.02), Vector3.ZERO, Color("fff0cf"), 0.008)
	door_sign = Kit.label(door_sign_node, "OPEN", Vector3(0, 0, 0.013), 0.12, Color("2c8a63"))
	# Street outside.
	Kit.box(self, Vector3(24, 0.1, 9), Vector3(0, -0.12, 8.3), Color("8d7f93"), 0.01)
	Kit.box(self, Vector3(24, 0.1, 3), Vector3(0, -0.08, 9.3), Color("56506b"), 0.01)
	var cols := [Color("d98b62"), Color("7fa8a4"), Color("e2b86b"), Color("9a7bb0"), Color("c76a63")]
	for i in 7:
		var x := -9.0 + i * 3.0
		var h := 4.0 + (i * 7 % 4) * 0.7
		Kit.box(self, Vector3(2.9, h, 1.5), Vector3(x, h / 2, 12.5), cols[i % 5], 0.05)
		for wx in [-0.7, 0.7]:
			for wy in [1.4, 2.9]:
				Kit.box(self, Vector3(0.6, 0.8, 0.1), Vector3(x + wx, wy, 11.75), Color("ffe7a8"), 0.02, 0.6)
	for x in [-5.0, 2.6]:
		Kit.cyl(self, 0.05, 0.07, 2.8, Vector3(x, 1.4, 7.4), Color("3a3047"), 8)
		Kit.ball(self, 0.18, Vector3(x, 2.9, 7.4), Color("ffd98a"), 1.4)
	# Waiting seat under the window.
	Kit.box(self, Vector3(2.4, 0.1, 0.42), Vector3(1.3, 0.45, 3.36), Color("c9503f"), 0.03)
	for x in [0.25, 2.35]:
		Kit.box(self, Vector3(0.1, 0.42, 0.36), Vector3(x, 0.21, 3.36), DARK_WOOD, 0.02)
	Kit.box(self, Vector3(1.6, 0.02, 1.0), Vector3(-2.5, 0.012, 2.9), PURPLE, 0.005)


func _counter() -> void:
	Kit.box(self, Vector3(4.6, 0.86, 0.55), Vector3(-1.7, 0.43, -0.35), DARK_WOOD, 0.02)
	Kit.box(self, Vector3(4.66, 0.1, 0.6), Vector3(-1.69, 0.05, -0.35), DARK_WOOD.darkened(0.3), 0.015)
	for i in 4:
		Kit.box(self, Vector3(4.75, 0.07, 0.178), Vector3(-1.65, 0.905, -0.62 + i * 0.18), COUNTER_TOP.darkened(0.05 * (i % 2)), 0.008)
	Kit.box(self, Vector3(4.7, 0.05, 0.66), Vector3(-1.66, 0.85, -0.35), DARK_WOOD.lightened(0.1), 0.012)
	for i in 6:
		var x := -3.6 + i * 0.76
		Kit.box(self, Vector3(0.66, 0.62, 0.03), Vector3(x, 0.47, -0.07), DARK_WOOD.lightened(0.12), 0.012)
		Kit.box(self, Vector3(0.52, 0.48, 0.03), Vector3(x, 0.47, -0.055), Color("5d4384"), 0.014)
		Kit.box(self, Vector3(0.1, 0.1, 0.025), Vector3(x, 0.47, -0.04), TRIM, 0.02).rotation.z = PI / 4
		Kit.box(self, Vector3(0.66, 0.2, 0.03), Vector3(x, 0.72, -0.635), DARK_WOOD.lightened(0.12), 0.012)
		Kit.box(self, Vector3(0.12, 0.025, 0.03), Vector3(x, 0.72, -0.655), TRIM, 0.008)
	# Little things on the counter.
	Kit.cyl(self, 0.045, 0.04, 0.1, Vector3(-0.02, 0.99, -0.52), Color("e8483f"), 10)
	Kit.cyl(self, 0.036, 0.036, 0.004, Vector3(-0.02, 1.041, -0.52), Color("4a2c22"), 10)
	Kit.cyl(self, 0.05, 0.06, 0.025, Vector3(-1.08, 0.955, -0.15), DARK_WOOD, 10)
	Kit.ball(self, 0.042, Vector3(-1.08, 0.975, -0.15), TRIM)
	Kit.cyl(self, 0.04, 0.036, 0.1, Vector3(-1.1, 0.99, -0.55), Color("4fb3a5"), 8)
	for i in 3:
		Kit.box(self, Vector3(0.01, 0.13, 0.01), Vector3(-1.12 + i * 0.02, 1.07, -0.55), [Color("f6c431"), Color("e87fa8"), Color("3f8ff0")][i], 0.002).rotation.z = 0.15 - i * 0.15
	Kit.solid(self, Vector3(4.75, 1.2, 0.7), Vector3(-1.65, 0.6, -0.35))
	Kit.box(self, Vector3(0.75, 0.01, 0.5), Vector3(-0.6, 0.945, -0.35), Color("2c7f6b"), 0.003)
	# Till.
	Kit.box(self, Vector3(0.38, 0.14, 0.36), Vector3(-1.45, 1.01, -0.38), Color("e2574c"), 0.02)
	Kit.box(self, Vector3(0.34, 0.12, 0.14), Vector3(-1.45, 1.13, -0.28), Color("c9443c"), 0.02)
	Kit.box(self, Vector3(0.2, 0.06, 0.02), Vector3(-1.45, 1.15, -0.355), Color("7ff0c0"), 0.004, 0.8)
	for i in 9:
		Kit.box(self, Vector3(0.035, 0.015, 0.03), Vector3(-1.5 + (i % 3) * 0.05, 1.085, -0.52 + (i / 3) * 0.045), Color("fff0cf"), 0.004)
	# Computer, facing the player.
	computer.position = Vector3(0.35, 0.94, -0.3)
	computer.rotation.y = PI
	add_child(computer)
	Kit.box(computer, Vector3(0.46, 0.36, 0.3), Vector3(0, 0.24, -0.05), Color("e9d3a4"), 0.03)
	Kit.box(computer, Vector3(0.37, 0.27, 0.02), Vector3(0, 0.25, 0.1), Color("123d3a"), 0.01, 0.4)
	Kit.box(computer, Vector3(0.24, 0.06, 0.24), Vector3(0, 0.03, -0.05), Color("c9b080"), 0.015)
	Kit.box(computer, Vector3(0.42, 0.025, 0.14), Vector3(0, 0.014, 0.21), Color("c9b080"), 0.008)
	Kit.label(computer, "STOCK", Vector3(0, 0.3, 0.112), 0.07, Color("8dffd2"))
	Kit.label(computer, "& PRICES", Vector3(0, 0.22, 0.112), 0.045, Color("ffd27a"))


func _back_room() -> void:
	pass


func ring_bell() -> void:
	rings += 1
	Sfx.play("ding")


func _workbench() -> void:
	Kit.box(self, Vector3(3.4, 0.08, 0.8), Vector3(-0.2, 0.86, -2.85), WOOD.lightened(0.08), 0.02)
	for x in [-1.75, 1.35]:
		Kit.box(self, Vector3(0.35, 0.82, 0.7), Vector3(x, 0.41, -2.88), DARK_WOOD, 0.02)
		for y in [0.2, 0.45, 0.7]:
			Kit.box(self, Vector3(0.29, 0.2, 0.03), Vector3(x, y, -2.53), WOOD, 0.012)
			Kit.box(self, Vector3(0.1, 0.025, 0.03), Vector3(x, y, -2.505), TRIM, 0.008)
	Kit.solid(self, Vector3(3.4, 1.2, 0.8), Vector3(-0.2, 0.6, -2.85))
	Kit.box(self, Vector3(1.5, 0.012, 0.74), Vector3(-0.17, 0.9, -2.85), Color("2f8f7a"), 0.004)
	for i in 7:
		Kit.box(self, Vector3(0.004, 0.002, 0.7), Vector3(-0.8 + i * 0.21, 0.907, -2.85), Color("49ab94"), 0.0005)
	# Rack for devices waiting to be fixed.
	Kit.box(self, Vector3(3.0, 0.05, 0.42), Vector3(-0.2, 1.5, -3.08), WOOD, 0.015)
	for x in [-1.6, -0.2, 1.2]:
		Kit.box(self, Vector3(0.05, 0.2, 0.3), Vector3(x, 1.39, -3.13), DARK_WOOD, 0.015)
	# Tool board.
	Kit.box(self, Vector3(3.0, 0.62, 0.03), Vector3(-0.2, 2.35, -3.28), Color("d99a55"), 0.01)
	var tools := [Color("e2574c"), Color("f2c14e"), Color("4fb3a5"), Color("e2574c"), Color("8f62b5"), Color("f2c14e")]
	for i in tools.size():
		var x := -1.4 + i * 0.32
		Kit.box(self, Vector3(0.06, 0.2, 0.05), Vector3(x, 2.46, -3.23), tools[i], 0.02)
		Kit.box(self, Vector3(0.02, 0.2, 0.02), Vector3(x, 2.27, -3.23), Color("d9dbe6"), 0.004)
	Kit.cyl(self, 0.13, 0.13, 0.05, Vector3(0.85, 2.36, -3.24), Color("3f8ff0"), 12).rotation.x = PI / 2
	Kit.cyl(self, 0.07, 0.07, 0.06, Vector3(0.85, 2.36, -3.235), Color("d99a55"), 12).rotation.x = PI / 2
	# Lamp.
	Kit.cyl(self, 0.1, 0.12, 0.04, Vector3(-1.45, 0.92, -3.0), Color("e2574c"), 10)
	Kit.box(self, Vector3(0.03, 0.42, 0.03), Vector3(-1.45, 1.12, -3.0), Color("d9dbe6"), 0.008)
	Kit.cyl(self, 0.05, 0.13, 0.13, Vector3(-1.38, 1.34, -2.95), Color("e2574c"), 10)
	Kit.ball(self, 0.05, Vector3(-1.38, 1.27, -2.95), Color("fff0b8"), 2.0)


func _shelf() -> void:
	_rack(Vector3(3.72, 0, 1.2), 2.0, {"headphones": 1.38, "battery": 0.83, "cable": 0.28})
	_rack(Vector3(3.72, 0, -0.95), 1.7, {"speakers": 1.58, "gamepad": 1.13, "keyboard": 0.68, "mouse": 0.25})


## Shelving against the right wall; rows maps an item to the height of its board.
func _rack(at: Vector3, width: float, rows: Dictionary) -> void:
	Kit.box(self, Vector3(0.05, 2.0, width), at + Vector3(0.23, 1.0, 0), DARK_WOOD, 0.01)
	for z in [-width / 2, width / 2]:
		Kit.box(self, Vector3(0.5, 2.05, 0.06), at + Vector3(0, 1.02, z), DARK_WOOD, 0.015)
	Kit.box(self, Vector3(0.5, 0.05, width - 0.04), at + Vector3(0, 1.98, 0), WOOD, 0.012)
	Kit.solid(self, Vector3(0.6, 2.0, width + 0.1), at + Vector3(0.03, 1.0, 0))
	for id in rows:
		Kit.box(self, Vector3(0.5, 0.05, width - 0.04), at + Vector3(0, rows[id] - 0.03, 0), WOOD, 0.012)
		_price_tag(id, at + Vector3(-0.265, rows[id] - 0.03, 0), at + Vector3(-0.04, rows[id], -width / 2 + 0.2), (width - 0.4) / 4.0)


func _price_tag(id: String, tag_at: Vector3, stock_at: Vector3, gap: float) -> void:
	var tag := Node3D.new()
	tag.position = tag_at
	tag.rotation.y = -PI / 2
	add_child(tag)
	Kit.box(tag, Vector3(0.86, 0.125, 0.02), Vector3.ZERO, Color("fff0cf"), 0.005, 0.25)
	Kit.box(tag, Vector3(0.27, 0.125, 0.022), Vector3(0.297, 0, 0), Color("c9443c"), 0.005)
	var cost := Kit.label(tag, "", Vector3(0.297, 0, 0.0135), 0.105, Color("fff0cf"))
	var title := Kit.label(tag, Shop.ITEMS[id].name, Vector3(-0.135, 0, 0.0125), 0.075, Color("3a2450"))
	for l: Label3D in [cost, title]:
		l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var spot := Node3D.new()
	spot.position = stock_at
	add_child(spot)
	stock_spots[id] = {"tag": cost, "spot": spot, "gap": gap}


func show_stock() -> void:
	for id in stock_spots:
		var s: Dictionary = stock_spots[id]
		s.tag.text = "$%d" % Shop.prices[id]
		if s.get("shown", -1) == Shop.stock[id]:
			continue
		s.shown = Shop.stock[id]
		for c in s.spot.get_children():
			c.queue_free()
		for i in mini(Shop.stock[id], {"monitor": 3, "game_pc": 3, "tv": 1}.get(id, 10)):
			_product(id, s.spot, Vector3(-0.1 + 0.2 * (i / 5), 0, (i % 5) * s.gap))


func _product(id: String, n: Node3D, at: Vector3) -> void:
	match id:
		"battery":
			Kit.cyl(n, 0.045, 0.045, 0.18, at + Vector3(0, 0.09, 0), Color("2f3350"), 8)
			Kit.cyl(n, 0.046, 0.046, 0.07, at + Vector3(0, 0.2, 0), Color("f5a742"), 8)
			Kit.cyl(n, 0.018, 0.018, 0.025, at + Vector3(0, 0.245, 0), Color("d9dbe6"), 8)
		"cable":
			Kit.box(n, Vector3(0.07, 0.3, 0.2), at + Vector3(0, 0.15, 0), Color("4fb3a5"), 0.01)
			Kit.cyl(n, 0.06, 0.06, 0.02, at + Vector3(-0.04, 0.15, 0), Color("fff0cf"), 10).rotation.z = PI / 2
		"headphones":
			Kit.box(n, Vector3(0.05, 0.03, 0.24), at + Vector3(0, 0.28, 0), Color("e2574c"), 0.012)
			for z in [-0.11, 0.11]:
				Kit.box(n, Vector3(0.05, 0.2, 0.025), at + Vector3(0, 0.19, z), Color("e2574c"), 0.01)
				Kit.cyl(n, 0.07, 0.07, 0.05, at + Vector3(0, 0.09, z), Color("3a3047"), 10).rotation.x = PI / 2
		"mouse":
			Kit.box(n, Vector3(0.17, 0.07, 0.1), at + Vector3(0, 0.035, 0), Color("8f62b5"), 0.03)
			Kit.box(n, Vector3(0.04, 0.02, 0.02), at + Vector3(-0.045, 0.07, 0), Color("7ff0e0"), 0.006, 0.6)
		"keyboard":
			var k := Node3D.new()
			k.position = at + Vector3(0, 0.1, 0)
			k.rotation.z = -0.9
			n.add_child(k)
			Kit.box(k, Vector3(0.17, 0.025, 0.27), Vector3.ZERO, Color("3a3047"), 0.008)
			for r in 3:
				for c in 6:
					Kit.box(k, Vector3(0.035, 0.015, 0.032), Vector3(-0.045 + r * 0.045, 0.018, -0.1 + c * 0.04), Color("ff9ad5") if (r + c) % 5 == 0 else Color("fff0cf"), 0.004)
		"gamepad":
			Kit.box(n, Vector3(0.06, 0.1, 0.17), at + Vector3(0, 0.13, 0), Color("3f8ff0"), 0.03)
			for z in [-0.075, 0.075]:
				Kit.box(n, Vector3(0.055, 0.13, 0.05), at + Vector3(0, 0.07, z), Color("3f8ff0"), 0.02)
				Kit.cyl(n, 0.018, 0.018, 0.02, at + Vector3(-0.035, 0.14, z * 0.65), Color("2a2233"), 8).rotation.z = PI / 2
		"speakers":
			for z in [-0.065, 0.065]:
				Kit.box(n, Vector3(0.12, 0.24, 0.11), at + Vector3(0, 0.12, z), Color("f2c14e"), 0.015)
				for c in [[0.07, 0.04], [0.17, 0.025]]:
					Kit.cyl(n, c[1], c[1], 0.015, at + Vector3(-0.06, c[0], z), Color("2a2233"), 10).rotation.z = PI / 2
		"monitor":
			Kit.box(n, Vector3(0.05, 0.32, 0.46), at + Vector3(0, 0.3, 0), Color("2a2233"), 0.012)
			Kit.box(n, Vector3(0.01, 0.27, 0.41), at + Vector3(-0.026, 0.3, 0), Color("7fd6ff"), 0.004, 0.5)
			Kit.box(n, Vector3(0.04, 0.12, 0.06), at + Vector3(0.02, 0.09, 0), Color("4a4658"), 0.01)
			Kit.box(n, Vector3(0.16, 0.02, 0.2), at + Vector3(0, 0.01, 0), Color("4a4658"), 0.006)


## --- Things you can buy for the shop ---

func show_upgrade(id: String) -> void:
	match id:
		"arcade_1":
			_cabinet(CABINETS[0], Color("c9443c"), Color("ffd27a"), "FIG FIGHTERS")
		"arcade_2":
			_cabinet(CABINETS[1], Color("3f6fb0"), Color("7ff0e0"), "MOON MUNCHER")
		"arcade_3":
			_cabinet(CABINETS[2], Color("8a63e8"), Color("ff8a3d"), "TURBO")
		"arcade_4":
			_cabinet(CABINETS[3], Color("2f8f7a"), Color("ff5fa2"), "BRICKS")
		"monitors":
			Kit.box(self, Vector3(0.45, 0.9, 1.0), Vector3(3.75, 0.45, 2.95), DARK_WOOD, 0.02)
			Kit.box(self, Vector3(0.5, 0.05, 1.05), Vector3(3.73, 0.92, 2.95), WOOD, 0.012)
			Kit.solid(self, Vector3(0.5, 1.2, 1.05), Vector3(3.75, 0.6, 2.95))
			_price_tag("monitor", Vector3(3.47, 0.8, 2.95), Vector3(3.75, 0.945, 2.7), 0.5)
			show_stock()
		"seats":
			for i in 4:
				var x := 0.4 + i * 0.6
				Kit.box(self, Vector3(0.5, 0.14, 0.42), Vector3(x, 0.55, 3.34), [Color("f2c14e"), Color("4fb3a5")][i % 2], 0.05)
				Kit.box(self, Vector3(0.5, 0.34, 0.1), Vector3(x, 0.78, 3.52), [Color("f2c14e"), Color("4fb3a5")][i % 2], 0.04)
		"driver":
			Kit.box(self, Vector3(0.09, 0.24, 0.07), Vector3(0.42, 2.46, -3.22), Color("7ff0e0"), 0.03, 0.4)
			Kit.box(self, Vector3(0.025, 0.24, 0.025), Vector3(0.42, 2.24, -3.22), Color("fff0cf"), 0.005)
		"meter":
			Kit.box(self, Vector3(0.2, 0.26, 0.09), Vector3(1.3, 1.03, -2.95), Color("f2c14e"), 0.02)
			Kit.box(self, Vector3(0.15, 0.08, 0.02), Vector3(1.3, 1.09, -2.905), Color("bfe08a"), 0.004, 0.6)
			Kit.cyl(self, 0.035, 0.035, 0.02, Vector3(1.3, 0.97, -2.9), Color("2a2233"), 10).rotation.x = PI / 2
		"pc_builds":
			var sign_node := Node3D.new()
			sign_node.position = Vector3(-2.75, 2.72, 3.6)
			sign_node.rotation.y = PI
			add_child(sign_node)
			Kit.box(sign_node, Vector3(1.75, 0.3, 0.05), Vector3.ZERO, PURPLE.darkened(0.3), 0.03)
			Kit.label(sign_node, "CUSTOM PCs", Vector3(0, 0, 0.035), 0.22, Color("7ff0e0"))
			# A show PC on the end of the counter.
			Kit.box(self, Vector3(0.2, 0.42, 0.4), Vector3(-3.75, 1.15, -0.35), Color("4b3566"), 0.02)
			Kit.box(self, Vector3(0.01, 0.34, 0.32), Vector3(-3.645, 1.15, -0.35), Color("ff9ad5"), 0.004, 0.9)
		"screen_press":
			Kit.box(self, Vector3(0.6, 0.85, 0.7), PRESS + Vector3(0, 0.425, 0), Color("5b6a86"), 0.03)
			Kit.box(self, Vector3(0.62, 0.05, 0.72), PRESS + Vector3(0, 0.87, 0), Color("a9adbd"), 0.01)
			for z in [-0.28, 0.28]:
				Kit.box(self, Vector3(0.08, 0.6, 0.06), PRESS + Vector3(0.1, 1.18, z), Color("f2c14e"), 0.015)
			Kit.box(self, Vector3(0.4, 0.14, 0.64), PRESS + Vector3(0.05, 1.5, 0), Color("f2c14e"), 0.03)
			Kit.box(self, Vector3(0.2, 0.08, 0.34), PRESS + Vector3(0, 1.38, 0), Color("a9adbd"), 0.01)
			Kit.solid(self, Vector3(0.6, 1.6, 0.7), PRESS + Vector3(0, 0.8, 0))
		"helper":
			Kit.box(self, Vector3(0.6, 0.06, 1.0), SAM_DESK + Vector3(0, 0.88, 0), WOOD, 0.015)
			for z in [-0.4, 0.4]:
				Kit.box(self, Vector3(0.5, 0.86, 0.08), SAM_DESK + Vector3(0, 0.43, z), DARK_WOOD, 0.015)
			Kit.box(self, Vector3(0.45, 0.01, 0.6), SAM_DESK + Vector3(0, 0.915, 0), Color("8f62b5"), 0.003)
			Kit.solid(self, Vector3(0.6, 1.2, 1.0), SAM_DESK + Vector3(0, 0.6, 0))


func _cabinet(at: Vector3, colour: Color, trim: Color, title: String) -> void:
	var c := Node3D.new()
	c.position = at
	c.rotation.y = PI / 2
	add_child(c)
	Kit.box(c, Vector3(0.62, 0.85, 0.62), Vector3(0, 0.425, 0), colour, 0.02)
	Kit.box(c, Vector3(0.62, 1.0, 0.36), Vector3(0, 1.35, -0.13), colour, 0.02)
	Kit.box(c, Vector3(0.62, 0.24, 0.52), Vector3(0, 1.8, -0.05), colour.darkened(0.2), 0.02)
	Kit.box(c, Vector3(0.56, 0.17, 0.02), Vector3(0, 1.8, 0.215), trim, 0.006, 0.8)
	Kit.label(c, title, Vector3(0, 1.8, 0.228), 0.075, Color("2a1c2e"))
	Kit.box(c, Vector3(0.46, 0.4, 0.03), Vector3(0, 1.36, 0.055), Color("14121c"), 0.01)
	for x in [-0.325, 0.325]:
		Kit.box(c, Vector3(0.03, 1.9, 0.5), Vector3(x, 0.96, -0.05), trim, 0.01)
	var screen := Node3D.new()
	screen.position = Vector3(0, 1.36, 0.073)
	c.add_child(screen)
	for i in 6:
		Kit.box(screen, Vector3(0.045, 0.045, 0.004), Vector3(-0.15 + (i % 4) * 0.1, 0.1 - (i / 4) * 0.09, 0), [trim, Color("ff9ad5"), Color("8dffd2")][i % 3], 0.004, 0.9)
	Kit.box(screen, Vector3(0.08, 0.025, 0.004), Vector3(0, -0.14, 0), Color("fff0cf"), 0.004, 0.9)
	screens.append(screen)
	var panel := Kit.box(c, Vector3(0.6, 0.05, 0.3), Vector3(0, 0.9, 0.2), Color("2a2233"), 0.01)
	panel.rotation.x = 0.15
	Kit.cyl(c, 0.008, 0.008, 0.09, Vector3(-0.15, 0.96, 0.2), Color("d9dbe6"), 6)
	Kit.ball(c, 0.028, Vector3(-0.15, 1.01, 0.2), Color("e8483f"))
	for i in 3:
		Kit.cyl(c, 0.022, 0.022, 0.02, Vector3(0.04 + i * 0.075, 0.935, 0.2), [Color("f6c431"), Color("4cc26a"), Color("3f8ff0")][i], 10)
	Kit.box(c, Vector3(0.24, 0.3, 0.02), Vector3(0, 0.45, 0.315), Color("2a2233"), 0.01)
	for x in [-0.05, 0.05]:
		Kit.box(c, Vector3(0.03, 0.05, 0.01), Vector3(x, 0.5, 0.327), trim, 0.004, 0.8)
	Kit.solid(self, Vector3(0.66, 1.9, 0.68), at + Vector3(0, 0.95, 0))
	var glow := OmniLight3D.new()
	glow.position = at + Vector3(0.7, 1.4, 0)
	glow.light_color = trim
	glow.light_energy = 0.35
	glow.omni_range = 1.6
	add_child(glow)


func _process(delta: float) -> void:
	_time += delta
	for i in screens.size():
		var kids := screens[i].get_children()
		for k in kids.size():
			kids[k].position.x = (-0.15 + (k % 4) * 0.1 if k < 6 else 0.0) + sin(_time * (1.6 if k < 6 else 2.7) + i) * (0.035 if k < 6 else 0.13)


func _decor() -> void:
	# Shop sign behind the bench.
	var sign_node := Node3D.new()
	sign_node.position = Vector3(2.75, 2.1, -3.25)
	add_child(sign_node)
	Kit.box(sign_node, Vector3(1.7, 0.75, 0.06), Vector3.ZERO, PURPLE.darkened(0.3), 0.03)
	Kit.label(sign_node, "FIG", Vector3(0, 0.14, 0.04), 0.34, Color("ff9ad5"))
	Kit.label(sign_node, "ELECTRONICS REPAIR", Vector3(0, -0.2, 0.04), 0.13, Color("8dffe6"))
	# Side cabinet with old TVs.
	Kit.box(self, Vector3(1.6, 0.8, 0.5), Vector3(2.8, 0.4, -3.0), DARK_WOOD, 0.02)
	Kit.solid(self, Vector3(1.6, 1.0, 0.5), Vector3(2.8, 0.5, -3.0))
	for t in [[2.4, Color("f2c14e"), Color("7fd6ff")], [3.15, Color("4fb3a5"), Color("ffb3d9")]]:
		Kit.box(self, Vector3(0.6, 0.48, 0.38), Vector3(t[0], 1.05, -3.02), t[1], 0.04)
		Kit.box(self, Vector3(0.38, 0.32, 0.03), Vector3(t[0] - 0.06, 1.06, -2.82), t[2], 0.03, 0.5)
		for y in [0.98, 1.1]:
			Kit.cyl(self, 0.028, 0.028, 0.03, Vector3(t[0] + 0.22, y, -2.82), Color("3a3047"), 8).rotation.x = PI / 2
		for x in [-0.09, 0.09]:
			Kit.cyl(self, 0.007, 0.007, 0.3, Vector3(t[0] + x, 1.42, -3.02), Color("d9dbe6"), 6).rotation.z = -x * 4
	# Posters on the left wall, and a plant.
	for p in [[-1.2, Color("e2574c"), Color("f2c14e")]]:
		Kit.box(self, Vector3(0.03, 0.85, 0.62), Vector3(-3.97, 1.85, p[0]), Color("fff0cf"), 0.008)
		Kit.box(self, Vector3(0.03, 0.75, 0.52), Vector3(-3.96, 1.85, p[0]), p[1], 0.005)
		Kit.cyl(self, 0.16, 0.16, 0.02, Vector3(-3.945, 1.92, p[0]), p[2], 10).rotation.z = PI / 2
		Kit.box(self, Vector3(0.02, 0.05, 0.34), Vector3(-3.945, 1.62, p[0]), p[2], 0.004)
	Kit.cyl(self, 0.2, 0.15, 0.36, Vector3(-3.65, 0.18, 3.2), Color("d9694a"), 8)
	for i in 8:
		var leaf := Kit.box(self, Vector3(0.1, 0.7, 0.03), Vector3(-3.65, 0.65, 3.2), Color("4d9a5b").lightened(0.06 * (i % 3)), 0.012)
		leaf.rotation = Vector3(0.45, i * TAU / 8, 0)
		leaf.position += leaf.basis * Vector3(0, 0.1, 0)


func _clutter() -> void:
	# Rugs, crates of old gear, a clock, bunting and bits left on every flat surface.
	Kit.cyl(self, 1.0, 1.0, 0.016, Vector3(0.9, 0.008, 1.35), Color("a3413a"), 20)
	Kit.cyl(self, 0.84, 0.84, 0.018, Vector3(0.9, 0.009, 1.35), Color("e2b86b"), 20)
	Kit.cyl(self, 0.68, 0.68, 0.02, Vector3(0.9, 0.01, 1.35), Color("4b3566"), 20)
	for b in [[Vector3(1.88, 0.2, -3.0), 0.4, "PARTS"], [Vector3(3.6, 0.16, 0.0), 0.3, "WIRES"], [Vector3(-1.05, 0.17, 3.4), 0.32, "FRAGILE"]]:
		_crate(b[0], b[1], b[2])
	var dial := Node3D.new()
	dial.position = Vector3(-2.75, 2.2, -3.26)
	add_child(dial)
	Kit.cyl(dial, 0.27, 0.27, 0.05, Vector3.ZERO, TRIM, 18).rotation.x = PI / 2
	Kit.cyl(dial, 0.23, 0.23, 0.02, Vector3(0, 0, 0.022), Color("fff0cf"), 18).rotation.x = PI / 2
	for i in 12:
		var a := TAU * i / 12
		Kit.box(dial, Vector3(0.012, 0.035, 0.008), Vector3(sin(a) * 0.195, cos(a) * 0.195, 0.034), Color("3a2438"), 0.002).rotation.z = -a
	for h in [[0.11, 0.022, "hour"], [0.17, 0.014, "minute"]]:
		var hand := Node3D.new()
		hand.position.z = 0.04
		dial.add_child(hand)
		Kit.box(hand, Vector3(h[1], h[0], 0.008), Vector3(0, h[0] / 2, 0), Color("3a2438"), 0.003)
		clock_hands[h[2]] = hand
	# Old radios and jars above the side cabinet and on a wall shelf.
	Kit.box(self, Vector3(1.4, 0.04, 0.28), Vector3(-2.95, 1.62, -3.15), WOOD, 0.01)
	for i in 3:
		var c: Color = [Color("e2574c"), Color("4fb3a5"), Color("f2c14e")][i]
		var x := -3.42 + i * 0.44
		Kit.box(self, Vector3(0.34, 0.2, 0.16), Vector3(x, 1.74, -3.15), c, 0.03)
		Kit.cyl(self, 0.06, 0.06, 0.02, Vector3(x - 0.07, 1.74, -3.065), Color("3a2438"), 12).rotation.x = PI / 2
		Kit.box(self, Vector3(0.1, 0.05, 0.02), Vector3(x + 0.08, 1.78, -3.065), Color("fff0cf"), 0.006)
		Kit.cyl(self, 0.018, 0.018, 0.02, Vector3(x + 0.08, 1.7, -3.06), TRIM, 8).rotation.x = PI / 2
		Kit.box(self, Vector3(0.008, 0.2, 0.008), Vector3(x + 0.13, 1.92, -3.17), Color("d9dbe6"), 0.002).rotation.z = -0.35
	# Parts bins under the tool board.
	for i in 5:
		var c: Color = [Color("e2574c"), Color("f2c14e"), Color("4fb3a5"), Color("3f8ff0"), Color("8f62b5")][i]
		Kit.box(self, Vector3(0.15, 0.1, 0.13), Vector3(0.62 + i * 0.165, 1.98, -3.2), c, 0.015)
		for k in 3:
			Kit.ball(self, 0.025, Vector3(0.58 + i * 0.165 + k * 0.04, 2.04, -3.2), Color("d9dbe6"))
	Kit.box(self, Vector3(0.95, 0.03, 0.2), Vector3(0.95, 1.915, -3.2), WOOD, 0.008)
	# Bunting over the window.
	for i in 15:
		var x := -1.4 + i * 0.335
		var drop := 0.1 * absf(sin(i * PI / 5.0))
		var flag := Kit.cyl(self, 0.085, 0.0, 0.15, Vector3(x, 2.68 - drop, 3.56), [Color("e2574c"), Color("f2c14e"), Color("4fb3a5"), Color("e87fa8")][i % 4], 3)
		flag.scale.z = 0.12
	Kit.box(self, Vector3(1.0, 0.1, 0.1), Vector3(-2.52, 2.42, 3.62), TRIM, 0.02)
	Kit.ball(self, 0.055, Vector3(-2.1, 2.3, 3.5), TRIM)
	# Leaflets by the door.
	Kit.box(self, Vector3(0.03, 0.62, 0.8), Vector3(-3.965, 1.75, 2.55), WOOD, 0.01)
	for i in 5:
		Kit.box(self, Vector3(0.012, 0.18, 0.15), Vector3(-3.94, 1.9 - (i / 3) * 0.26, 2.32 + (i % 3) * 0.22), [Color("fff0cf"), Color("ffcf7a"), Color("a8e0d6")][i % 3], 0.002).rotation.x = 0.08 * (i % 3 - 1)


func _crate(at: Vector3, size: float, text: String) -> void:
	Kit.box(self, Vector3(size * 1.2, size, size), at, Color("c99258"), 0.012)
	Kit.box(self, Vector3(size * 1.22, size * 0.14, size * 1.02), at + Vector3(0, size * 0.36, 0), Color("b07c45"), 0.006)
	Kit.box(self, Vector3(size * 0.2, 0.004, size * 1.0), at + Vector3(0, size / 2, 0), Color("e8d2a0"), 0.001)
	for turn in [0.0, PI]:
		var l := Kit.label(self, text, at + Vector3(0, -size * 0.05, size * 0.503 * (1 if turn == 0.0 else -1)), size * 0.24, Color("5a3328"))
		l.rotation.y = turn


func set_clock(minutes: int) -> void:
	clock_hands.hour.rotation.z = -TAU * (minutes % 720) / 720.0
	clock_hands.minute.rotation.z = -TAU * (minutes % 60) / 60.0


func _lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("f3b784")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a793d6")
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.ssao_radius = 0.5
	env.ssao_intensity = 2.0
	env.glow_enabled = true
	env.glow_intensity = 0.35
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32, 28, 0)
	sun.light_color = Color("ffc98a")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)
	for l in [[Vector3(-0.2, 2.45, -1.7), 1.5, true], [Vector3(-1.5, 2.45, 1.5), 1.3, true], [Vector3(2.4, 2.45, 1.3), 1.1, false], [Vector3(2.6, 2.3, -1.8), 0.6, false]]:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_energy = l[1]
		o.light_color = Color("ffd09a")
		o.omni_range = 5.5
		o.shadow_enabled = l[2]
		add_child(o)
		Kit.cyl(self, 0.006, 0.006, 0.35, l[0] + Vector3(0, 0.38, 0), Color("2a2233"), 6)
		var shade := Kit.cyl(self, 0.06, 0.2, 0.16, l[0] + Vector3(0, 0.14, 0), Color("e2574c"), 10)
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bulb := Kit.ball(self, 0.06, l[0] + Vector3(0, 0.05, 0), Color("fff0b8"), 2.0)
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
