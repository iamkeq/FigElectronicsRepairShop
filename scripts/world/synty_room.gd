class_name SyntyRoom extends ShopRoom
## The same floor plan as a painted, storybook shop: leafy wallpaper, plum panelling and carved,
## slightly crooked furniture. Electronics and the street are Synty models; the rest is built here.

const CREAM := Color("fff0cf")
const PLUM := Color("6b4140")
const OCHRE := Color("c98a3c")
const AMBER := Color(0.9, 0.55, 0.16, 0.86)

var _paper := Carve.mat(Color("2b5a49"), Carve.PAPER, 0.85, Color("7a9f6c"))
var _green := Carve.mat(Color("2c5c4d"), Carve.PAINT, 0.6)
var _panel := Carve.mat(PLUM)
var _field := Carve.mat(Color("5b353a"))
var _trim_wood := Carve.mat(Color("8c4f42"))
var _ochre := Carve.mat(OCHRE, Carve.WOOD, 0.5)
var _pale := Carve.mat(Color("dcb87c"), Carve.WOOD, 0.5)
var _crimson := Carve.mat(Color("a8283c"), Carve.PAINT, 0.45)
var _bench_seats: Node3D
var _door := Node3D.new()
var _sun := DirectionalLight3D.new()
var _daylight := DirectionalLight3D.new()
var _air := Environment.new()
var _serif := Carve.serif()


func _shell() -> void:
	Carve.box(self, Vector3(8.2, 0.1, 7.3), Vector3(0, -0.05, 0.2), Carve.mat(Color("6e3a28"), Carve.FLOOR, 0.5, Color("8f5335")))
	Kit.solid(self, Vector3(9, 0.2, 8), Vector3(0, -0.1, 0.2))
	Carve.box(self, Vector3(8.2, 0.1, 7.3), Vector3(0, 3.05, 0.2), Carve.mat(Color("c4b283"), Carve.PAINT, 0.9))
	_wall(Vector3(0, 0, -3.3), 8.2, 0.0)
	Kit.solid(self, Vector3(8.2, 3.0, 0.2), Vector3(0, 1.5, -3.4))
	for x in [-4.0, 4.0]:
		_wall(Vector3(x, 0, 0.2), 7.2, -signf(x) * PI / 2)
		Kit.solid(self, Vector3(0.2, 3.0, 7.2), Vector3(signf(x) * 4.05, 1.5, 0.2))


## Wallpaper over plum panelling, facing the way "turn" points.
func _wall(at: Vector3, width: float, turn: float) -> void:
	var n := Node3D.new()
	n.position = at
	n.rotation.y = turn
	add_child(n)
	Carve.box(n, Vector3(width, 3.0, 0.1), Vector3(0, 1.5, -0.05), _paper)
	_wainscot(n, Vector3.ZERO, width, 0.95)
	_cornice(n, Vector3.ZERO, width)


func _wainscot(n: Node3D, at: Vector3, width: float, top: float) -> void:
	Carve.box(n, Vector3(width, top - 0.03, 0.03), at + Vector3(0, top / 2 - 0.015, 0.012), _panel, 0.004)
	Carve.box(n, Vector3(width, 0.15, 0.055), at + Vector3(0, 0.075, 0.022), _green, 0.012)
	Carve.box(n, Vector3(width, 0.02, 0.066), at + Vector3(0, 0.158, 0.022), _trim_wood, 0.006)
	Carve.box(n, Vector3(width, 0.05, 0.055), at + Vector3(0, top - 0.02, 0.025), _trim_wood, 0.014)
	Carve.box(n, Vector3(width, 0.018, 0.07), at + Vector3(0, top + 0.012, 0.026), _ochre, 0.006)
	var count := maxi(1, int(width / 0.74))
	var step := width / count
	for i in count:
		var x := (i + 0.5 - count / 2.0) * step
		var h := top - 0.33
		var y := 0.17 + 0.05 + h / 2
		Carve.box(n, Vector3(step - 0.13, h, 0.026), at + Vector3(x, y, 0.024), _trim_wood, 0.008)
		Carve.box(n, Vector3(step - 0.165, h - 0.035, 0.03), at + Vector3(x, y, 0.024), _field, 0.002)
		Carve.box(n, Vector3(step - 0.27, h - 0.14, 0.036), at + Vector3(x, y, 0.026), _panel, 0.014)


func _cornice(n: Node3D, at: Vector3, width: float) -> void:
	Carve.box(n, Vector3(width, 0.02, 0.04), at + Vector3(0, 2.76, 0.015), _ochre, 0.006)
	Carve.box(n, Vector3(width, 0.12, 0.05), at + Vector3(0, 2.86, 0.02), _green, 0.012)
	Carve.box(n, Vector3(width, 0.05, 0.11), at + Vector3(0, 2.945, 0.045), _green, 0.02)
	Carve.box(n, Vector3(width, 0.022, 0.13), at + Vector3(0, 2.982, 0.055), _ochre, 0.008)


