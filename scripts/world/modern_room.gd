class_name ModernRoom extends ShopRoom
## A bright, low-poly electronics store. The models come from Blender: tools/blender/store.py builds
## store.glb (the room itself) and props.glb (goods and upgrades). This script places what moves or changes.

const BLUE := Color("1f63d8")
const NAVY := Color("16243f")
const PARTS_MOVE := 2.28  ## the workroom is wider in the bigger shops, with the parts shelves on its far wall
const INSIDE := 4  ## the layer for the workroom, where neither the sun nor the shop lights reach
const YELLOW := Color("ffc22b")
## Which model lies in each parts bin, and how big.
const BIN_LOOKS := {"cell": ["battery", 0.95], "fuse": ["fuse_new", 1.5], "phone_screen": ["phone_screen", 0.6], "phone_battery": ["phoneb_xl", 0.85],
	"new_phone": ["swap_new", 0.55], "capacitor": ["tv_cap", 1.2], "hdmi": ["console_port", 1.3], "belt": ["cass_pack", 0.6], "stick": ["pad_stick", 1.2],
	"ink": ["printer_ink_0", 1.0], "watch_battery": ["watch_battery", 1.0], "propeller": ["drone_prop_cw", 0.9], "vac_brush": ["vac_side_brush", 1.0], "needle": ["deck_needle", 2.4], "save_battery": ["cart_battery", 1.5], "lens": ["cam_lens_1", 1.1], "cpu": ["pc_cpu", 1.0], "ram": ["pc_ram", 0.8], "ssd": ["pc_ssd", 0.8], "psu": ["pc_psu", 0.7], "gpu": ["pc_gpu", 0.55], "gpu_pro": ["pc_gpu_pro", 0.5]}

static var _props := {}

var _store: Node3D = preload("res://assets/store/store.glb").instantiate()
var _door: Node3D
var _white_bench: Node3D
var _place: Node3D  ## the building and street of a bigger shop; the first one is in store.glb
var _wall: float = Places.here().wall
var _lamps: Array[OmniLight3D] = []
var _sun := DirectionalLight3D.new()
var _daylight := DirectionalLight3D.new()
var _air := Environment.new()
var _flats: Array[BaseMaterial3D] = []  ## windows across the road that light up in the evening
var _street_lamps: BaseMaterial3D
## The browser version uses the simpler renderer, where every light with shadows adds up much brighter.
var _simple := RenderingServer.get_current_rendering_method() == "gl_compatibility"
var _sun_share := 0.18 if _simple else 1.0


## A copy of one model from props.glb, facing +z.
static func prop(id: String) -> MeshInstance3D:
	if _props.is_empty():
		var all: Node3D = load("res://assets/store/props.glb").instantiate()
		for m: MeshInstance3D in all.find_children("*", "MeshInstance3D", true, false):
			_props[String(m.name)] = m.mesh
		all.free()
	var mi := MeshInstance3D.new()
	mi.mesh = _props[id]
	return mi


static func put(parent: Node, id: String, at: Vector3, turn := 0.0, size := 1.0) -> MeshInstance3D:
	var mi := prop(id)
	mi.position = at
	mi.rotation.y = deg_to_rad(turn)
	mi.scale = Vector3.ONE * size
	parent.add_child(mi)
	return mi


