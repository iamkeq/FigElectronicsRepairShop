class_name SyntyRoom extends ShopRoom
## The same shop with the same floor plan, furnished with Synty models. Small things the
## packs don't have (tools, signs, price tags) are still built from Kit shapes.

const TEAL := Color("63a89c")
const PINE := Color("e2b184")
const DARK := Color("8a5a44")
const CREAM := Color("fff0cf")

var _brick := Art.surface("PolygonShops_Building_Brick_White_01", TEAL, 2.4)
var _panel := Art.surface("PolygonShops_Building_Wood_02", Color("b57f5c"), 1.5)
var _trim_wood := Art.surface("PolygonShops_Building_Wood_02", Color("80543f"), 1.3)
var _pale := Art.surface("PolygonShops_Building_Wood_02", PINE, 1.2)
var _bench_seats: Node3D


func _shell() -> void:
	var boards := Art.surface("PolygonShops_Building_Wood_02", Color("c08a62"), 2.6, 0.6)
	var tiles := Art.surface("PolygonShops_Building_Tile_05", Color("e8d6bd"), 1.9, 0.45)
	Art.slab(self, Vector3(8.2, 0.1, 3.3), Vector3(0, -0.05, -1.75), boards)
	Art.slab(self, Vector3(8.2, 0.1, 4.0), Vector3(0, -0.05, 1.88), tiles)
	Art.slab(self, Vector3(8.0, 0.012, 0.07), Vector3(0, 0.004, -0.11), _trim_wood, 0.004)
	Kit.solid(self, Vector3(9, 0.2, 8), Vector3(0, -0.1, 0.2))
	Art.slab(self, Vector3(8.2, 0.1, 7.3), Vector3(0, 3.05, 0.2), Art.surface("PolygonShops_Building_Texture_02", Color("cdb79f"), 3.0))
	for z in [-2.4, -0.6, 1.2, 3.0]:
		Art.slab(self, Vector3(8.0, 0.18, 0.2), Vector3(0, 2.93, z), _trim_wood, 0.02)
		for x in [-3.93, 3.93]:
			Art.slab(self, Vector3(0.12, 0.3, 0.26), Vector3(x, 2.8, z), _trim_wood, 0.03)
	_wall(Vector3(0, 0, -3.3), 8.2, 0.0)
	Kit.solid(self, Vector3(8.2, 3.0, 0.2), Vector3(0, 1.5, -3.4))
	for x in [-4.0, 4.0]:
		_wall(Vector3(x, 0, 0.2), 7.2, -signf(x) * PI / 2)
		Kit.solid(self, Vector3(0.2, 3.0, 7.2), Vector3(signf(x) * 4.05, 1.5, 0.2))


## Painted brick over wood panelling, facing the way "turn" points.
func _wall(at: Vector3, width: float, turn: float) -> void:
	var n := Node3D.new()
	n.position = at
	n.rotation.y = turn
	add_child(n)
	Art.slab(n, Vector3(width, 3.0, 0.1), Vector3(0, 1.5, -0.05), _brick)
	Art.slab(n, Vector3(width, 0.92, 0.03), Vector3(0, 0.46, 0.012), _panel, 0.004)
	Art.slab(n, Vector3(width, 0.16, 0.055), Vector3(0, 0.08, 0.022), _trim_wood, 0.012)
	Art.slab(n, Vector3(width, 0.03, 0.075), Vector3(0, 0.165, 0.02), _trim_wood, 0.01)
	Art.slab(n, Vector3(width, 0.07, 0.06), Vector3(0, 0.93, 0.025), _trim_wood, 0.014)
	Art.slab(n, Vector3(width, 0.025, 0.09), Vector3(0, 0.972, 0.03), _trim_wood, 0.008)
	Art.slab(n, Vector3(width, 0.12, 0.05), Vector3(0, 2.84, 0.02), _trim_wood, 0.014)
	var count := int(width / 0.62)
	for i in count + 1:
		var x := (i - count / 2.0) * width / count
		Art.slab(n, Vector3(0.075, 0.74, 0.03), Vector3(x, 0.54, 0.03), _trim_wood, 0.008)
		if i < count:
			Art.slab(n, Vector3(width / count - 0.17, 0.56, 0.022), Vector3(x + width / count / 2, 0.54, 0.024), _panel, 0.01)


func _front() -> void:
	var z := 3.7
	Kit.solid(self, Vector3(8.2, 3.0, 0.2), Vector3(0, 1.5, z + 0.05))
	for w in [[0.95, -3.55], [0.45, -1.75], [0.65, 3.7]]:
		Art.slab(self, Vector3(w[0], 3.0, 0.12), Vector3(w[1], 1.5, z), _brick)
	Art.slab(self, Vector3(1.15, 0.6, 0.12), Vector3(-2.52, 2.7, z), _brick)
	Art.slab(self, Vector3(4.95, 0.5, 0.12), Vector3(0.93, 2.75, z), _brick)
	Art.slab(self, Vector3(4.95, 0.75, 0.12), Vector3(0.93, 0.375, z), _panel)
	Art.slab(self, Vector3(4.95, 0.16, 0.06), Vector3(0.93, 0.08, z - 0.07), _trim_wood, 0.012)
	for i in 9:
		Art.slab(self, Vector3(0.07, 0.54, 0.03), Vector3(-1.5 + i * 0.608, 0.44, z - 0.07), _trim_wood, 0.008)
	Art.slab(self, Vector3(5.1, 0.07, 0.3), Vector3(0.93, 0.77, z - 0.08), _pale, 0.015)
	Art.slab(self, Vector3(5.05, 0.09, 0.2), Vector3(0.93, 2.5, z), _trim_wood, 0.015)
	for x in [-1.52, 0.1, 1.75, 3.38]:
		Art.slab(self, Vector3(0.08, 1.75, 0.18), Vector3(x, 1.64, z), _trim_wood, 0.015)
	Art.slab(self, Vector3(4.9, 0.045, 0.1), Vector3(0.93, 2.12, z), _trim_wood, 0.01)
	Kit.box(self, Vector3(4.9, 1.7, 0.01), Vector3(0.93, 1.64, z + 0.02), Color(0.75, 0.93, 1.0, 0.1), 0.001)
	# Door: a glazed shopfront door with a window above it.
	for x in [-3.075, -1.965]:
		Art.slab(self, Vector3(0.1, 2.42, 0.2), Vector3(x, 1.21, z), _trim_wood, 0.015)
	for y in [2.02, 2.4]:
		Art.slab(self, Vector3(1.2, 0.08, 0.2), Vector3(-2.52, y, z), _trim_wood, 0.015)
	Art.tint(Art.stand(self, "SM_Bld_Shopfront_Door_05", Vector3(-2.52, 0.0, z), 180, Vector3(1.0, 1.0, 1.0)), Color("e58a78"))
	Kit.box(self, Vector3(1.0, 0.32, 0.01), Vector3(-2.52, 2.21, z), Color(0.75, 0.93, 1.0, 0.16), 0.001)
	door_sign_node.position = Vector3(-2.52, 1.56, z - 0.09)
	door_sign_node.rotation.y = PI
	add_child(door_sign_node)
	Kit.box(door_sign_node, Vector3(0.5, 0.24, 0.02), Vector3.ZERO, Color("3a2a33"), 0.012)
	Kit.box(door_sign_node, Vector3(0.45, 0.19, 0.022), Vector3(0, 0, 0.001), CREAM, 0.008)
	for x in [-0.12, 0.12]:
		Kit.box(door_sign_node, Vector3(0.006, 0.22, 0.004), Vector3(x * 0.55, 0.21, 0), Color("6b5a52"), 0.001).rotation.z = x * 4.2
	door_sign = Kit.label(door_sign_node, "OPEN", Vector3(0, 0, 0.014), 0.13, Color("2c8a63"))
	for p in [["SM_Bld_Window_Poster_Inside_05", -1.25, 1.15], ["SM_Bld_Window_Poster_Inside_01", 3.0, 1.2], ["SM_Bld_Window_Poster_Inside_04", 2.6, 1.08]]:
		Art.stand(self, p[0], Vector3(p[1], p[2], z - 0.02), 180)
	_street()
	_bench_seats = Art.stand(self, "SM_Prop_Bench_04", Vector3(1.4, 0, 3.28), 180, Vector3(1.35, 0.95, 0.75))
	Art.stand(self, "SM_Prop_Shop_Mat_02", Vector3(-2.52, 0.0, 2.95), 0, Vector3(0.62, 1, 0.85))


