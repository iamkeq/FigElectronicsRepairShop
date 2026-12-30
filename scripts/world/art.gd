class_name Art
## Places Synty models and textures. The packs are licensed and stay out of git, so check
## ready() first: without them the shop falls back to its own simpler models (see Kit).

const ROOT := "res://assets/Synty/"
const FOLDERS := ["PolygonShops/Prefabs/Props/", "PolygonShops/Prefabs/Buildings/", "PolygonShops/Prefabs/Signs/", "PolygonCity/Prefabs/Props/",
	"PolygonCity/Prefabs/Buildings/", "PolygonCity/Prefabs/Vehicles/", "PolygonCity/Prefabs/Environments/",
	"PolygonShops/Prefabs/Environments/", "PolygonShops/Prefabs/Generic/"]

static var _scenes := {}
static var _surfaces := {}
static var _tints := {}


static func ready() -> bool:
	return _scene("SM_Prop_Arcade_Machine_Space_01") != null


static func _scene(id: String) -> PackedScene:
	if not _scenes.has(id):
		_scenes[id] = null
		for f in FOLDERS:
			var path: String = ROOT + f + id + ".tscn"
			if ResourceLoader.exists(path):
				_scenes[id] = load(path)
				break
	return _scenes[id]


## A model at pos, turned yaw degrees. Scale can be a number or a Vector3.
static func put(parent: Node, id: String, pos: Vector3, yaw := 0.0, scale: Variant = 1.0) -> Node3D:
	var scene := _scene(id)
	var n: Node3D = scene.instantiate() if scene else Node3D.new()
	if scene == null:
		push_warning("Missing model: " + id)
	_strip(n)
	n.position = pos
	n.rotation_degrees = Vector3(0, yaw, 0)
	n.scale = scale if scale is Vector3 else Vector3.ONE * float(scale)
	parent.add_child(n)
	return n


## The shop adds its own simple walls, so the models' colliders are not needed.
static func _strip(n: Node) -> void:
	for c in n.get_children():
		if c is CollisionObject3D:
			n.remove_child(c)
			c.free()
		else:
			_strip(c)


## Multiplies a model's colours, so one model can come in several.
static func tint(n: Node, colour: Color) -> Node:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var m: Material = n.get_active_material(i)
			if m is BaseMaterial3D and m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
				var key := [m, colour]
				if not _tints.has(key):
					var copy := m.duplicate() as BaseMaterial3D
					copy.albedo_color *= colour
					_tints[key] = copy
				n.set_surface_override_material(i, _tints[key])
	for c in n.get_children():
		tint(c, colour)
	return n


## A repeating building texture laid on in world space, "metres" wide per repeat.
static func surface(texture: String, colour := Color.WHITE, metres := 2.5, rough := 0.85) -> StandardMaterial3D:
	var key := [texture, colour, metres, rough]
	if not _surfaces.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(ROOT + "PolygonShops/Textures/" + texture + ".png")
		m.albedo_color = colour
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE / metres
		m.roughness = rough
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_surfaces[key] = m
	return _surfaces[key]


static func slab(parent: Node, size: Vector3, pos: Vector3, material: Material, bevel := 0.01) -> MeshInstance3D:
	return Kit.add(parent, Kit.bevel_box(size, bevel), pos, material)


## Bounds of everything visible in a model, in its parent's space.
static func bounds(n: Node3D) -> AABB:
	return _bounds(n, Transform3D.IDENTITY)


static func _bounds(n: Node, t: Transform3D) -> AABB:
	var out := AABB()
	if n is Node3D:
		t = t * n.transform
	if n is MeshInstance3D and n.mesh:
		out = t * n.get_aabb()
	for c in n.get_children():
		var b := _bounds(c, t)
		if b.size != Vector3.ZERO:
			out = b if out.size == Vector3.ZERO else out.merge(b)
	return out


## Like put(), but pos is the middle of the model's underside.
static func stand(parent: Node, id: String, pos: Vector3, yaw := 0.0, scale: Variant = 1.0) -> Node3D:
	var n := put(parent, id, Vector3.ZERO, yaw, scale)
	var b := bounds(n)
	n.position = pos - Vector3(b.get_center().x, b.position.y, b.get_center().z)
	return n