func _shell() -> void:
	if Places.bigger():
		_move_in()
	for id in ["back_shell", "back_racks", "back_extras", "old_shelf"]:  # before they are lit, or the renderer loses count
		if _store.has_node(id):
			_store.get_node(id).layers = INSIDE
	add_child(_store)
	Kit.solid(self, Vector3(_wall + 5, 0.2, 8), Vector3((_wall - 4) / 2, -0.1, 0.2))
	Kit.solid(self, Vector3(0.8, 3.0, 0.2), Vector3(-3.65, 1.5, -3.4))  # either side of the way through to the workroom
	Kit.solid(self, Vector3(6.3, 3.0, 0.2), Vector3(0.9, 1.5, -3.4))
	for x in [-4.05, _wall + 0.05]:
		Kit.solid(self, Vector3(0.2, 3.0, 7.2), Vector3(x, 1.5, 0.2))
	var street: MeshInstance3D = _outside("street")
	street.layers = 2
	street.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in street.mesh.get_surface_count():
		var m: BaseMaterial3D = street.mesh.surface_get_material(i)
		if m.resource_name.begins_with("('6f9cc8'") or m.resource_name.begins_with("('5f8bb8'"):
			m = m.duplicate()
			m.emission_enabled = true
			m.emission = Color("ffcf7a") if "6f9cc8" in m.resource_name else Color("ffb866")
			street.set_surface_override_material(i, m)
			_flats.append(m)
		elif m.resource_name.begins_with("('fff1cc'"):
			_street_lamps = m.duplicate()
			street.set_surface_override_material(i, _street_lamps)


## The same shop in a bigger building: the old walls and street go, and the sales racks move to the new far wall.
func _move_in() -> void:
	_place = load(Places.here().model).instantiate()
	for id in ["shell", "back_shell", "front", "street"]:
		var old := _store.get_node(id)
		_store.remove_child(old)
		old.free()
	for id in ["back_shell", "back_fixtures"]:
		_place.get_node(id).layers = INSIDE
	add_child(_place)
	_store.get_node("racks").position += Places.shift()
	_store.get_node("back_racks").position.x += PARTS_MOVE
	_store.get_node("sign_wall").position = Vector3((4.0 + _wall) / 2.0, 0.1, -7.0)
	# The wing
	Kit.solid(self, Vector3(_wall - 3.8, 0.2, 4), Vector3((_wall + 4) / 2, -0.1, -5.5))
	Kit.solid(self, Vector3(_wall - 3.8, 3.0, 0.2), Vector3((_wall + 4) / 2, 1.5, -7.1))
	Kit.solid(self, Vector3(0.2, 3.0, 3.8), Vector3(_wall + 0.1, 1.5, -5.3))
	for x in Places.here().islands:
		Kit.solid(self, Vector3(1.06, 1.3, 2.06), Vector3(x, 0.65, -0.3))
	for x in Places.here().plants:
		Kit.solid(self, Vector3(0.5, 1.2, 0.5), Vector3(x, 0.6, -6.62))
	Kit.solid(self, Vector3(1.8, 1.0, 0.6), Vector3(1.84, 0.5, -6.68))
	if _wall > 11.0:  # the gaming corner
		Kit.solid(self, Vector3(2.3, 1.2, 0.6), Vector3(8.9, 0.6, -6.7))
		for x in [8.2, 9.6]:
			Kit.solid(self, Vector3(0.8, 0.6, 0.8), Vector3(x, 0.3, -5.0))
	for i in 2:
		put(self, "white_bench", Vector3([5.35, 5.0][i], 0, [-6.6, 3.3][i]), [0, 180][i])


func _outside(id: String) -> MeshInstance3D:
	return (_place if _place else _store).get_node(id)


func _front() -> void:
	Kit.solid(self, Vector3(_wall + 4.2, 3.0, 0.2), Vector3((_wall - 4) / 2, 1.5, 3.75))
	_door = _store.get_node("door")
	_door.position = Vector3(-3.01, 0, 3.7)
	door_sign_node.position = Vector3(0.49, 1.5, -0.03)
	door_sign_node.rotation.y = PI
	_door.add_child(door_sign_node)
	Kit.box(door_sign_node, Vector3(0.44, 0.2, 0.014), Vector3.ZERO, BLUE, 0.004)
	Kit.box(door_sign_node, Vector3(0.41, 0.17, 0.016), Vector3.ZERO, Color.WHITE, 0.003)
	door_sign = Kit.label(door_sign_node, "OPEN", Vector3(0, 0, 0.0095), 0.11, BLUE)
	_white_bench = put(self, "white_bench", Vector3(1.4, 0, 3.3), 180)
	put(self, "coffee_cart", COFFEE, 180)
	Kit.solid(self, Vector3(1.15, 1.3, 0.55), COFFEE + Vector3(0, 0.65, 0))
	put(self, "vending", VENDING, 90)
	Kit.solid(self, Vector3(0.75, 1.95, 0.9), VENDING + Vector3(0, 0.97, 0))