func _street() -> void:
	var n := Node3D.new()
	n.position.y = -0.14
	add_child(n)
	Art.slab(n, Vector3(40, 0.1, 3.4), Vector3(0, -0.05, 5.55), Art.surface("PolygonShops_Building_Tile_02", Color("d8cfc6"), 2.0))
	Art.slab(n, Vector3(40, 0.1, 0.22), Vector3(0, -0.05, 7.3), Art.surface("PolygonShops_Building_Concrete_01", Color("e8e4de"), 2.0))
	Art.slab(n, Vector3(40, 0.1, 6.6), Vector3(0, -0.17, 10.6), Art.surface("PolygonShops_Building_Carpet_02", Color("b9bcc9"), 3.0))
	for i in 9:
		Kit.box(n, Vector3(1.5, 0.01, 0.12), Vector3(-14 + i * 3.6, -0.115, 10.6), Color("f3e7c4"), 0.002)
	Art.slab(n, Vector3(40, 0.1, 2.6), Vector3(0, -0.05, 15.1), Art.surface("PolygonShops_Building_Tile_02", Color("d8cfc6"), 2.0))
	var x := -23.2
	for row in [["SM_Bld_Apartment_Door_02", "SM_Bld_Apartment_01"], ["SM_Bld_Shop_04", "SM_Bld_Apartment_02"], ["SM_Bld_Shop_02", "SM_Bld_Apartment_01"], ["SM_Bld_Apartment_Door_01", "SM_Bld_Apartment_02"], ["SM_Bld_Shop_05", "SM_Bld_Apartment_01"], ["SM_Bld_Shop_04", "SM_Bld_Apartment_02"], ["SM_Bld_Shop_06", "SM_Bld_Apartment_01"], ["SM_Bld_Apartment_Door_02", "SM_Bld_Apartment_02"], ["SM_Bld_Shop_02", "SM_Bld_Apartment_01"], ["SM_Bld_Shop_05", "SM_Bld_Apartment_02"]]:
		Art.stand(n, row[0], Vector3(x, 0, 19.0), 180)
		for floor_no in 2:
			Art.stand(n, row[1], Vector3(x, 3.0 + floor_no * 3.0, 19.0), 180)
		x += 5.1
	Art.stand(n, "SM_Veh_Car_Taxi_01", Vector3(-4.6, -0.12, 8.6), 90)
	Art.stand(n, "SM_Veh_Car_Small_01", Vector3(3.9, -0.12, 8.6), 90)
	Art.tint(Art.stand(n, "SM_Veh_Car_Van_01", Vector3(-0.6, -0.12, 12.6), -90), Color("ffb0a0"))
	for t in [Vector3(-1.0, 0, 6.7), Vector3(7.2, 0, 6.6), Vector3(2.0, 0, 14.6), Vector3(-7.5, 0, 14.6)]:
		Art.stand(n, "SM_Generic_Tree_01", t, t.x * 40.0, 1.25)
	Art.stand(n, "SM_Prop_LightPole_Base_02", Vector3(1.75, 0, 6.85), 0, 0.8)
	Art.stand(n, "SM_Prop_Hydrant_01", Vector3(-3.7, 0, 6.75), 0, 0.8)
	Art.stand(n, "SM_Prop_Trashbin_01", Vector3(3.0, 0, 6.75), 0, 0.85)
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.layers = 2
	# The sun comes in through the window, so the far side of the street gets its own light.
	var day := DirectionalLight3D.new()
	day.rotation_degrees = Vector3(-40, 155, 0)
	day.light_color = Color("ffe3bd")
	day.light_energy = 1.25
	day.light_cull_mask = 2
	add_child(day)