func _front() -> void:
	var z := 3.7
	Kit.solid(self, Vector3(8.2, 3.0, 0.2), Vector3(0, 1.5, z + 0.05))
	for w in [[0.95, -3.55], [0.45, -1.75], [0.65, 3.7]]:
		Carve.box(self, Vector3(w[0], 3.0, 0.12), Vector3(w[1], 1.5, z), _paper)
	Carve.box(self, Vector3(1.15, 0.45, 0.12), Vector3(-2.52, 2.775, z), _paper)
	Carve.box(self, Vector3(4.95, 0.45, 0.12), Vector3(0.93, 2.775, z), _paper)
	Carve.box(self, Vector3(4.95, 0.76, 0.12), Vector3(0.93, 0.38, z), _panel)
	var inside := Node3D.new()
	inside.position = Vector3(0, 0, z - 0.06)
	inside.rotation.y = PI
	add_child(inside)
	_wainscot(inside, Vector3(-0.93, 0, 0), 4.95, 0.74)
	_wainscot(inside, Vector3(3.55, 0, 0), 0.9, 0.95)
	_cornice(inside, Vector3.ZERO, 8.0)
	_window(Vector3(0.93, 0, z), 4.95)
	_front_door(z)
	_street()
	_bench_seats = _settle(Vector3(1.4, 0, 3.24), 2.2, Color("2f6f72"))
	Carve.box(self, Vector3(1.05, 0.014, 0.66), Vector3(-2.52, 0.007, 3.05), Carve.mat(Color("8a6a42"), Carve.PAINT, 0.95), 0.004)
	Carve.box(self, Vector3(0.93, 0.016, 0.54), Vector3(-2.52, 0.008, 3.05), Carve.mat(Color("5c3c2c"), Carve.PAINT, 0.95), 0.004)
	var hello := Kit.label(self, "COME IN", Vector3(-2.52, 0.0175, 3.05), 0.17, Color("e0bc7c"), true)
	hello.font = _serif
	hello.rotation.y = PI


## Five pointed arches under a strip of amber glass.
func _window(at: Vector3, width: float) -> void:
	Carve.box(self, Vector3(width + 0.16, 0.06, 0.36), at + Vector3(0, 0.8, -0.1), _ochre, 0.016)
	Carve.box(self, Vector3(width + 0.06, 0.04, 0.3), at + Vector3(0, 0.755, -0.08), _trim_wood, 0.012)
	Carve.box(self, Vector3(width + 0.14, 0.09, 0.2), at + Vector3(0, 2.54, 0), _ochre, 0.018)
	Carve.box(self, Vector3(width, 0.05, 0.11), at + Vector3(0, 2.23, 0), _trim_wood, 0.012)
	var bay := (width - 0.1) / 5
	for i in 6:
		var x := (i - 2.5) * bay
		var outer := i == 0 or i == 5
		Carve.box(self, Vector3(0.11 if outer else 0.055, 1.74, 0.18 if outer else 0.1), at + Vector3(x, 1.67, 0), _ochre if outer else _trim_wood, 0.014)
		if not outer:
			Kit.cyl(self, 0.036, 0.036, 0.03, at + Vector3(x, 1.1, -0.03), Carve.GOLD, 10, 0.0, 0.35)
	for i in 5:
		var x := (i - 2) * bay
		Carve.plate(self, Carve.spandrel(bay - 0.03, 0.3, 0.03, 0.24), 0.06, at + Vector3(x, 1.915, 0), _trim_wood)
		Kit.box(self, Vector3(bay - 0.05, 0.25, 0.012), at + Vector3(x, 2.375, 0.0), AMBER, 0.001, 0.5)
		for k in [-1, 1]:
			Carve.box(self, Vector3(0.022, 0.26, 0.05), at + Vector3(x + k * bay / 6, 2.375, 0), _trim_wood, 0.006)
	Kit.box(self, Vector3(width - 0.1, 1.4, 0.008), at + Vector3(0, 1.52, 0.02), Color(0.7, 0.88, 1.0, 0.07), 0.001)