## The room behind the shop: a second workbench with its own rack, and shelves of parts that are never for sale.
func _back_room() -> void:
	var more := PARTS_MOVE if _place else 0.0
	Kit.solid(self, Vector3(6 + more, 0.2, 4), Vector3(-1.2 + more / 2, -0.1, -5.5))
	Kit.solid(self, Vector3(6 + more, 3.0, 0.2), Vector3(-1.2 + more / 2, 1.5, -7.1))
	Kit.solid(self, Vector3(0.2, 3.0, 3.8), Vector3(-4.1, 1.5, -5.3))
	Kit.solid(self, Vector3(0.2, 3.0, 3.8), Vector3(1.7 + more, 1.5, -5.3))
	Kit.solid(self, Vector3(0.5, 2.2, 2.7), Vector3(1.38 + more, 1.1, -5.2))
	Kit.solid(self, Vector3(1.0, 1.2, 0.95), Vector3(-3.5, 0.6, -6.5))
	Kit.solid(self, Vector3(3.4, 1.2, 0.8), Vector3(-0.2, 0.6, -2.85) + BACK)
	for id in ["workbench", "pegboard", "bench_tools", "stool"]:
		var copy: Node3D = _store.get_node(id).duplicate()
		copy.position += BACK
		copy.layers = INSIDE
		add_child(copy)
	Kit.solid(self, Vector3(0.5, 1.2, 0.7), Vector3(-3.76, 0.6, -4.0))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-1.2, 2.3, -5.1)
	lamp.light_energy = 0.75
	lamp.light_color = Color("fffaf0")
	lamp.omni_range = 5.5
	lamp.omni_attenuation = 0.9
	lamp.shadow_enabled = not _simple
	lamp.light_cull_mask = 1 | INSIDE
	add_child(lamp)
	if _place:
		var second := lamp.duplicate()
		second.position.x = 2.4
		second.shadow_enabled = false
		add_child(second)
	# One bin for each part. What lies in it, and the number on the front, is what you have.
	var parts := Shop.ITEMS.keys().filter(func(id: String) -> bool: return Shop.ITEMS[id].tab == "parts")
	for i in parts.size():
		_bin(parts[i], i / 6, Vector3(1.38 + more, [1.38, 1.02, 0.66, 0.3][i / 6], -6.25 + (i % 6) * 0.42))


func _bin(id: String, row: int, at: Vector3) -> void:
	var bin := prop("stock_bin_%d" % row)
	bin.layers = INSIDE
	bin.position = at
	bin.rotation.y = -PI / 2
	bin.scale = Vector3.ONE * 0.86
	var look: Array = BIN_LOOKS.get(id, ["fuse_new", 1.0])
	var pieces: Array[Node3D] = []
	for k in 4:
		var p := DeviceModels.put(bin, look[0])
		p.layers = INSIDE
		p.scale = Vector3.ONE * look[1] * 1.3
		p.rotation = Vector3(0.35, [0.5, -0.7, 1.4, 2.2][k] * 0.6, 0)
		p.position = Vector3([-0.1, 0.09, -0.02, 0.12][k], 0.05 + k * 0.025, [0.02, 0.0, -0.06, -0.09][k])
		pieces.append(p)
	var tag := Kit.label(bin, "", Vector3(0, 0.054, 0.1755), 0.039, NAVY)
	var show_count := func() -> void:
		var n: int = Shop.stock.get(id, 0)
		tag.text = "%s\n%s" % [Shop.ITEMS[id].name, "x %d" % n if n > 0 else "none left"]
		tag.modulate = NAVY if n > 0 else Color("d9302a")
		for k in 4:
			pieces[k].visible = n > k
	tag.line_spacing = -14
	Shop.changed.connect(show_count)
	tree_exiting.connect(func() -> void: Shop.changed.disconnect(show_count))
	add_child(bin)
	show_count.call()


