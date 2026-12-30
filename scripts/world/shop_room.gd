class_name ShopRoom extends Node3D
## Builds the shop: walls, counter, workbench, shelf, street outside and lighting.

const WALL := Color("1f6b63")
const TRIM := Color("e8b25a")
const WOOD := Color("c57a3f")
const DARK_WOOD := Color("7a4329")
const PURPLE := Color("4b3566")

var stock_spots := {}
var door_sign: Label3D
var door_sign_node := Node3D.new()
var computer := Node3D.new()


func _ready() -> void:
	_shell()
	_front()
	_counter()
	_workbench()
	_shelf()
	_decor()
	_lights()
	Shop.changed.connect(show_stock)
	show_stock()


func _shell() -> void:
	for i in 16:
		var shade := [WOOD.darkened(0.28), WOOD.darkened(0.34), WOOD.darkened(0.24)][i % 3] as Color
		Kit.box(self, Vector3(0.495, 0.1, 7.0), Vector3(-3.75 + i * 0.5, -0.05, 0.2), shade, 0.008)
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
		for i in 9:
			Kit.box(self, Vector3(0.025, 0.78, 0.05), Vector3(inner, 0.57, -3.0 + i * 0.8), WALL.darkened(0.25), 0.006)
	for y in [0.09, 1.0, 2.82]:
		Kit.box(self, Vector3(8.0, 0.16 if y < 0.5 else 0.06, 0.05), Vector3(0, y, -3.285), DARK_WOOD if y < 0.5 else TRIM, 0.012)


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
	Kit.box(self, Vector3(4.6, 0.86, 0.55), Vector3(-1.7, 0.43, -0.35), PURPLE, 0.02)
	Kit.box(self, Vector3(4.75, 0.08, 0.72), Vector3(-1.65, 0.9, -0.35), WOOD, 0.02)
	for i in 6:
		Kit.box(self, Vector3(0.64, 0.6, 0.03), Vector3(-3.6 + i * 0.76, 0.45, -0.065), Color("63498a"), 0.015)
		Kit.box(self, Vector3(0.12, 0.12, 0.03), Vector3(-3.6 + i * 0.76, 0.45, -0.05), TRIM, 0.015)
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
	var x := 3.72
	Kit.box(self, Vector3(0.05, 2.0, 2.0), Vector3(3.95, 1.0, 1.2), DARK_WOOD, 0.01)
	for z in [0.2, 2.2]:
		Kit.box(self, Vector3(0.5, 2.05, 0.06), Vector3(x, 1.02, z), DARK_WOOD, 0.015)
	for y in [0.25, 0.8, 1.35, 1.98]:
		Kit.box(self, Vector3(0.5, 0.05, 1.96), Vector3(x, y, 1.2), WOOD, 0.012)
	Kit.solid(self, Vector3(0.6, 2.0, 2.1), Vector3(3.75, 1.0, 1.2))
	var rows := {"headphones": 1.38, "battery": 0.83, "cable": 0.28}
	for id in rows:
		var tag := Node3D.new()
		tag.position = Vector3(3.455, rows[id] - 0.03, 1.2)
		tag.rotation.y = -PI / 2
		add_child(tag)
		Kit.box(tag, Vector3(0.62, 0.1, 0.02), Vector3.ZERO, Color("fff0cf"), 0.005)
		var spot := Node3D.new()
		spot.position = Vector3(3.68, rows[id], 0.42)
		add_child(spot)
		stock_spots[id] = {"tag": Kit.label(tag, "", Vector3(0, 0, 0.013), 0.055, Color("4b3566")), "spot": spot}


func show_stock() -> void:
	for id in stock_spots:
		var s: Dictionary = stock_spots[id]
		s.tag.text = "%s  $%d" % [Shop.ITEMS[id].name, Shop.prices[id]]
		for c in s.spot.get_children():
			c.queue_free()
		for i in mini(Shop.stock[id], 10):
			var at := Vector3(-0.1 + 0.2 * (i / 5), 0, (i % 5) * 0.38)
			match id:
				"battery":
					Kit.cyl(s.spot, 0.045, 0.045, 0.18, at + Vector3(0, 0.09, 0), Color("2f3350"), 8)
					Kit.cyl(s.spot, 0.046, 0.046, 0.07, at + Vector3(0, 0.2, 0), Color("f5a742"), 8)
					Kit.cyl(s.spot, 0.018, 0.018, 0.025, at + Vector3(0, 0.245, 0), Color("d9dbe6"), 8)
				"cable":
					Kit.box(s.spot, Vector3(0.07, 0.3, 0.2), at + Vector3(0, 0.15, 0), Color("4fb3a5"), 0.01)
					Kit.cyl(s.spot, 0.06, 0.06, 0.02, at + Vector3(-0.04, 0.15, 0), Color("fff0cf"), 10).rotation.z = PI / 2
				"headphones":
					Kit.box(s.spot, Vector3(0.05, 0.03, 0.24), at + Vector3(0, 0.28, 0), Color("e2574c"), 0.012)
					for z in [-0.11, 0.11]:
						Kit.box(s.spot, Vector3(0.05, 0.2, 0.025), at + Vector3(0, 0.19, z), Color("e2574c"), 0.01)
						Kit.cyl(s.spot, 0.07, 0.07, 0.05, at + Vector3(0, 0.09, z), Color("3a3047"), 10).rotation.x = PI / 2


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
	for p in [[-1.6, Color("e2574c"), Color("f2c14e")], [0.6, Color("f2c14e"), Color("4b3566")], [2.0, Color("8f62b5"), Color("7ff0e0")]]:
		Kit.box(self, Vector3(0.03, 0.85, 0.62), Vector3(-3.97, 1.85, p[0]), Color("fff0cf"), 0.008)
		Kit.box(self, Vector3(0.03, 0.75, 0.52), Vector3(-3.96, 1.85, p[0]), p[1], 0.005)
		Kit.cyl(self, 0.16, 0.16, 0.02, Vector3(-3.945, 1.92, p[0]), p[2], 10).rotation.z = PI / 2
		Kit.box(self, Vector3(0.02, 0.05, 0.34), Vector3(-3.945, 1.62, p[0]), p[2], 0.004)
	Kit.cyl(self, 0.2, 0.15, 0.36, Vector3(-3.6, 0.18, 1.3), Color("d9694a"), 8)
	for i in 8:
		var leaf := Kit.box(self, Vector3(0.1, 0.7, 0.03), Vector3(-3.6, 0.65, 1.3), Color("4d9a5b").lightened(0.06 * (i % 3)), 0.012)
		leaf.rotation = Vector3(0.45, i * TAU / 8, 0)
		leaf.position += leaf.basis * Vector3(0, 0.1, 0)


func _lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("f3b784")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a793d6")
	env.ambient_light_energy = 0.5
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