func _front_door(z: float) -> void:
	for x in [-3.07, -1.97]:
		Carve.box(self, Vector3(0.11, 2.52, 0.2), Vector3(x, 1.26, z), _ochre, 0.018)
	Carve.box(self, Vector3(1.24, 0.09, 0.22), Vector3(-2.52, 2.54, z), _ochre, 0.018)
	Carve.box(self, Vector3(1.02, 0.07, 0.16), Vector3(-2.52, 2.06, z), _trim_wood, 0.014)
	# Sunrise window over the door.
	Kit.box(self, Vector3(1.0, 0.42, 0.012), Vector3(-2.52, 2.3, z), AMBER, 0.001, 0.5)
	Carve.plate(self, Carve.arch(0.24, 0.12, 0.12), 0.05, Vector3(-2.52, 2.09, z), Carve.gold()).rotation.y = PI
	for i in 7:
		var a := (i - 3) * 0.43
		var length: float = [0.38, 0.33, 0.3, 0.29, 0.3, 0.33, 0.38][i]
		Carve.box(self, Vector3(0.02, length, 0.03), Vector3(-2.52 + sin(a) * (0.13 + length / 2), 2.09 + cos(a) * (0.13 + length / 2), z), _trim_wood, 0.005).rotation.z = -a
	# The door hangs from its left side and swings out to the street.
	_door.position = Vector3(-3.01, 0, z)
	add_child(_door)
	for x in [0.065, 0.915]:
		Carve.box(_door, Vector3(0.13, 2.02, 0.06), Vector3(x, 1.01, 0), _crimson, 0.012)
	for r in [[0.22, 0.11], [0.13, 0.9], [0.13, 1.955]]:
		Carve.box(_door, Vector3(0.74, r[0], 0.058), Vector3(0.49, r[1], 0), _crimson, 0.012)
	Carve.box(_door, Vector3(0.74, 0.66, 0.03), Vector3(0.49, 0.53, 0), Carve.mat(Color("8c2034"), Carve.PAINT, 0.5), 0.004)
	Carve.box(_door, Vector3(0.6, 0.5, 0.045), Vector3(0.49, 0.53, 0), _crimson, 0.02)
	Kit.box(_door, Vector3(0.74, 0.95, 0.01), Vector3(0.49, 1.43, 0), Color(0.7, 0.88, 1.0, 0.1), 0.001)
	Carve.box(_door, Vector3(0.74, 0.028, 0.03), Vector3(0.49, 1.77, 0), _crimson, 0.006)
	Carve.box(_door, Vector3(0.028, 0.15, 0.03), Vector3(0.49, 1.84, 0), _crimson, 0.006)
	Kit.cyl(_door, 0.017, 0.017, 0.52, Vector3(0.9, 1.12, -0.085), Color("f1d592"), 10)
	for y in [0.88, 1.36]:
		Kit.cyl(_door, 0.03, 0.03, 0.04, Vector3(0.9, y, -0.085), Carve.GOLD, 10, 0.0, 0.35)
		Kit.cyl(_door, 0.012, 0.012, 0.07, Vector3(0.9, y, -0.05), Carve.GOLD, 8, 0.0, 0.35).rotation.x = PI / 2
	door_sign_node.position = Vector3(0.49, 1.5, -0.045)
	door_sign_node.rotation.y = PI / 2
	_door.add_child(door_sign_node)
	Carve.plate(door_sign_node, Carve.arch(0.5, 0.26, 0.07), 0.02, Vector3(0, -0.13, 0), _ochre, 0.004)
	Carve.plate(door_sign_node, Carve.arch(0.45, 0.215, 0.055), 0.024, Vector3(0, -0.11, 0.001), Carve.mat(Color("f3e2b8"), Carve.PAINT), 0.003)
	for x in [-0.12, 0.12]:
		Kit.box(door_sign_node, Vector3(0.006, 0.22, 0.004), Vector3(x * 0.55, 0.21, 0), Color("6b5a52"), 0.001).rotation.z = x * 4.2
	door_sign = Kit.label(door_sign_node, "OPEN", Vector3(0, -0.015, 0.017), 0.125, Color("2c6b50"))
	door_sign.font = _serif


## A carved waiting bench with a buttoned cushion, its back to the window.
func _settle(at: Vector3, width: float, cloth: Color) -> Node3D:
	var n := Node3D.new()
	n.position = at
	n.rotation.y = PI
	add_child(n)
	var cushion := Carve.mat(cloth, Carve.PAINT, 0.9)
	for x in [-1, 1]:
		for z in [-0.2, 0.2]:
			Carve.loft(n, [[0.0, 0.042, 0.042, x * 0.02], [0.05, 0.028, 0.028, x * 0.014], [0.14, 0.042, 0.04], [0.3, 0.03, 0.03], [0.4, 0.04, 0.04]], Vector3(x * (width / 2 - 0.05), 0, z), _trim_wood)
	Carve.box(n, Vector3(width, 0.06, 0.5), Vector3(0, 0.4, 0), _pale, 0.014)
	Carve.plate(n, Carve.apron(width - 0.1, 0.09, 4), 0.02, Vector3(0, 0.375, 0.235), _trim_wood)
	var count := roundi(width / 0.55)
	for i in count:
		var x := (i - (count - 1) / 2.0) * (width - 0.06) / count
		Carve.box(n, Vector3((width - 0.06) / count - 0.012, 0.08, 0.46), Vector3(x, 0.465, 0), cushion, 0.03)
		Kit.ball(n, 0.014, Vector3(x, 0.503, 0.02), Carve.GOLD)
	return n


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
	# The street gets its own cold light, so the shop feels warm next to it.
	_daylight.rotation_degrees = Vector3(-40, 155, 0)
	_daylight.light_cull_mask = 2
	add_child(_daylight)