func _counter() -> void:
	for x in [-2.83, -0.48]:
		Art.put(self, "SM_Prop_Mall_Kiosk_Cafe_01", Vector3(x, 0, -0.35), 0, Vector3(1.049, 1.028, 0.86))
	Kit.solid(self, Vector3(4.75, 1.2, 0.7), Vector3(-1.65, 0.6, -0.35))
	# Work mat where devices are handed over.
	Kit.box(self, Vector3(0.78, 0.008, 0.52), Vector3(-0.6, 0.944, -0.35), Color("24655a"), 0.003)
	Kit.box(self, Vector3(0.72, 0.009, 0.46), Vector3(-0.6, 0.9445, -0.35), Color("2f8573"), 0.003)
	Art.stand(self, "SM_Prop_Shop_Cash_Register_02", Vector3(-1.5, 0.94, -0.36), 180, 0.72)
	Art.stand(self, "SM_Prop_Shop_Payment_Terminal_01", Vector3(-1.12, 0.94, -0.14), 15, 0.8)
	Art.stand(self, "SM_Prop_Cafe_CoffeeCup_01", Vector3(-0.08, 0.94, -0.57), 0, 1.0)
	Art.stand(self, "SM_Prop_Cafe_Tip_Jar_01", Vector3(-1.15, 0.94, -0.52), 0, 0.8)
	Art.stand(self, "SM_Prop_Shop_Scanner_01_Stand_01", Vector3(-1.98, 0.94, -0.4), 180, 0.9)
	# Bell.
	Kit.cyl(self, 0.052, 0.062, 0.02, Vector3(-0.12, 0.95, -0.14), Color("3a2a33"), 14)
	Kit.cyl(self, 0.022, 0.048, 0.03, Vector3(-0.12, 0.977, -0.14), Color("f0c25a"), 14, 0.0, 0.5)
	Kit.cyl(self, 0.008, 0.008, 0.016, Vector3(-0.12, 0.998, -0.14), Color("f0c25a"), 8, 0.0, 0.5)
	# Business cards and a leaflet holder.
	Art.stand(self, "SM_Prop_Cafe_Menu_Board_01", Vector3(-2.4, 0.94, -0.18), 0, 1.0)
	for i in 4:
		Kit.box(self, Vector3(0.09, 0.004, 0.055), Vector3(-2.12 + i * 0.002, 0.943 + i * 0.004, -0.15), CREAM.darkened(0.04 * (i % 2)), 0.001).rotation.y = 0.05 * i
	# Computer, facing the player.
	computer.position = Vector3(0.33, 0.94, -0.3)
	computer.rotation.y = PI
	add_child(computer)
	Art.stand(computer, "SM_Prop_Computer_Monitor_08", Vector3(0, 0, 0.0), 0, 0.95)
	Art.stand(computer, "SM_Prop_Computer_Keyboard_03", Vector3(-0.02, 0, 0.23), 0, 0.72)
	Art.stand(computer, "SM_Prop_Computer_Mouse_01", Vector3(0.23, 0, 0.23), 180, 0.8)
	_shop_screen(computer)


func _shop_screen(n: Node3D) -> void:
	var s := Node3D.new()
	s.position = Vector3(0, 0.297, 0.052)
	n.add_child(s)
	Kit.box(s, Vector3(0.4, 0.31, 0.004), Vector3.ZERO, Color("1b4f63"), 0.002, 0.5)
	Kit.box(s, Vector3(0.4, 0.05, 0.005), Vector3(0, 0.13, 0.001), Color("f2c14e"), 0.001, 0.5)
	Kit.label(s, "STOCK & PRICES", Vector3(0, 0.13, 0.005), 0.034, Color("3a2438"))
	for i in 6:
		var at := Vector3(-0.125 + (i % 3) * 0.125, 0.045 - (i / 3) * 0.115, 0.002)
		Kit.box(s, Vector3(0.105, 0.095, 0.004), at, Color("e9f4ee"), 0.004, 0.45)
		Kit.box(s, Vector3(0.05, 0.04, 0.004), at + Vector3(0, 0.014, 0.002), [Color("e2574c"), Color("4fb3a5"), Color("8f62b5"), Color("f2994e"), Color("3f8ff0"), Color("e87fa8")][i], 0.004, 0.4)
		Kit.box(s, Vector3(0.07, 0.01, 0.003), at + Vector3(0, -0.028, 0.002), Color("4b5a66"), 0.001)


func _workbench() -> void:
	for x in [-1.055, 0.655]:
		Art.put(self, "SM_Prop_Shop_Table_07", Vector3(x, 0, -2.86), 0, Vector3(0.914, 1.014, 0.96))
	Kit.solid(self, Vector3(3.4, 1.2, 0.8), Vector3(-0.2, 0.6, -2.85))
	Kit.box(self, Vector3(1.54, 0.008, 0.77), Vector3(-0.17, 0.898, -2.85), Color("205c52"), 0.003)
	Kit.box(self, Vector3(1.48, 0.009, 0.71), Vector3(-0.17, 0.8985, -2.85), Color("2f8573"), 0.003)
	var line := Color("4aa390")
	for i in 14:
		Kit.box(self, Vector3(0.003, 0.001, 0.7), Vector3(-0.85 + i * 0.105, 0.9033, -2.85), line if i % 2 == 0 else Color("3a9280"), 0.0002)
	for i in 7:
		Kit.box(self, Vector3(1.47, 0.001, 0.003), Vector3(-0.17, 0.9032, -3.165 + i * 0.105), line if i % 2 == 0 else Color("3a9280"), 0.0002)
	# Rack for devices waiting to be fixed.
	Art.slab(self, Vector3(3.0, 0.05, 0.42), Vector3(-0.2, 1.5, -3.08), _pale, 0.012)
	Art.slab(self, Vector3(3.0, 0.07, 0.03), Vector3(-0.2, 1.47, -2.875), _trim_wood, 0.008)
	for x in [-1.6, -0.67, 0.27, 1.2]:
		Kit.box(self, Vector3(0.035, 0.24, 0.03), Vector3(x, 1.36, -3.27), Color("3b3f4a"), 0.006, 0.0, 0.3)
		Kit.box(self, Vector3(0.03, 0.03, 0.36), Vector3(x, 1.46, -3.09), Color("3b3f4a"), 0.006, 0.0, 0.3)
		Kit.box(self, Vector3(0.026, 0.026, 0.34), Vector3(x, 1.37, -3.16), Color("3b3f4a"), 0.005, 0.0, 0.3).rotation.x = -0.75
	_pegboard()
	_desk_lamp(Vector3(-1.5, 0.9, -3.02))
	_solder_station(Vector3(1.16, 0.9, -3.0))
	Art.stand(self, "SM_Prop_Computer_Modem_01", Vector3(-1.62, 0.9, -2.68), 20, 0.9)
	Art.stand(self, "SM_Prop_Bar_Stool_03", Vector3(-1.45, 0, -2.05), 0, 0.85)


