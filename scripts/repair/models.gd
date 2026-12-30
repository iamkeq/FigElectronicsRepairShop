class_name DeviceModels
## The devices and their parts from devices.glb, made by tools/blender/devices.py. Looks only: the clickable boxes stay in the scripts.

const TINTS := ["aa00a1", "aa00a2", "aa00a3", "aa00a4"]  ## the main color, its shadow, its highlight and a light

static var _meshes := {}
static var _painted := {}


static func put(parent: Node, id: String, at := Vector3.ZERO, tint := Color.WHITE, glow := Color("8fc7ff")) -> MeshInstance3D:
	if _meshes.is_empty():
		var all: Node3D = load("res://assets/store/devices.glb").instantiate()
		for m: MeshInstance3D in all.find_children("*", "MeshInstance3D", true, false):
			_meshes[String(m.name)] = m.mesh
		all.free()
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[id]
	mi.position = at
	for i in mi.mesh.get_surface_count():
		var m: BaseMaterial3D = mi.mesh.surface_get_material(i)
		var k := TINTS.find(m.resource_name.substr(2, 6))
		if k >= 0:
			mi.set_surface_override_material(i, _paint(m, [tint, tint.darkened(0.24), tint.lightened(0.16), glow][k], k == 3))
	parent.add_child(mi)
	return mi


static func _paint(m: BaseMaterial3D, color: Color, lit: bool) -> BaseMaterial3D:
	var key := [m, color]
	if not _painted.has(key):
		var c: BaseMaterial3D = m.duplicate()
		if lit:
			c.emission = color
		else:
			c.albedo_color = color
		_painted[key] = c
	return _painted[key]