func _counter() -> void:
	Carve.cabinet(self, 4.7, 0.7, 0.94, 5, "panels", "drawers").position = Vector3(-1.65, 0, -0.35)
	Kit.solid(self, Vector3(4.75, 1.2, 0.7), Vector3(-1.65, 0.6, -0.35))
	# Things kept on the open shelves under the counter.
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_03", Vector3(-0.2, 0.41, -0.5), 8, 0.28)
	Art.stand(self, "SM_Prop_Computer_Modem_02", Vector3(-1.2, 0.41, -0.52), 170, 0.9)
	Art.stand(self, "SM_Prop_Computer_Radio_01", Vector3(-1.75, 0.41, -0.52), 186, 0.6)
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_01", Vector3(-0.85, 0.115, -0.5), -12, 0.32)
	# Leather mat where devices are handed over.
	Carve.box(self, Vector3(0.78, 0.008, 0.5), Vector3(-0.6, 0.944, -0.35), Carve.mat(Color("1f5a4c"), Carve.PAINT, 0.55), 0.003)
	Carve.box(self, Vector3(0.74, 0.0085, 0.46), Vector3(-0.6, 0.9442, -0.35), _ochre, 0.001)
	Carve.box(self, Vector3(0.732, 0.009, 0.452), Vector3(-0.6, 0.9444, -0.35), Carve.mat(Color("2c6456"), Carve.PAINT, 0.55), 0.001)
	_till(Vector3(-1.52, 0.94, -0.36))
	Art.stand(self, "SM_Prop_Shop_Payment_Terminal_01", Vector3(-1.1, 0.94, -0.16), 15, 0.72)
	Art.stand(self, "SM_Prop_Cafe_CoffeeCup_01", Vector3(-0.08, 0.94, -0.57), 0, 1.0)
	Art.stand(self, "SM_Prop_Cafe_Tip_Jar_01", Vector3(-1.98, 0.94, -0.5), 0, 0.8)
	# Bell.
	Kit.cyl(self, 0.052, 0.062, 0.02, Vector3(-0.12, 0.95, -0.14), Color("4b2d38"), 14)
	Kit.cyl(self, 0.022, 0.048, 0.03, Vector3(-0.12, 0.977, -0.14), Carve.GOLD, 14, 0.0, 0.35)
	Kit.cyl(self, 0.008, 0.008, 0.016, Vector3(-0.12, 0.998, -0.14), Carve.GOLD, 8, 0.0, 0.35)
	# A small standing card.
	var card := Node3D.new()
	card.position = Vector3(-2.35, 0.94, -0.25)
	card.rotation.y = PI + 0.25
	add_child(card)
	Carve.box(card, Vector3(0.24, 0.04, 0.09), Vector3(0, 0.02, 0), Carve.mat(Color("2f6f72"), Carve.PAINT), 0.008)
	Carve.box(card, Vector3(0.27, 0.12, 0.014), Vector3(0, 0.095, 0), Carve.mat(Color("f3e2b8"), Carve.PAINT), 0.004)
	for side in [1, -1]:
		var l := Kit.label(card, "NO FIX, NO FEE", Vector3(0, 0.097, side * 0.009), 0.034, Color("7a2432"))
		l.rotation.y = 0.0 if side > 0 else PI
	# Computer, facing the player.
	computer.position = Vector3(0.33, 0.94, -0.3)
	computer.rotation.y = PI
	add_child(computer)
	Art.stand(computer, "SM_Prop_Computer_Monitor_08", Vector3(0, 0, 0.0), 0, 0.95)
	Art.stand(computer, "SM_Prop_Computer_Keyboard_03", Vector3(-0.02, 0, 0.23), 0, 0.72)
	Art.stand(computer, "SM_Prop_Computer_Mouse_01", Vector3(0.23, 0, 0.23), 180, 0.8)
	_shop_screen(computer)


## An old-fashioned cash register with a chalkboard total, facing the player.
func _till(at: Vector3) -> void:
	var n := Node3D.new()
	n.position = at
	n.rotation.y = PI
	add_child(n)
	var navy := Carve.mat(Color("39345a"), Carve.PAINT, 0.45)
	var plum := Carve.mat(Color("8a4a44"), Carve.WOOD, 0.45)
	Carve.box(n, Vector3(0.46, 0.1, 0.42), Vector3(0, 0.05, 0), navy, 0.016)
	Carve.box(n, Vector3(0.4, 0.065, 0.02), Vector3(0, 0.05, 0.208), Carve.mat(Color("4a4472"), Carve.PAINT, 0.45), 0.008)
	Kit.cyl(n, 0.01, 0.01, 0.16, Vector3(0, 0.05, 0.236), Carve.GOLD, 8, 0.0, 0.35).rotation.z = PI / 2
	Carve.box(n, Vector3(0.44, 0.014, 0.4), Vector3(0, 0.106, 0), _ochre, 0.005)
	Carve.loft(n, [[0.0, 0.2, 0.17], [0.05, 0.2, 0.165, 0, -0.005], [0.15, 0.19, 0.08, 0, -0.08], [0.19, 0.195, 0.075, 0, -0.08]], Vector3(0, 0.11, 0), plum)
	for r in 3:
		for c in 5:
			var key := Kit.box(n, Vector3(0.042, 0.018, 0.026), Vector3((c - 2) * 0.056, 0.176 + r * 0.03, 0.135 - r * 0.03), [CREAM, CREAM, CREAM, Color("e0a94e"), Color("d9665a")][c], 0.005)
			key.rotation.x = 0.75
	Kit.cyl(n, 0.012, 0.012, 0.14, Vector3(0, 0.36, -0.09), Carve.GOLD, 8, 0.0, 0.35)
	var board := Node3D.new()
	board.position = Vector3(0, 0.5, -0.09)
	board.rotation.x = -0.08
	n.add_child(board)
	Carve.box(board, Vector3(0.42, 0.27, 0.03), Vector3.ZERO, _pale, 0.012)
	Carve.box(board, Vector3(0.36, 0.21, 0.032), Vector3(0, 0, 0.001), Carve.mat(Color("22483a"), Carve.PAINT, 0.9), 0.002)
	Carve.plate(board, Carve.arch(0.12, 0.05, 0.05), 0.02, Vector3(0, 0.13, 0), Carve.gold(), 0.003)
	Kit.label(board, "IN THE TILL", Vector3(0, 0.06, 0.019), 0.036, Color("cfe3d2"))
	var total := Kit.label(board, "", Vector3(0, -0.025, 0.019), 0.1, Color("f3f6ea"))
	var show_total := func() -> void: total.text = "$%d" % Shop.cash
	Shop.changed.connect(show_total)
	tree_exiting.connect(func() -> void: Shop.changed.disconnect(show_total))
	show_total.call()