## The bell on the counter dips when somebody taps it.
func ring_bell() -> void:
	super()
	var bell: Node3D = _store.get_node("call_bell")
	var t := create_tween()
	for i in 2:
		t.tween_property(bell, "scale", Vector3(1.05, 0.86, 1.05), 0.05)
		t.tween_property(bell, "scale", Vector3.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _counter() -> void:
	Kit.solid(self, Vector3(4.75, 1.2, 0.7), Vector3(-1.65, 0.6, -0.35))
	# Till with the day's money on it.
	var till: Node3D = _store.get_node("till")
	till.position = Vector3(-1.52, 0.94, -0.36)
	var face := Node3D.new()
	face.position.y = 0.27
	face.rotation = Vector3(-deg_to_rad(15), PI, 0)
	till.add_child(face)
	Kit.label(face, "IN THE TILL", Vector3(0, 0.085, 0.006), 0.036, Color.WHITE)
	var total := Kit.label(face, "", Vector3(0, 0.005, 0.006), 0.1, Color.WHITE)
	var show_total := func() -> void: total.text = "$%d" % Shop.cash
	Shop.changed.connect(show_total)
	tree_exiting.connect(func() -> void: Shop.changed.disconnect(show_total))
	show_total.call()
	# Card reader, facing the customer, with a light on top that the player can see too.
	var reader := put(self, "card_reader", READER)
	var tilt := Node3D.new()
	tilt.position = Vector3(0, 0.105, 0.0)
	tilt.rotation.x = -deg_to_rad(35)
	reader.add_child(tilt)
	reader_text = Kit.label(tilt, "", Vector3(0, 0.05, 0.0195), 0.026, Color("14223c"))
	reader_light = Kit.box(reader, Vector3(0.07, 0.012, 0.016), Vector3(0, 0.181, -0.052), Color.WHITE, 0.003)
	reader_shows("FIG TREE")
	# Stock computer, facing the player.
	computer.position = Vector3(0.33, 0.94, -0.3)
	computer.rotation.y = PI
	add_child(computer)
	_store.get_node("computer").reparent(computer, false)
	var s := Node3D.new()
	s.position = Vector3(0, 0.3, -0.003)
	computer.add_child(s)
	Kit.box(s, Vector3(0.455, 0.295, 0.003), Vector3.ZERO, Color("eaf1fb"), 0.001, 0.5)
	Kit.box(s, Vector3(0.455, 0.05, 0.004), Vector3(0, 0.1225, 0.001), BLUE, 0.001, 0.6)
	Kit.label(s, "STOCK & PRICES", Vector3(0, 0.1225, 0.004), 0.032, Color.WHITE)
	for i in 8:
		var at := Vector3(-0.165 + (i % 4) * 0.11, 0.035 - (i / 4) * 0.115, 0.002)
		Kit.box(s, Vector3(0.096, 0.1, 0.003), at, Color.WHITE, 0.002, 0.7)
		Kit.box(s, Vector3(0.056, 0.044, 0.003), at + Vector3(0, 0.014, 0.001), [BLUE, YELLOW, Color("ff5a4d"), Color("5ad08a"), Color("a07aff"), Color("35a7ff"), YELLOW, BLUE][i], 0.003, 0.5)
		Kit.box(s, Vector3(0.06, 0.009, 0.003), at + Vector3(0, -0.03, 0.001), Color("8f9bab"), 0.001)


func _workbench() -> void:
	Kit.solid(self, Vector3(3.4, 1.2, 0.8), Vector3(-0.2, 0.6, -2.85))


func _shelf() -> void:
	var by := Places.shift()
	_rack(Vector3(3.72, 0, 1.2) + by, 2.0, {"headphones": 1.56, "battery": 1.12, "cable": 0.68})
	_rack(Vector3(3.72, 0, -0.95) + by, 1.7, {"speakers": 1.76, "gamepad": 1.4, "keyboard": 1.04, "mouse": 0.65})
	# One block for both, a step out from the shelves. Any closer and the view seems to be inside them.
	Kit.solid(self, Vector3(0.9, 2.2, 4.15), Vector3(3.63, 1.1, 0.2) + by)


func _rack(at: Vector3, width: float, rows: Dictionary) -> void:
	for id in rows:
		_price_tag(id, at + Vector3(-0.27, rows[id] - 0.035, 0), at + Vector3(-0.04, rows[id], -width / 2 + 0.24), (width - 0.48) / 4.0)


func _price_tag(id: String, tag_at: Vector3, stock_at: Vector3, gap: float) -> void:
	super(id, tag_at, stock_at, gap)
	var tag: Node3D = stock_spots[id].tag.get_parent()
	tag.scale = Vector3(0.78, 0.78, 1.0)
	tag.get_child(0).material_override = Kit.mat(Color.WHITE, 0.15)
	tag.get_child(1).material_override = Kit.mat(BLUE, 0.1)


func _product(id: String, n: Node3D, at: Vector3) -> void:
	var k := absi(roundi((at.x + at.z) * 100.0))
	match id:
		"battery": put(n, "battery_pack", at, -90)
		"cable": put(n, "cable_pack", at, -90)
		"headphones": put(n, "headphones_box" if k % 2 == 0 else "headphones", at, -90)
		"mouse": put(n, "mouse_box_%d" % (k % 3), at, -90)
		"keyboard": put(n, "keyboard_box_%d" % (k % 3), at, -90, 0.72)
		"gamepad": put(n, "pad_box_%d" % (k % 3), at, -90)
		"speakers": put(n, "speaker_a" if k % 2 == 0 else "speaker_b", at, -90)
		"monitor": put(n, "monitor_%d" % (k % 3), at, -90)
		"tv": put(n, "tv_%d" % (Shop.day % 3), at, -90)
		"game_pc": put(n, "pc", at, -90)
		_: super(id, n, at)


func show_upgrade(id: String) -> void:
	match id:
		"monitors":
			_stand("monitor", Vector3(_wall - 0.3, 0, 2.93), 0.33)
		"tvs":
			_stand("tv", Vector3(_wall - 0.3, 0, -4.9), 0.0)
		"game_pcs":
			_stand("game_pc", Vector3(_wall - 0.3, 0, -2.75), 0.33)
		"seats":
			_white_bench.visible = false
			for x in [0.62, 2.4]:
				put(self, "sofa", Vector3(x, 0, 3.24))
		"pc_builds":
			put(self, "pc_sign", Vector3(-3.95, 2.28, -2.2), 90)
			put(self, "pc", Vector3(-3.62, 0.94, -0.36), 60, 0.9)
		"driver":
			for way in [Vector3.ZERO, BACK]:
				put(self, "power_driver", Vector3(0.56, 0.9, -2.98) + way)
		"meter":
			for way in [Vector3.ZERO, BACK]:
				put(self, "meter", Vector3(0.83, 0.9, -2.97) + way, 8)
		"helper":
			put(self, "desk", SAM_DESK, 90)
			Kit.solid(self, Vector3(0.7, 1.2, 1.2), SAM_DESK + Vector3(0, 0.6, 0))
			put(self, "desk_chair", SAM_DESK + Vector3(0.42, 0, 0.86), 200)
		"helper_2":
			put(self, "desk", RAY_DESK, 180)
			Kit.solid(self, Vector3(1.2, 1.2, 0.7), RAY_DESK + Vector3(0, 0.6, 0))
		"lamp":
			for way in [Vector3.ZERO, BACK]:
				put(self, "mag_lamp", Vector3(1.4, 0.9, -2.98) + way)
		"swivel":
			for way in [Vector3.ZERO, BACK]:
				put(self, "swivel_mat", Vector3(-0.14, 0.9025, -2.85) + way)
		"express":
			put(self, "express_cart", Vector3(-1.2, 0, -3.66), 180)
			Kit.solid(self, Vector3(0.55, 1.2, 0.4), Vector3(-1.2, 0.6, -3.64))
		"parts_wall":
			put(self, "parts_wall", Vector3(0.5, 0, -3.42), 180)
			Kit.solid(self, Vector3(1.12, 1.2, 0.3), Vector3(0.5, 0.6, -3.57))
		"lockers":
			var bin: Node3D = _store.get_node("bin")
			bin.position.x = 1.86
			put(self, "lockers", LOCKERS)
			Kit.solid(self, Vector3(0.94, 1.4, 0.5), LOCKERS + Vector3(0, 0.7, 0))
			for i in 4:
				locker_doors.append(put(self, "locker_door", locker_shelf(i) + Vector3(-0.18, 0.253, 0.225)))
		"screen_press":
			put(self, "press", press_spot(), 90 if _place else -90)
			Kit.solid(self, Vector3(0.62, 1.7, 0.74), press_spot() + Vector3(0, 0.85, 0))
		_: super(id)


## A low cabinet by the far wall, for the big things customers can buy.
func _stand(id: String, at: Vector3, gap: float) -> void:
	put(self, "monitor_stand", at, -90)
	Kit.solid(self, Vector3(0.6, 1.2, 1.2), at + Vector3(0, 0.6, 0))
	_price_tag(id, at + Vector3(-0.265, 0.8, 0), at + Vector3(-0.02, 0.915, -gap), gap)
	show_stock()


func _cabinet(at: Vector3, _colour: Color, _trim: Color, _title: String) -> void:
	var which := CABINETS.find(at)
	var c := put(self, "arcade_%d" % which, at + Vector3(0.1, 0, 0), 90)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.62, 0.5)
	var screen := MeshInstance3D.new()
	screen.mesh = quad
	var look := ShaderMaterial.new()
	look.shader = preload("res://scripts/world/arcade_screen.gdshader")
	look.set_shader_parameter("game", which)
	look.set_shader_parameter("tint", [Color("7ff0e0"), YELLOW, Color("ff8a3d"), Color("ff5fa2")][which])
	screen.material_override = look
	screen.position = Vector3(0, 1.285, 0.092)
	screen.rotation.x = -0.223
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(screen)
	screens.append(screen)
	Kit.solid(self, Vector3(0.85, 1.9, 0.82), at + Vector3(0.1, 0.95, 0))


