class_name Kit
## Builds the game's look: flat-coloured, bevelled low-poly shapes.

static var _mats := {}
static var _boxes := {}


static func mat(color: Color, glow := 0.0, metal := 0.0) -> StandardMaterial3D:
	var key := [color, glow, metal]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.vertex_color_use_as_albedo = true  # bevels are a touch lighter, like worn edges
		m.roughness = 0.45 if metal > 0.0 else 0.85
		m.metallic = metal
		if color.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if glow > 0.0:
			m.emission_enabled = true
			m.emission = color
			m.emission_energy_multiplier = glow
		_mats[key] = m
	return _mats[key]


static func add(parent: Node, mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = material
	parent.add_child(mi)
	return mi


static func box(parent: Node, size: Vector3, pos: Vector3, color: Color, bevel := 0.015, glow := 0.0, metal := 0.0) -> MeshInstance3D:
	return add(parent, bevel_box(size, bevel), pos, mat(color, glow, metal))


static func cyl(parent: Node, top: float, bottom: float, height: float, pos: Vector3, color: Color, sides := 10, glow := 0.0, metal := 0.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = sides
	c.rings = 0
	return add(parent, flat(c), pos, mat(color, glow, metal))


static func ball(parent: Node, radius: float, pos: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = 10
	s.rings = 5
	return add(parent, flat(s), pos, mat(color, glow))


static func label(parent: Node, text: String, pos: Vector3, size: float, color: Color, face_up := false) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = 64
	l.pixel_size = size / 64.0
	l.modulate = color
	l.outline_size = 0
	l.position = pos
	if face_up:
		l.rotation.x = -PI / 2
	parent.add_child(l)
	return l


## Invisible wall the player bumps into.
static func solid(parent: Node, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.add_child(shape(size))
	parent.add_child(body)


static func shape(size: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	cs.shape = b
	return cs


static func flat(mesh: Mesh) -> ArrayMesh:
	var src := SurfaceTool.new()
	src.create_from(mesh, 0)
	src.deindex()
	var verts: PackedVector3Array = src.commit_to_arrays()[Mesh.ARRAY_VERTEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, verts.size(), 3):
		var n := (verts[i + 2] - verts[i]).cross(verts[i + 1] - verts[i])
		if n.length_squared() < 1e-14:
			continue
		for k in 3:
			st.set_color(Color(0.95, 0.95, 0.95))
			st.set_normal(n.normalized())
			st.add_vertex(verts[i + k])
	return st.commit()


static func bevel_box(size: Vector3, bevel: float) -> ArrayMesh:
	var h := size / 2.0
	var c := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.6)
	var key := [size, c]
	if _boxes.has(key):
		return _boxes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in 3:
		var b := (a + 1) % 3
		var t := (a + 2) % 3
		for sa in [-1, 1]:
			var face: Array[Vector3] = []
			for s in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var v := Vector3.ZERO
				v[a] = sa * h[a]
				v[b] = s[0] * (h[b] - c)
				v[t] = s[1] * (h[t] - c)
				face.append(v)
			_poly(st, face, 0.9)
			for sb in [-1, 1]:
				var edge: Array[Vector3] = []
				for s in [[0, -1], [0, 1], [1, 1], [1, -1]]:
					var v := Vector3.ZERO
					v[a] = sa * (h[a] - c * s[0])
					v[b] = sb * (h[b] - c * (1 - s[0]))
					v[t] = s[1] * (h[t] - c)
					edge.append(v)
				_poly(st, edge)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			for sz in [-1, 1]:
				var corner: Array[Vector3] = []
				for a in 3:
					var v := h - Vector3(c, c, c)
					v[a] = h[a]
					corner.append(v * Vector3(sx, sy, sz))
				_poly(st, corner)
	var mesh := st.commit()
	_boxes[key] = mesh
	return mesh


## Flat block with its four upright corners cut off, like a moulded case.
static func slab(parent: Node, size: Vector3, pos: Vector3, color: Color, corner := 0.02, glow := 0.0, metal := 0.0) -> MeshInstance3D:
	return add(parent, slab_mesh(size, corner), pos, mat(color, glow, metal))


## The walls of an open case with the same cut corners.
static func ring(parent: Node, size: Vector3, pos: Vector3, color: Color, corner := 0.02, wall := 0.018) -> MeshInstance3D:
	return add(parent, slab_mesh(size, corner, wall), pos, mat(color))


static func _outline(w: float, d: float, corner: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var c := corner * 0.3
	for k in 4:
		var sx: float = [1, -1, -1, 1][k]
		var sz: float = [1, 1, -1, -1][k]
		var turn: Array[Vector2] = [Vector2(w, d - corner), Vector2(w - c, d - c), Vector2(w - corner, d)]
		if k % 2 == 1:
			turn.reverse()
		for v in turn:
			out.append(Vector2(v.x * sx, v.y * sz))
	return out


static func slab_mesh(size: Vector3, corner: float, wall := 0.0) -> ArrayMesh:
	var key := [size, corner, wall, "slab"]
	if _boxes.has(key):
		return _boxes[key]
	var b := minf(0.004, size.y * 0.3)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := _outline(size.x / 2, size.z / 2, corner)
	var top := _outline(size.x / 2 - b, size.z / 2 - b, corner - b * 0.5)
	var inner := _outline(size.x / 2 - wall, size.z / 2 - wall, maxf(corner - wall * 0.5, 0.002))
	var h := size.y / 2
	var n := side.size()
	for i in n:
		var j := (i + 1) % n
		_poly(st, _quad(side[i], side[j], -h + b, h - b))
		for y in [-1, 1]:
			_poly(st, [Vector3(side[i].x, y * (h - b), side[i].y), Vector3(side[j].x, y * (h - b), side[j].y), Vector3(top[j].x, y * h, top[j].y), Vector3(top[i].x, y * h, top[i].y)] as Array[Vector3])
			if wall > 0.0:
				_poly(st, [Vector3(top[i].x, y * h, top[i].y), Vector3(top[j].x, y * h, top[j].y), Vector3(inner[j].x, y * h, inner[j].y), Vector3(inner[i].x, y * h, inner[i].y)] as Array[Vector3], 0.92)
		if wall > 0.0:
			_poly(st, _quad(inner[i], inner[j], -h, h), 0.8, true)
	if wall <= 0.0:
		for y in [-h, h]:
			var face: Array[Vector3] = []
			for v in top:
				face.append(Vector3(v.x, y, v.y))
			_poly(st, face, 0.92)
	var mesh := st.commit()
	_boxes[key] = mesh
	return mesh


static func _quad(a: Vector2, b: Vector2, low: float, high: float) -> Array[Vector3]:
	return [Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(b.x, high, b.y), Vector3(a.x, high, a.y)]


## Convex polygon on a shape centred on the origin, wound to face outwards.
static func _poly(st: SurfaceTool, p: Array[Vector3], shade := 1.0, inward := false) -> void:
	var n := (p[2] - p[0]).cross(p[1] - p[0]).normalized()
	if (n.dot(p[0] + p[1] + p[2]) < 0.0) != inward:
		p.reverse()
		n = -n
	for i in range(1, p.size() - 1):
		for v in [p[0], p[i], p[i + 1]]:
			st.set_color(Color(shade, shade, shade))
			st.set_normal(n)
			st.add_vertex(v)


## A bendy cable from a to b that arches upward.
static func cable_mesh(a: Vector3, b: Vector3, arch: float, radius: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 14
	var sides := 6
	var rings: Array = []
	for i in steps + 1:
		var t := float(i) / steps
		var p := a.lerp(b, smoothstep(0.0, 1.0, t))
		p.x = lerpf(a.x, b.x, t)
		p.y += sin(t * PI) * arch
		var ring: Array[Vector3] = []
		for s in sides:
			var ang := TAU * s / sides
			ring.append(p + Vector3(0, cos(ang), sin(ang)) * radius)
		rings.append(ring)
	for i in steps:
		for s in sides:
			var s2 := (s + 1) % sides
			var mid: Vector3 = (rings[i][s] + rings[i][s2]) / 2.0
			var centre: Vector3 = (rings[i][0] + rings[i][3]) / 2.0
			for v in [rings[i][s], rings[i + 1][s], rings[i + 1][s2], rings[i][s], rings[i + 1][s2], rings[i][s2]]:
				st.set_color(Color.WHITE)
				st.set_normal((mid - centre).normalized())
				st.add_vertex(v)
	return st.commit()


## A round tube through all the points, for cables and hair that lie flat.
static func tube(points: Array[Vector3], radius: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 6
	var rings: Array = []
	for i in points.size():
		var along := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var across := along.cross(Vector3.UP).normalized()
		var ring: Array[Vector3] = []
		for s in sides:
			var ang := TAU * s / sides
			ring.append(points[i] + (across * cos(ang) + across.cross(along) * sin(ang)) * radius)
		rings.append(ring)
	for i in points.size() - 1:
		for s in sides:
			var s2 := (s + 1) % sides
			var out: Vector3 = ((rings[i][s] + rings[i][s2]) / 2.0 - points[i]).normalized()
			var quad := [rings[i][s], rings[i + 1][s], rings[i + 1][s2], rings[i][s], rings[i + 1][s2], rings[i][s2]]
			if (quad[2] - quad[0]).cross(quad[1] - quad[0]).dot(out) < 0.0:
				quad.reverse()
			for v: Vector3 in quad:
				st.set_color(Color.WHITE)
				st.set_normal(out)
				st.add_vertex(v)
	return st.commit()


## Gold tint over every mesh under a node, used for "you can click this".
static func highlight(node: Node, on: bool) -> void:
	if node is GeometryInstance3D and not node is Label3D:
		node.material_overlay = mat(Color(1.0, 0.85, 0.35, 0.2), 0.35) if on else null
	for c in node.get_children():
		highlight(c, on)