func _shop_screen(n: Node3D) -> void:
	var s := Node3D.new()
	s.position = Vector3(0, 0.297, 0.052)
	n.add_child(s)
	Kit.box(s, Vector3(0.4, 0.31, 0.004), Vector3.ZERO, Color("1c4a3e"), 0.002, 0.45)
	Kit.box(s, Vector3(0.4, 0.05, 0.005), Vector3(0, 0.13, 0.001), Color("f2c14e"), 0.001, 0.5)
	Kit.label(s, "STOCK & PRICES", Vector3(0, 0.13, 0.005), 0.034, Color("3a2438"))
	for i in 6:
		var at := Vector3(-0.125 + (i % 3) * 0.125, 0.045 - (i / 3) * 0.115, 0.002)
		Kit.box(s, Vector3(0.105, 0.095, 0.004), at, Color("e9f4ee"), 0.004, 0.45)
		Kit.box(s, Vector3(0.05, 0.04, 0.004), at + Vector3(0, 0.014, 0.002), [Color("e2574c"), Color("4fb3a5"), Color("8f62b5"), Color("f2994e"), Color("3f8ff0"), Color("e87fa8")][i], 0.004, 0.4)
		Kit.box(s, Vector3(0.07, 0.01, 0.003), at + Vector3(0, -0.028, 0.002), Color("4b5a66"), 0.001)


func _workbench() -> void:
	Carve.cabinet(self, 3.4, 0.76, 0.9, 5, "drawers").position = Vector3(-0.2, 0, -2.86)
	Kit.solid(self, Vector3(3.4, 1.2, 0.8), Vector3(-0.2, 0.6, -2.85))
	for b in [["SM_Prop_Warehouse_Cardboard_Box_03", -1.5, 0.115, 0.4], ["SM_Prop_Computer_Printer_01", -0.85, 0.115, 0.6], ["SM_Prop_Computer_Radio_01", -0.2, 0.39, 0.6], ["SM_Prop_Warehouse_Cardboard_Box_01", 0.5, 0.115, 0.42], ["SM_Prop_Computer_Gaming_Console_01", 1.15, 0.115, 0.7]]:
		Art.stand(self, b[0], Vector3(b[1], b[2], -2.88), 6, b[3])
	# Leather repair mat with a gold line round the edge.
	var mat_at := Vector3(-0.17, 0.898, -2.85)
	Carve.box(self, Vector3(1.0, 0.008, 0.64), mat_at, Carve.mat(Color("1b5145"), Carve.PAINT, 0.6), 0.003)
	Carve.box(self, Vector3(0.955, 0.0086, 0.595), mat_at, Carve.gold(), 0.0005)
	Carve.box(self, Vector3(0.945, 0.009, 0.585), mat_at, Carve.mat(Color("285c4f"), Carve.PAINT, 0.6), 0.0005)
	# Rack for devices waiting to be fixed.
	Carve.box(self, Vector3(3.0, 0.05, 0.42), Vector3(-0.2, 1.5, -3.08), _pale, 0.012)
	Carve.box(self, Vector3(3.0, 0.07, 0.03), Vector3(-0.2, 1.47, -2.875), _trim_wood, 0.008)
	for x in [-1.6, -0.67, 0.27, 1.2]:
		Kit.box(self, Vector3(0.035, 0.24, 0.03), Vector3(x, 1.36, -3.27), Color("3b3f4a"), 0.006, 0.0, 0.3)
		Kit.box(self, Vector3(0.03, 0.03, 0.36), Vector3(x, 1.46, -3.09), Color("3b3f4a"), 0.006, 0.0, 0.3)
		Kit.box(self, Vector3(0.026, 0.026, 0.34), Vector3(x, 1.37, -3.16), Color("3b3f4a"), 0.005, 0.0, 0.3).rotation.x = -0.75
	_pegboard()
	_desk_lamp(Vector3(-1.5, 0.9, -3.02))
	_solder_station(Vector3(1.16, 0.9, -3.0))
	Art.stand(self, "SM_Prop_Computer_Modem_01", Vector3(-1.62, 0.9, -2.68), 20, 0.9)
	var stool := Node3D.new()
	stool.position = Vector3(-1.45, 0, -2.05)
	add_child(stool)
	for i in 4:
		var a := PI / 4 + i * PI / 2
		Carve.loft(stool, [[0.0, 0.026, 0.026, sin(a) * 0.05, cos(a) * 0.05], [0.05, 0.02, 0.02, sin(a) * 0.045, cos(a) * 0.045], [0.3, 0.027, 0.027, sin(a) * 0.02, cos(a) * 0.02], [0.62, 0.02, 0.02]], Vector3(sin(a) * 0.13, 0, cos(a) * 0.13), _trim_wood)
	Kit.cyl(stool, 0.19, 0.18, 0.04, Vector3(0, 0.63, 0), Color("dcb87c"), 14)
	Kit.cyl(stool, 0.15, 0.18, 0.05, Vector3(0, 0.67, 0), Color("a8283c"), 14)