func _decor() -> void:
	Kit.solid(self, Vector3(1.75, 1.2, 0.6), Vector3(2.72, 0.6, -3.0))
	day_book.position = Vector3(2.86, 1.13, -3.0)
	add_child(day_book)
	put(day_book, "day_book", Vector3.ZERO)


func _clutter() -> void:
	var dial := Node3D.new()
	dial.position = Vector3(-2.75, 2.32, -3.238)
	add_child(dial)
	for h in [[0.12, 0.02, "hour"], [0.17, 0.012, "minute"]]:
		var hand := Node3D.new()
		dial.add_child(hand)
		Kit.box(hand, Vector3(h[1], h[0], 0.006), Vector3(0, h[0] / 2 - 0.02, 0.004), NAVY, 0.002)
		clock_hands[h[2]] = hand
	Kit.cyl(dial, 0.014, 0.014, 0.02, Vector3(0, 0, 0.005), Color("ff5a4d"), 10).rotation.x = PI / 2


## The door opens for anyone walking through it.
func _process(delta: float) -> void:
	super(delta)
	var open := false
	for p: Customer in get_tree().get_nodes_in_group("people"):
		if p.walking and absf(p.global_position.x + 2.52) < 0.9 and p.global_position.z > 2.7 and p.global_position.z < 5.4:
			open = true
	_door.rotation.y = lerp_angle(_door.rotation.y, -1.75 if open else 0.0, minf(1.0, delta * (9.0 if open else 4.0)))