func _pegboard() -> void:
	Art.slab(self, Vector3(3.1, 0.8, 0.03), Vector3(-0.2, 2.3, -3.27), _pale, 0.006)
	for y in [1.9, 2.7]:
		Art.slab(self, Vector3(3.18, 0.05, 0.05), Vector3(-0.2, y, -3.265), _trim_wood, 0.01)
	for x in [-1.77, 1.37]:
		Art.slab(self, Vector3(0.05, 0.85, 0.05), Vector3(x, 2.3, -3.265), _trim_wood, 0.01)
	var spots := MultiMesh.new()
	spots.transform_format = MultiMesh.TRANSFORM_3D
	var hole := QuadMesh.new()
	hole.size = Vector2(0.011, 0.011)
	spots.mesh = hole
	spots.instance_count = 40 * 10
	for i in spots.instance_count:
		spots.set_instance_transform(i, Transform3D(Basis(), Vector3(-1.72 + (i % 40) * 0.078, 1.95 + (i / 40) * 0.078, -3.2535)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = spots
	mi.material_override = Kit.mat(Color("7a5238"))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var z := -3.225
	var steel := Color("c3c8d2")
	for i in 5:
		_driver(Vector3(-1.62 + i * 0.13, 2.48, z), [Color("e2574c"), Color("f2c14e"), Color("3f8ff0"), Color("4cc26a"), Color("e2574c")][i], 0.16 + 0.02 * (i % 3), i % 2 == 0)
	for i in 4:
		_spanner(Vector3(-0.9 + i * 0.1, 2.36, z), 0.3 - i * 0.04)
	_pliers(Vector3(-0.38, 2.35, z), Color("e2574c"))
	_pliers(Vector3(-0.2, 2.35, z), Color("3f8ff0"))
	# Hammer and handsaw.
	Art.slab(self, Vector3(0.032, 0.32, 0.026), Vector3(0.0, 2.27, z), _pale, 0.008)
	Kit.box(self, Vector3(0.15, 0.048, 0.044), Vector3(0.0, 2.45, z), Color("5b606c"), 0.01, 0.0, 0.4)
	# Rolls of tape and wire.
	for r in [[0.24, 2.5, "3f8ff0"], [0.24, 2.27, "2a2a33"], [0.45, 2.5, "e2574c"], [0.45, 2.27, "f2c14e"]]:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.045
		ring.outer_radius = 0.085
		ring.rings = 14
		ring.ring_segments = 6
		var t := Kit.add(self, Kit.flat(ring), Vector3(r[0], r[1], z), Kit.mat(Color(r[2])))
		t.rotation.x = PI / 2
		t.scale.y = 1.5
	Kit.box(self, Vector3(0.02, 0.02, 0.04), Vector3(0.24, 2.55, z - 0.01), steel, 0.004, 0.0, 0.4)
	# Drawers of small parts.
	Kit.box(self, Vector3(0.62, 0.62, 0.15), Vector3(1.0, 2.29, -3.18), Color("4a5568"), 0.012)
	for i in 20:
		var at := Vector3(0.77 + (i % 4) * 0.152, 2.06 + (i / 4) * 0.115, -3.1)
		Kit.box(self, Vector3(0.138, 0.1, 0.02), at, [Color("cfe3ea"), Color("bcd6df"), Color("dcebf0")][i % 3], 0.006)
		Kit.box(self, Vector3(0.05, 0.012, 0.016), at + Vector3(0, -0.02, 0.012), Color("4a5568"), 0.003)
		Kit.box(self, Vector3(0.07, 0.028, 0.004), at + Vector3(0, 0.02, 0.01), [Color("f2c14e"), CREAM, Color("e87f6a"), Color("8fd0c4")][(i * 7) % 4], 0.001)


func _driver(at: Vector3, colour: Color, blade: float, cross: bool) -> void:
	Kit.cyl(self, 0.017, 0.022, 0.1, at, colour, 8)
	Kit.cyl(self, 0.021, 0.017, 0.018, at + Vector3(0, 0.058, 0), colour.darkened(0.25), 8)
	Kit.cyl(self, 0.013, 0.013, 0.014, at + Vector3(0, -0.056, 0), Color("2a2a33"), 8)
	Kit.cyl(self, 0.006, 0.006, blade, at + Vector3(0, -0.06 - blade / 2, 0), Color("c3c8d2"), 6, 0.0, 0.4)
	Kit.box(self, Vector3(0.016 if not cross else 0.01, 0.018, 0.005), at + Vector3(0, -0.06 - blade, 0), Color("8d93a0"), 0.001, 0.0, 0.4)


func _spanner(at: Vector3, length: float) -> void:
	var steel := Color("b4bac6")
	Kit.box(self, Vector3(0.022, length, 0.01), at, steel, 0.004, 0.0, 0.4)
	Kit.cyl(self, 0.024, 0.024, 0.013, at + Vector3(0, -length / 2, 0), steel, 8, 0.0, 0.4).rotation.x = PI / 2
	Kit.cyl(self, 0.012, 0.012, 0.0135, at + Vector3(0, -length / 2, 0.0008), Color("7a5238"), 6).rotation.x = PI / 2
	for x in [-1, 1]:
		var jaw := Kit.box(self, Vector3(0.014, 0.045, 0.013), at + Vector3(x * 0.017, length / 2 + 0.012, 0), steel, 0.004, 0.0, 0.4)
		jaw.rotation.z = x * 0.25


func _pliers(at: Vector3, colour: Color) -> void:
	for x in [-1, 1]:
		var grip := Kit.box(self, Vector3(0.022, 0.17, 0.018), at + Vector3(x * 0.032, -0.09, 0), colour, 0.008)
		grip.rotation.z = x * 0.16
		var jaw := Kit.box(self, Vector3(0.017, 0.085, 0.015), at + Vector3(x * 0.011, 0.055, 0), Color("8d93a0"), 0.005, 0.0, 0.4)
		jaw.rotation.z = x * 0.08
	Kit.cyl(self, 0.021, 0.021, 0.022, at + Vector3(0, 0.005, 0), Color("6d7380"), 8, 0.0, 0.4).rotation.x = PI / 2


func _desk_lamp(at: Vector3) -> void:
	var red := Color("d9493f")
	Kit.cyl(self, 0.085, 0.1, 0.025, at + Vector3(0, 0.0125, 0), red, 14)
	Kit.cyl(self, 0.02, 0.026, 0.03, at + Vector3(0, 0.04, 0), Color("3b3f4a"), 10)
	for a in [[Vector3(-0.045, 0.17, 0), 0.32, 0.26], [Vector3(0.0, 0.375, 0.03), -0.75, 0.24]]:
		for z in [-0.012, 0.012]:
			var arm := Kit.box(self, Vector3(0.009, a[2], 0.009), at + a[0] + Vector3(0, 0, z), Color("c3c8d2"), 0.002, 0.0, 0.4)
			arm.rotation.z = a[1]
	Kit.ball(self, 0.02, at + Vector3(-0.085, 0.295, 0), Color("3b3f4a"))
	var head := Node3D.new()
	head.position = at + Vector3(0.1, 0.44, 0.03)
	head.rotation = Vector3(0.35, 0, 0.45)
	add_child(head)
	Kit.cyl(head, 0.035, 0.045, 0.05, Vector3(0, 0.05, 0), red.darkened(0.15), 12)
	Kit.cyl(head, 0.045, 0.1, 0.09, Vector3(0, -0.02, 0), red, 12)
	Kit.cyl(head, 0.085, 0.085, 0.006, Vector3(0, -0.064, 0), Color("fff2c4"), 12, 1.6)


func _solder_station(at: Vector3) -> void:
	Kit.box(self, Vector3(0.17, 0.12, 0.15), at + Vector3(0, 0.06, 0), Color("39404e"), 0.012)
	Kit.box(self, Vector3(0.15, 0.1, 0.01), at + Vector3(0, 0.06, 0.076), Color("2c7fb8"), 0.004)
	Kit.box(self, Vector3(0.07, 0.034, 0.004), at + Vector3(-0.028, 0.08, 0.082), Color("0e1a1c"), 0.002)
	Kit.label(self, "350", at + Vector3(-0.028, 0.08, 0.085), 0.03, Color("ff7a4a"))
	Kit.cyl(self, 0.017, 0.019, 0.014, at + Vector3(0.045, 0.08, 0.086), Color("e9e4d8"), 12).rotation.x = PI / 2
	for x in [-0.045, -0.02]:
		Kit.cyl(self, 0.007, 0.007, 0.008, at + Vector3(x, 0.036, 0.083), Color("f2c14e"), 8).rotation.x = PI / 2
	Kit.box(self, Vector3(0.075, 0.018, 0.13), at + Vector3(0.16, 0.009, 0.02), Color("39404e"), 0.006)
	var coil := Kit.cyl(self, 0.026, 0.02, 0.13, at + Vector3(0.16, 0.075, 0.03), Color("aab0bc"), 10, 0.0, 0.4)
	coil.rotation.x = 0.7
	var iron := Kit.cyl(self, 0.014, 0.012, 0.13, at + Vector3(0.16, 0.14, 0.09), Color("2c7fb8"), 8)
	iron.rotation.x = 0.7


func _shelf() -> void:
	_rack(Vector3(3.72, 0, 1.2), 2.0, {"headphones": 1.56, "battery": 1.12, "cable": 0.68})
	_rack(Vector3(3.72, 0, -0.95), 1.7, {"speakers": 1.76, "gamepad": 1.4, "keyboard": 1.04, "mouse": 0.65})


func _rack(at: Vector3, width: float, rows: Dictionary) -> void:
	Art.put(self, "SM_Prop_Shop_Shelf_01", Vector3(4.09, 0, at.z - width / 2), -90, Vector3(width / 2.5, 0.88, 1.25))
	Kit.solid(self, Vector3(0.6, 2.0, width + 0.1), at + Vector3(0.03, 1.0, 0))
	for id in rows:
		Art.slab(self, Vector3(0.4, 0.035, width - 0.16), at + Vector3(0.0, rows[id] - 0.02, 0), _pale, 0.008)
		for z in [-1, 1]:
			Kit.box(self, Vector3(0.32, 0.05, 0.02), at + Vector3(0.05, rows[id] - 0.06, z * (width / 2 - 0.16)), Color("5b606c"), 0.006, 0.0, 0.3)
		_price_tag(id, at + Vector3(-0.215, rows[id] - 0.035, 0), at + Vector3(0.0, rows[id], -width / 2 + 0.24), (width - 0.48) / 4.0)


func _price_tag(id: String, tag_at: Vector3, stock_at: Vector3, gap: float) -> void:
	super(id, tag_at, stock_at, gap)
	stock_spots[id].tag.get_parent().scale = Vector3(0.74, 0.74, 1.0)


func _product(id: String, n: Node3D, at: Vector3) -> void:
	var k := roundi((at.x + at.z) * 100.0)
	match id:
		"battery": _blister(n, at, 0.17, 0.24, Color("f29a3a"), Color("2f3350"), "AA")
		"cable": _blister(n, at, 0.17, 0.25, Color("3a9c8e"), Color("fff0cf"), "USB")
		"headphones":
			if k % 2 == 0 or at.x > 0.0:
				Art.stand(n, "SM_Prop_Computer_Headphones_Box_02", at, -90, 0.72)
			else:
				Art.stand(n, "SM_Prop_Music_Headphone_Stand_01", at, -90, 0.72)
				Art.stand(n, "SM_Prop_Music_Headphones_02", at + Vector3(0, 0.055, 0), -90, 0.76)
		"mouse": Art.stand(n, "SM_Prop_Computer_Mouse_Box_0%d" % (1 + absi(k) % 5), at, -90, 0.66)
		"keyboard":
			var box := Art.stand(n, "SM_Prop_Computer_Keyboard_Box_0%d" % (1 + absi(k) % 2), at, -90, 0.46)
			box.scale.y *= 1.35
		"gamepad": _pad_box(n, at, [Color("3f6fd0"), Color("d9493f"), Color("8f62b5")][absi(k) % 3])
		"speakers":
			if absi(k) % 2 == 0:
				Art.stand(n, "SM_Prop_Computer_Speaker_Bluetooth_02", at, -90, 0.86)
			else:
				Art.stand(n, "SM_Prop_Computer_TV_Subwoofer_01", at, -90, 0.52)
		"monitor":
			Art.stand(n, "SM_Prop_Computer_Monitor_0%d" % [1, 3, 4][absi(k) % 3], at, -90, 0.72)
		_: super(id, n, at)


## A hanging card with the goods under a clear bubble.
func _blister(n: Node3D, at: Vector3, w: float, h: float, card: Color, trim: Color, text: String) -> void:
	var b := Node3D.new()
	b.position = at + Vector3(0, h / 2, 0)
	b.rotation.y = -PI / 2
	n.add_child(b)
	Kit.box(b, Vector3(w, h, 0.012), Vector3.ZERO, card, 0.004)
	Kit.box(b, Vector3(w, h * 0.22, 0.013), Vector3(0, h * 0.33, 0.0005), trim, 0.002)
	Kit.label(b, text, Vector3(0, h * 0.33, 0.008), h * 0.2, card.darkened(0.35) if trim.v > 0.6 else CREAM)
	if text == "AA":
		for i in 4:
			var x := -0.048 + i * 0.032
			Kit.cyl(b, 0.0135, 0.0135, 0.075, Vector3(x, -0.04, 0.022), Color("23263c"), 8)
			Kit.cyl(b, 0.0138, 0.0138, 0.028, Vector3(x, 0.01, 0.022), Color("d98a35"), 8, 0.0, 0.3)
			Kit.cyl(b, 0.005, 0.005, 0.007, Vector3(x, 0.027, 0.022), Color("d9dbe6"), 6, 0.0, 0.4)
	else:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.03
		ring.outer_radius = 0.05
		ring.rings = 14
		ring.ring_segments = 5
		Kit.add(b, Kit.flat(ring), Vector3(0, -0.03, 0.02), Kit.mat(CREAM)).rotation.x = PI / 2
		for x in [-0.018, 0.018]:
			Kit.box(b, Vector3(0.014, 0.036, 0.009), Vector3(x, -0.092, 0.02), Color("3b3f4a"), 0.002)
			Kit.box(b, Vector3(0.009, 0.012, 0.005), Vector3(x, -0.113, 0.02), Color("d9dbe6"), 0.001, 0.0, 0.4)
	Kit.box(b, Vector3(w * 0.86, h * 0.6, 0.04), Vector3(0, -h * 0.13, 0.024), Color(0.85, 0.96, 1.0, 0.16), 0.012)


func _pad_box(n: Node3D, at: Vector3, colour: Color) -> void:
	var b := Node3D.new()
	b.position = at + Vector3(0, 0.1, 0)
	b.rotation.y = -PI / 2
	n.add_child(b)
	Kit.box(b, Vector3(0.25, 0.2, 0.09), Vector3.ZERO, Color("272a38"), 0.005)
	Kit.box(b, Vector3(0.252, 0.035, 0.092), Vector3(0, 0.07, 0), colour, 0.004)
	Kit.label(b, "CONTROLLER", Vector3(0, 0.07, 0.048), 0.028, CREAM)
	Kit.box(b, Vector3(0.21, 0.125, 0.004), Vector3(0, -0.02, 0.045), Color("454a5e"), 0.001)
	var p := Node3D.new()
	p.position = Vector3(0, -0.012, 0.055)
	b.add_child(p)
	Kit.box(p, Vector3(0.13, 0.06, 0.026), Vector3.ZERO, colour, 0.012)
	for x in [-1, 1]:
		var grip := Kit.box(p, Vector3(0.036, 0.075, 0.026), Vector3(x * 0.063, -0.022, 0), colour, 0.012)
		grip.rotation.z = x * 0.35
		Kit.cyl(p, 0.011, 0.012, 0.01, Vector3(x * 0.026, -0.016, 0.016), Color("1c1e2a"), 10).rotation.x = PI / 2
	Kit.box(p, Vector3(0.024, 0.008, 0.005), Vector3(-0.045, 0.01, 0.014), Color("1c1e2a"), 0.001)
	Kit.box(p, Vector3(0.008, 0.024, 0.005), Vector3(-0.045, 0.01, 0.014), Color("1c1e2a"), 0.001)
	for i in 4:
		Kit.cyl(p, 0.0046, 0.0046, 0.006, Vector3(0.045, 0.01, 0.015) + Vector3(sin(i * PI / 2), cos(i * PI / 2), 0) * 0.011, [Color("f2c14e"), Color("e2574c"), Color("4cc26a"), Color("6ab6ff")][i], 8).rotation.x = PI / 2


## --- Things you can buy for the shop ---

func show_upgrade(id: String) -> void:
	match id:
		"monitors":
			Art.stand(self, "SM_Prop_Shop_Table_07", Vector3(3.68, 0, 2.93), -90, Vector3(0.62, 1.03, 0.7))
			Kit.solid(self, Vector3(0.6, 1.2, 1.2), Vector3(3.7, 0.6, 2.93))
			_price_tag("monitor", Vector3(3.375, 0.8, 2.93), Vector3(3.68, 0.915, 2.62), 0.31)
			show_stock()
		"seats":
			_bench_seats.visible = false
			for x in [0.55, 2.35]:
				Art.stand(self, "SM_Prop_Bench_09", Vector3(x, 0, 3.25), 180, Vector3(0.98, 0.95, 0.9))
		"pc_builds":
			var sign_node := Node3D.new()
			sign_node.position = Vector3(-2.75, 2.72, 3.6)
			sign_node.rotation.y = PI
			add_child(sign_node)
			Kit.box(sign_node, Vector3(1.75, 0.3, 0.05), Vector3.ZERO, Color("2b2f3b"), 0.02)
			Kit.box(sign_node, Vector3(1.69, 0.24, 0.052), Vector3.ZERO, Color("1d2029"), 0.01)
			Kit.label(sign_node, "CUSTOM PCs", Vector3(0, 0, 0.035), 0.22, Color("7ff0e0"))
			Art.stand(self, "SM_Prop_Computer_Tower_03", Vector3(-3.72, 0.94, -0.35), 60, 0.72)
			Art.stand(self, "SM_Prop_Computer_Monitor_06", Vector3(-3.1, 0.94, -0.42), 0, 0.62)
			Art.stand(self, "SM_Prop_Computer_Keyboard_04", Vector3(-3.1, 0.94, -0.17), 0, 0.6)
		"helper":
			Art.stand(self, "SM_Prop_Shop_Table_05", SAM_DESK + Vector3(0.05, 0, 0), 90, Vector3(0.78, 0.872, 0.86))
			Kit.box(self, Vector3(0.5, 0.008, 0.72), SAM_DESK + Vector3(0.03, 0.92, 0), Color("7a5aa8"), 0.003)
			Kit.solid(self, Vector3(0.7, 1.2, 1.2), SAM_DESK + Vector3(0, 0.6, 0))
			Art.stand(self, "SM_Prop_Shop_Chair_01", SAM_DESK + Vector3(0.62, 0, -0.75), -60, 0.95)
		"screen_press":
			_press_machine()
		_: super(id)


func _press_machine() -> void:
	var n := Node3D.new()
	n.position = PRESS
	n.rotation.y = -PI / 2
	add_child(n)
	var body := Color("52627c")
	Kit.box(n, Vector3(0.72, 0.08, 0.6), Vector3(0, 0.04, 0), Color("2b2f3b"), 0.01)
	Kit.box(n, Vector3(0.7, 0.78, 0.58), Vector3(0, 0.47, 0), body, 0.02)
	Kit.box(n, Vector3(0.58, 0.42, 0.02), Vector3(0, 0.36, 0.29), body.lightened(0.12), 0.008)
	Kit.box(n, Vector3(0.12, 0.02, 0.03), Vector3(0, 0.5, 0.31), Color("c3c8d2"), 0.005, 0.0, 0.4)
	for i in 5:
		Kit.box(n, Vector3(0.36, 0.012, 0.006), Vector3(0, 0.22 + i * 0.03, 0.302), Color("2b2f3b"), 0.002)
	for i in 8:
		var stripe := Kit.box(n, Vector3(0.05, 0.05, 0.006), Vector3(-0.3 + i * 0.086, 0.79, 0.29), Color("f2c14e") if i % 2 == 0 else Color("2b2f3b"), 0.001)
		stripe.rotation.z = 0.0
	Kit.box(n, Vector3(0.74, 0.045, 0.62), Vector3(0, 0.875, 0), Color("aab0bc"), 0.008, 0.0, 0.4)
	for x in [-0.29, 0.29]:
		Kit.cyl(n, 0.028, 0.028, 0.62, Vector3(x, 1.2, -0.12), Color("d5d9e2"), 12, 0.0, 0.5)
		Kit.cyl(n, 0.045, 0.05, 0.05, Vector3(x, 0.92, -0.12), Color("3b3f4a"), 12)
	Kit.box(n, Vector3(0.74, 0.17, 0.4), Vector3(0, 1.55, -0.05), Color("f2b33a"), 0.025)
	Kit.box(n, Vector3(0.745, 0.05, 0.405), Vector3(0, 1.49, -0.05), Color("d9912a"), 0.01)
	Kit.label(n, "SCREEN PRESS", Vector3(0, 1.575, 0.152), 0.075, Color("3a2438"))
	Kit.cyl(n, 0.045, 0.045, 0.16, Vector3(0, 1.4, 0), Color("c3c8d2"), 12, 0.0, 0.5)
	Kit.box(n, Vector3(0.3, 0.05, 0.24), Vector3(0, 1.31, 0), Color("6d7380"), 0.01, 0.0, 0.4)
	Kit.box(n, Vector3(0.27, 0.02, 0.21), Vector3(0, 1.28, 0), Color("d9493f"), 0.006)
	Kit.cyl(n, 0.03, 0.03, 0.02, Vector3(0.29, 0.72, 0.295), Color("d9493f"), 12, 0.3).rotation.x = PI / 2
	Kit.cyl(n, 0.022, 0.022, 0.05, Vector3(0.3, 1.66, -0.05), Color("4cc26a"), 10, 0.9)
	Kit.solid(self, Vector3(0.62, 1.7, 0.74), PRESS + Vector3(0, 0.85, 0))


func _cabinet(at: Vector3, colour: Color, trim: Color, _title: String) -> void:
	var first := at == CABINETS[0]
	var c := Art.stand(self, "SM_Prop_Arcade_Machine_Space_01" if first else "SM_Prop_Arcade_Machine_Basic_01", at + Vector3(0.1, 0, 0), 90, 0.88)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.6, 0.5)
	var screen := MeshInstance3D.new()
	screen.mesh = quad
	var look := ShaderMaterial.new()
	look.shader = preload("res://scripts/world/arcade_screen.gdshader")
	look.set_shader_parameter("game", 0 if first else 1)
	look.set_shader_parameter("tint", trim if not first else Color("7ff0e0"))
	screen.material_override = look
	screen.position = Vector3(0, 1.32, 0.12)
	screen.rotation.x = -0.35
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c.add_child(screen)
	screens.append(screen)
	Kit.solid(self, Vector3(0.85, 1.9, 0.82), at + Vector3(0.1, 0.95, 0))
	var glow := OmniLight3D.new()
	glow.position = at + Vector3(0.8, 1.35, 0)
	glow.light_color = Color("9fd0ff") if first else colour.lerp(Color("c79bff"), 0.7)
	glow.light_energy = 0.45
	glow.omni_range = 1.7
	add_child(glow)


func _decor() -> void:
	# Shop sign behind the bench: a dark board with bulbs round the edge.
	var s := Node3D.new()
	s.position = Vector3(2.72, 2.2, -3.24)
	add_child(s)
	Kit.box(s, Vector3(1.9, 0.86, 0.06), Vector3.ZERO, Color("f0b94a"), 0.02)
	Kit.box(s, Vector3(1.78, 0.74, 0.07), Vector3(0, 0, 0.002), Color("35264a"), 0.015)
	Kit.label(s, "FIG", Vector3(0.0, 0.12, 0.045), 0.38, Color("ff9ad5"))
	Kit.label(s, "ELECTRONICS REPAIR", Vector3(0, -0.21, 0.045), 0.135, Color("8dffe6"))
	for i in 34:
		var t := i / 34.0 * 5.2
		var p := Vector2(-0.915 + t, 0.4) if t < 1.83 else (Vector2(0.915, 0.4 - (t - 1.83)) if t < 2.6 else (Vector2(0.915 - (t - 2.6), -0.4) if t < 4.43 else Vector2(-0.915, -0.4 + (t - 4.43))))
		Kit.ball(s, 0.016, Vector3(p.x, p.y, 0.034), Color("fff2c4"), 1.3)
	# Cabinet with music gear under the sign.
	Art.stand(self, "SM_Prop_Shop_Shelf_04", Vector3(2.72, 0, -3.02), 0, Vector3(0.72, 0.74, 0.6))
	Kit.solid(self, Vector3(1.75, 1.0, 0.55), Vector3(2.72, 0.5, -3.02))
	Art.stand(self, "SM_Prop_Music_Boombox_01", Vector3(2.3, 0.82, -3.05), 8, 0.72)
	Art.stand(self, "SM_Prop_Music_Turntable_01", Vector3(3.08, 0.82, -3.05), -6, 0.72)
	# Pictures.
	for a in [["SM_Prop_Music_Framed_Record_01", Vector3(-3.985, 1.95, -0.62), 0.72], ["SM_Prop_Music_Framed_Record_01", Vector3(-3.985, 1.95, -1.25), 0.72]]:
		Art.put(self, a[0], a[1], 90, a[2])
	Art.stand(self, "SM_Prop_Notice_Board_01", Vector3(-3.95, 1.45, 2.65), 90, 0.72)
	# Plants.
	Art.stand(self, "SM_Prop_Planter_Plant_01", Vector3(-3.55, 0, 3.15), 30, 0.8)
	Art.stand(self, "SM_Prop_Gumball_Machine_01", Vector3(-1.78, 0, 3.38), 180, 1.05)
	Art.stand(self, "SM_Prop_Rubbish_Bin_01", Vector3(0.93, 0, -0.35), 0, 0.68)


func _clutter() -> void:
	# A patterned rug, boxes of old gear, a clock and shelves of things people never collected.
	for r in [[1.05, "8f3a34"], [0.97, "e9c98a"], [0.88, "8f3a34"], [0.72, "2f6f73"], [0.42, "e9c98a"], [0.36, "8f3a34"]]:
		Kit.cyl(self, r[0], r[0], 0.012, Vector3(0.9, 0.006 + (1.05 - r[0]) * 0.006, 1.35), Color(r[1]), 28)
	for i in 14:
		var a := TAU * i / 14
		var d := Kit.box(self, Vector3(0.13, 0.004, 0.13), Vector3(0.9 + sin(a) * 0.57, 0.0145, 1.35 + cos(a) * 0.57), Color("e9c98a"), 0.001)
		d.rotation.y = a + PI / 4
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_03", Vector3(1.72, 0, -2.98), 12, 0.42)
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_01", Vector3(1.7, 0.34, -2.98), -8, 0.5)
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_06", Vector3(3.66, 0, 0.08), 96, 0.42)
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_04", Vector3(-1.05, 0, 3.4), 172, 0.42)
	var dial := Node3D.new()
	dial.position = Vector3(-2.75, 2.36, -3.27)
	add_child(dial)
	Kit.cyl(dial, 0.27, 0.27, 0.06, Vector3.ZERO, Color("3b2a30"), 24).rotation.x = PI / 2
	Kit.cyl(dial, 0.25, 0.255, 0.02, Vector3(0, 0, 0.028), Color("f0b94a"), 24, 0.0, 0.3).rotation.x = PI / 2
	Kit.cyl(dial, 0.225, 0.225, 0.02, Vector3(0, 0, 0.032), Color("fff6e2"), 24).rotation.x = PI / 2
	for i in 60:
		var a := TAU * i / 60
		var big := i % 5 == 0
		Kit.box(dial, Vector3(0.012 if big else 0.004, 0.034 if big else 0.014, 0.004), Vector3(sin(a), cos(a), 0) * (0.192 if big else 0.203) + Vector3(0, 0, 0.0425), Color("3a2438"), 0.001).rotation.z = -a
	for h in [[0.12, 0.02, "hour"], [0.18, 0.012, "minute"]]:
		var hand := Node3D.new()
		hand.position.z = 0.048
		dial.add_child(hand)
		Kit.box(hand, Vector3(h[1], h[0], 0.006), Vector3(0, h[0] / 2 - 0.02, 0), Color("3a2438"), 0.003)
		clock_hands[h[2]] = hand
	Kit.cyl(dial, 0.014, 0.014, 0.02, Vector3(0, 0, 0.05), Color("d9493f"), 10).rotation.x = PI / 2
	for y in [1.28, 1.72]:
		Art.slab(self, Vector3(1.5, 0.045, 0.32), Vector3(-2.95, y, -3.12), _pale, 0.01)
		for x in [-3.55, -2.35]:
			Kit.box(self, Vector3(0.03, 0.14, 0.03), Vector3(x, y - 0.09, -3.27), Color("3b3f4a"), 0.005)
			Kit.box(self, Vector3(0.026, 0.026, 0.26), Vector3(x, y - 0.035, -3.14), Color("3b3f4a"), 0.005)
	Art.stand(self, "SM_Prop_Computer_Radio_01", Vector3(-3.3, 1.745, -3.12), 6, 0.72)
	Art.stand(self, "SM_Prop_Computer_Camera_Small_03", Vector3(-2.85, 1.745, -3.08), -10, 1.0)
	Art.stand(self, "SM_Prop_Computer_Phone_Cordless_02", Vector3(-2.5, 1.745, -3.1), 10, 1.0)
	Art.stand(self, "SM_Prop_Computer_Gaming_Console_01", Vector3(-3.5, 1.305, -3.14), 30, 0.7)
	Art.stand(self, "SM_Prop_Computer_Modem_02", Vector3(-3.18, 1.305, -3.1), 0, 1.0)
	Art.stand(self, "SM_Prop_Computer_Printer_01", Vector3(-2.68, 1.305, -3.08), -4, 0.62)
	# Bunting over the window.
	Kit.box(self, Vector3(4.9, 0.008, 0.008), Vector3(0.93, 2.72, 3.6), CREAM, 0.001)
	for i in 15:
		var flag := Kit.cyl(self, 0.09, 0.0, 0.16, Vector3(-1.4 + i * 0.335, 2.64, 3.6), [Color("d9493f"), Color("f2b33a"), Color("3a9c8e"), Color("e07a9f")][i % 4], 3)
		flag.scale.z = 0.12
	Kit.ball(self, 0.05, Vector3(-2.05, 2.3, 3.5), Color("f0b94a"))
	# Ducts, a fan and a camera overhead.
	Art.stand(self, "SM_Prop_CeilingFan_01", Vector3(1.4, 2.28, 0.4), 20, Vector3(0.62, 0.36, 0.62))
	Art.stand(self, "SM_Prop_SecurityCamera_01", Vector3(3.8, 2.5, -3.05), -35, 0.8)
	Art.put(self, "SM_Prop_Wall_Powerbox_01", Vector3(-3.985, 0.95, 0.15), 90, 0.8)


func _lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var air := ProceduralSkyMaterial.new()
	air.sky_top_color = Color("6fb0e0")
	air.sky_horizon_color = Color("ffe0b8")
	air.ground_horizon_color = Color("ffe0b8")
	sky.sky_material = air
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("cdc3da")
	env.ambient_light_energy = 0.62
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	env.ssao_enabled = true
	env.ssao_radius = 0.6
	env.ssao_intensity = 2.6
	env.ssil_enabled = true
	env.ssil_intensity = 0.8
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.04
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, 28, 0)
	sun.light_color = Color("ffd9a8")
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5
	sun.directional_shadow_max_distance = 22.0
	add_child(sun)
	for l in [[Vector3(-0.2, 2.3, -1.75), 1.35, true], [Vector3(-1.6, 2.3, 1.5), 1.15, true], [Vector3(2.6, 2.3, 1.5), 1.0, false], [Vector3(2.6, 2.3, -1.7), 0.8, false]]:
		var o := OmniLight3D.new()
		o.position = l[0] - Vector3(0, 0.12, 0)
		o.light_energy = l[1]
		o.light_color = Color("ffe2b8")
		o.omni_range = 5.5
		o.shadow_enabled = l[2]
		add_child(o)
		var lamp := Art.stand(self, "SM_Prop_Lighting_Ceiling_Shaded_03", l[0], 0, Vector3(0.6, 0.6, 0.6))
		var bulb := Kit.cyl(self, 0.17, 0.17, 0.01, l[0] + Vector3(0, 0.03, 0), Color("fff0c8"), 14, 1.7)
		for g: GeometryInstance3D in lamp.find_children("*", "GeometryInstance3D", true, false) + [lamp, bulb]:
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