func _pegboard() -> void:
	Carve.box(self, Vector3(3.1, 0.8, 0.03), Vector3(-0.2, 2.3, -3.27), _pale, 0.006)
	for y in [1.9, 2.7]:
		Carve.box(self, Vector3(3.18, 0.05, 0.05), Vector3(-0.2, y, -3.265), _trim_wood, 0.01)
	for x in [-1.77, 1.37]:
		Carve.box(self, Vector3(0.05, 0.85, 0.05), Vector3(x, 2.3, -3.265), _trim_wood, 0.01)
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
	Carve.box(self, Vector3(0.032, 0.32, 0.026), Vector3(0.0, 2.27, z), _pale, 0.008)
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
	var unit := Carve.shelves(self, width - 0.02, 0.44, 2.1, [0.24] + rows.values())
	unit.position = at + Vector3(0.02, 0, 0)
	unit.rotation.y = -PI / 2
	Kit.solid(self, Vector3(0.6, 2.0, width + 0.1), at + Vector3(0.03, 1.0, 0))
	for i in 3:
		Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_0%d" % [1, 3, 4][i], at + Vector3(0.02, 0.24, (i - 1) * width * 0.3), 84 + i * 7, 0.3)
	for id in rows:
		_price_tag(id, at + Vector3(-0.225, rows[id] - 0.045, 0), at + Vector3(0.0, rows[id], -width / 2 + 0.24), (width - 0.48) / 4.0)


func _price_tag(id: String, tag_at: Vector3, stock_at: Vector3, gap: float) -> void:
	super(id, tag_at, stock_at, gap)
	var tag: Node3D = stock_spots[id].tag.get_parent()
	tag.scale = Vector3(0.7, 0.7, 1.0)
	tag.get_child(0).material_override = Kit.mat(Color("f6e6bf"), 0.12)
	tag.get_child(1).material_override = Kit.mat(Color("23614a"))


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
			var stand := Carve.cabinet(self, 1.12, 0.5, 0.915, 2, "panels")
			stand.position = Vector3(3.7, 0, 2.93)
			stand.rotation.y = -PI / 2
			Kit.solid(self, Vector3(0.6, 1.2, 1.2), Vector3(3.7, 0.6, 2.93))
			_price_tag("monitor", Vector3(3.395, 0.8, 2.93), Vector3(3.68, 0.915, 2.62), 0.31)
			show_stock()
		"seats":
			_bench_seats.visible = false
			for x in [0.55, 2.35]:
				var sofa := _settle(Vector3(x, 0, 3.22), 1.66, Color("a8283c"))
				var back := Carve.apron(1.66, 0.12, 1)
				for i in back.size():
					back[i].y = -back[i].y * 2.0 + (0.3 if i > 1 else 0.0)
				Carve.plate(sofa, back, 0.05, Vector3(0, 0.44, -0.23), _pale, 0.012)
				for k in 3:
					Carve.box(sofa, Vector3(0.5, 0.27, 0.07), Vector3((k - 1) * 0.53, 0.63, -0.185), Carve.mat(Color("a8283c"), Carve.PAINT, 0.9), 0.03)
		"pc_builds":
			var sign_node := Node3D.new()
			sign_node.position = Vector3(-3.95, 2.5, -0.9)
			sign_node.rotation.y = PI / 2
			add_child(sign_node)
			_plaque(sign_node, 1.5, 0.3)
			var words := Kit.label(sign_node, "CUSTOM PCs", Vector3(0, 0, 0.035), 0.18, Color("f6dfa4"))
			words.font = _serif
			Art.stand(self, "SM_Prop_Computer_Tower_03", Vector3(-3.72, 0.94, -0.35), 60, 0.72)
			Art.stand(self, "SM_Prop_Computer_Monitor_06", Vector3(-3.1, 0.94, -0.42), 0, 0.62)
			Art.stand(self, "SM_Prop_Computer_Keyboard_04", Vector3(-3.1, 0.94, -0.17), 0, 0.6)
		"helper":
			var desk := Carve.cabinet(self, 1.2, 0.58, 0.916, 2, "panels")
			desk.position = SAM_DESK
			desk.rotation.y = PI / 2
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


## A dark green sign board with a gold rim.
func _plaque(n: Node3D, w: float, h: float) -> void:
	Carve.box(n, Vector3(w, h, 0.05), Vector3.ZERO, Carve.gold(), 0.018)
	Carve.box(n, Vector3(w - 0.05, h - 0.05, 0.056), Vector3.ZERO, Carve.mat(Color("17443a"), Carve.PAINT, 0.6), 0.006)
	Carve.box(n, Vector3(w - 0.11, h - 0.11, 0.058), Vector3.ZERO, Carve.gold(), 0.002)
	Carve.box(n, Vector3(w - 0.122, h - 0.122, 0.06), Vector3.ZERO, Carve.mat(Color("1b4e42"), Carve.PAINT, 0.6), 0.002)