## Light follows the day: clear mornings, a warm late afternoon, and dark outside by closing time.
func set_clock(minutes: int) -> void:
	super(minutes)
	var t := clampf((minutes - 540) / 560.0, 0.0, 1.0)
	t *= t
	var night := smoothstep(1090.0, 1200.0, minutes)
	_sun.light_color = Color("fff3dc").lerp(Color("ffb070"), t)
	_sun.light_energy = lerpf(0.95, 0.85, t) * _sun_share * (1.0 - night)
	_sun.rotation_degrees = Vector3(lerpf(-42, -24, t), lerpf(34, 14, t), 0)
	_daylight.light_color = Color("fff6e6").lerp(Color("ffa877"), t).lerp(Color("6f86d6"), night)
	_daylight.light_energy = lerpf(lerpf(1.0, 0.6, t), 0.16, night)
	var sky := Color("a9d6f7").lerp(Color("e9a78c"), t).lerp(Color("1c2750"), night)
	_air.background_color = sky
	_air.fog_light_color = sky
	_air.ambient_light_energy = lerpf(0.66, 0.5, night)
	for l in _lamps:
		l.light_energy = lerpf(0.5, 0.62, night)
	for m in _flats:
		m.emission_energy_multiplier = 0.85 * night
	if _street_lamps:
		_street_lamps.emission_energy_multiplier = lerpf(0.45, 2.2, night)