func _decor() -> void:
	# Shop sign behind the bench.
	var s := Node3D.new()
	s.position = Vector3(2.72, 2.1, -3.24)
	add_child(s)
	_plaque(s, 1.9, 0.84)
	Carve.plate(s, Carve.arch(0.8, 0.24, 0.24), 0.04, Vector3(0, 0.41, 0), Carve.gold(), 0.01)
	Carve.plate(s, Carve.arch(0.7, 0.19, 0.19), 0.05, Vector3(0, 0.42, 0), Carve.mat(Color("17443a"), Carve.PAINT, 0.6), 0.006)
	Carve.plate(s, Carve.bolt(0.17), 0.016, Vector3(0, 0.51, 0.032), Carve.gold(), 0.002)
	for row in [["FIG", 0.13, 0.36, Color("f6dfa4")], ["ELECTRONICS REPAIR", -0.19, 0.125, Color("f3ead0")]]:
		var l := Kit.label(s, row[0], Vector3(0, row[1], 0.035), row[2], row[3])
		l.font = _serif
		l.shaded = true
	# Cabinet with music gear under the sign.
	Carve.cabinet(self, 1.6, 0.48, 0.82, 3, "panels").position = Vector3(2.72, 0, -3.02)
	Kit.solid(self, Vector3(1.75, 1.0, 0.55), Vector3(2.72, 0.5, -3.02))
	Art.stand(self, "SM_Prop_Music_Boombox_01", Vector3(2.3, 0.82, -3.05), 8, 0.72)
	Art.stand(self, "SM_Prop_Music_Turntable_01", Vector3(3.08, 0.82, -3.05), -6, 0.72)
	# Pictures in thick gilded frames.
	for y in [-1.25, -0.55]:
		var frame := Node3D.new()
		frame.position = Vector3(-3.97, 1.95, y)
		frame.rotation = Vector3(0, PI / 2, 0.025 * signf(y + 0.9))
		add_child(frame)
		Carve.box(frame, Vector3(0.56, 0.62, 0.05), Vector3.ZERO, _ochre, 0.018)
		Carve.box(frame, Vector3(0.46, 0.52, 0.052), Vector3(0, 0, 0.001), Carve.mat(Color("f0dfb6"), Carve.PAINT), 0.003)
		Kit.cyl(frame, 0.19, 0.19, 0.012, Vector3(0, 0.02, 0.028), Color("24202b"), 24).rotation.x = PI / 2
		Kit.cyl(frame, 0.065, 0.065, 0.014, Vector3(0, 0.02, 0.029), Color("a8283c") if y < -1.0 else Color("2f7478"), 18).rotation.x = PI / 2
		Kit.cyl(frame, 0.008, 0.008, 0.016, Vector3(0, 0.02, 0.029), CREAM, 8).rotation.x = PI / 2
		Kit.box(frame, Vector3(0.16, 0.03, 0.006), Vector3(0, -0.215, 0.028), Carve.GOLD, 0.002)
	Art.stand(self, "SM_Prop_Notice_Board_01", Vector3(-3.95, 1.45, 2.65), 90, 0.72)
	Art.stand(self, "SM_Prop_Planter_Plant_01", Vector3(-3.55, 0, 3.15), 30, 0.8)
	Art.stand(self, "SM_Prop_Gumball_Machine_01", Vector3(-1.72, 0, 3.38), 180, 1.0)
	var bin := Node3D.new()
	bin.position = Vector3(1.02, 0, -0.35)
	add_child(bin)
	Carve.loft(bin, [[0.0, 0.11, 0.11], [0.03, 0.12, 0.12], [0.36, 0.15, 0.15], [0.4, 0.16, 0.16]], Vector3.ZERO, _green)
	Carve.loft(bin, [[0.0, 0.135, 0.135], [0.002, 0.135, 0.135]], Vector3(0, 0.4, 0), Carve.mat(Color("241a20"), Carve.PAINT))
	Carve.plate(bin, Carve.bolt(0.13), 0.01, Vector3(0, 0.2, 0.14), Carve.gold()).rotation.x = 0.09