func _lights() -> void:
	_air.background_mode = Environment.BG_COLOR
	_air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_air.ambient_light_color = Color("d9e4f7")
	_air.ambient_light_energy = 0.66
	_air.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_air.fog_enabled = true
	_air.fog_mode = Environment.FOG_MODE_DEPTH
	_air.fog_depth_begin = 14.0
	_air.fog_depth_end = 60.0
	_air.fog_density = 0.6
	_air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_air.ssao_enabled = not _simple
	_air.ssao_radius = 0.6
	_air.ssao_intensity = 2.2
	_air.ssil_enabled = true
	_air.ssil_intensity = 0.8
	_air.ssr_enabled = true
	_air.ssr_max_steps = 48
	_air.glow_enabled = true
	_air.glow_intensity = 0.35
	_air.glow_hdr_threshold = 1.1
	var we := WorldEnvironment.new()
	we.environment = _air
	add_child(we)
	_sun.shadow_enabled = true
	_sun.shadow_blur = 1.0
	_sun.light_cull_mask = 1
	_sun.directional_shadow_max_distance = 20.0
	add_child(_sun)
	_daylight.rotation_degrees = Vector3(-42, 150, 0)
	_daylight.light_cull_mask = 2
	add_child(_daylight)
	for l in [[Vector3(-0.4, 2.3, -1.6), true], [Vector3(-1.8, 2.3, 1.6), true], [Vector3(2.1, 2.3, 1.6), false], [Vector3(2.4, 2.3, -1.6), false]] + _more_lamps():
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_energy = 0.5
		o.light_color = Color("fffaf0")
		o.omni_range = 6.0
		o.omni_attenuation = 0.9
		o.shadow_enabled = l[1] and not _simple
		o.light_cull_mask = 1
		add_child(o)
		_lamps.append(o)
	set_clock(480)


## One lamp for about every four meters of extra floor.
func _more_lamps() -> Array:
	var more := []
	if _place:
		var x := 6.0
		while x < _wall:
			for z in [1.6, -1.6, -5.2]:
				more.append([Vector3(x, 2.3, z), false])
			x += 4.0
	return more