func _clutter() -> void:
	# A patterned rug, boxes of old gear, a clock and shelves of things people never collected.
	for r in [[1.05, "5a2c3a"], [0.98, "d9ae64"], [0.95, "5a2c3a"], [0.74, "285f58"], [0.44, "d9ae64"], [0.41, "5a2c3a"]]:
		Kit.cyl(self, r[0], r[0], 0.012, Vector3(0.9, 0.006 + (1.05 - r[0]) * 0.006, 1.35), Color(r[1]), 28)
	for i in 14:
		var a := TAU * i / 14
		var d := Kit.box(self, Vector3(0.13, 0.004, 0.13), Vector3(0.9 + sin(a) * 0.57, 0.0145, 1.35 + cos(a) * 0.57), Color("d9ae64"), 0.001)
		d.rotation.y = a + PI / 4
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_03", Vector3(1.72, 0, -2.98), 12, 0.42)
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_01", Vector3(1.7, 0.34, -2.98), -8, 0.5)
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_06", Vector3(3.66, 0, 0.08), 96, 0.42)
	Art.stand(self, "SM_Prop_Warehouse_Cardboard_Box_04", Vector3(-1.05, 0, 3.4), 172, 0.42)
	var dial := Node3D.new()
	dial.position = Vector3(-2.75, 2.36, -3.27)
	add_child(dial)
	Kit.cyl(dial, 0.27, 0.27, 0.06, Vector3.ZERO, Color("8c4f42"), 24).rotation.x = PI / 2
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
		Carve.box(self, Vector3(1.5, 0.045, 0.32), Vector3(-2.95, y, -3.12), _pale, 0.01)
		for x in [-3.55, -2.35]:
			Kit.box(self, Vector3(0.03, 0.14, 0.03), Vector3(x, y - 0.09, -3.27), Color("3b3f4a"), 0.005)
			Kit.box(self, Vector3(0.026, 0.026, 0.26), Vector3(x, y - 0.035, -3.14), Color("3b3f4a"), 0.005)
	Art.stand(self, "SM_Prop_Computer_Radio_01", Vector3(-3.3, 1.745, -3.12), 6, 0.72)
	Art.stand(self, "SM_Prop_Computer_Camera_Small_03", Vector3(-2.85, 1.745, -3.08), -10, 1.0)
	Art.stand(self, "SM_Prop_Computer_Phone_Cordless_02", Vector3(-2.5, 1.745, -3.1), 10, 1.0)
	Art.stand(self, "SM_Prop_Computer_Gaming_Console_01", Vector3(-3.5, 1.305, -3.14), 30, 0.7)
	Art.stand(self, "SM_Prop_Computer_Modem_02", Vector3(-3.18, 1.305, -3.1), 0, 1.0)
	Art.stand(self, "SM_Prop_Computer_Printer_01", Vector3(-2.68, 1.305, -3.08), -4, 0.62)
	Kit.ball(self, 0.045, Vector3(-2.05, 2.2, 3.52), Carve.GOLD)


## The door opens for anyone walking through it.
func _process(delta: float) -> void:
	super(delta)
	var open := false
	for p: Customer in get_tree().get_nodes_in_group("people"):
		if p.walking and absf(p.global_position.x + 2.52) < 0.9 and p.global_position.z > 2.7 and p.global_position.z < 5.4:
			open = true
	_door.rotation.y = lerp_angle(_door.rotation.y, -1.75 if open else 0.0, minf(1.0, delta * (9.0 if open else 4.0)))


## Light follows the day: pale mornings, golden afternoons, blue dusk outside.
func set_clock(minutes: int) -> void:
	super(minutes)
	var t := clampf((minutes - 540) / 540.0, 0.0, 1.0)
	_sun.light_color = Color("ffdca6").lerp(Color("ff9a58"), t)
	_sun.light_energy = lerpf(2.6, 1.7, t * t)
	_sun.rotation_degrees = Vector3(lerpf(-38, -24, t), lerpf(34, 12, t), 0)
	_daylight.light_color = Color("c3d8ea").lerp(Color("7d86c4"), t * t)
	_daylight.light_energy = lerpf(0.95, 0.4, t * t)
	var mist := Color("9fb6c6").lerp(Color("414a72"), t * t)
	_air.background_color = mist
	_air.fog_light_color = mist


func _lights() -> void:
	_air.background_mode = Environment.BG_COLOR
	_air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_air.ambient_light_color = Color("a995bd")
	_air.ambient_light_energy = 0.68
	_air.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	# Cold mist that only starts out on the street.
	_air.fog_enabled = true
	_air.fog_mode = Environment.FOG_MODE_DEPTH
	_air.fog_depth_begin = 7.0
	_air.fog_depth_end = 34.0
	_air.fog_depth_curve = 0.8
	_air.fog_density = 0.85
	_air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_air.tonemap_white = 1.7
	_air.ssao_enabled = true
	_air.ssao_radius = 0.7
	_air.ssao_intensity = 2.8
	_air.ssil_enabled = true
	_air.ssil_intensity = 1.0
	_air.glow_enabled = true
	_air.glow_intensity = 0.5
	_air.adjustment_enabled = true
	_air.adjustment_saturation = 1.0
	_air.adjustment_contrast = 1.05
	var we := WorldEnvironment.new()
	we.environment = _air
	add_child(we)
	_sun.shadow_enabled = true
	_sun.shadow_blur = 1.2
	_sun.light_cull_mask = 1
	_sun.directional_shadow_max_distance = 20.0
	add_child(_sun)
	for l in [[Vector3(-0.2, 2.42, -1.75), 1.75, true], [Vector3(-1.6, 2.42, 1.5), 1.45, true], [Vector3(2.6, 2.42, 1.5), 1.15, false], [Vector3(2.6, 2.42, -1.7), 1.0, false]]:
		var o := OmniLight3D.new()
		o.position = l[0] - Vector3(0, 0.1, 0)
		o.light_energy = l[1]
		o.light_color = Color("ffd08a")
		o.omni_range = 5.6
		o.omni_attenuation = 1.15
		o.shadow_enabled = l[2]
		o.light_cull_mask = 1
		add_child(o)
		Carve.lantern(self, l[0], 3.0)
	set_clock(540)
