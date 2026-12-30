class_name Carve
## Carved, slightly crooked furniture parts with a hand-painted finish.

enum { PAINT, WOOD, FLOOR, PAPER }

const GOLD := Color("e0a94e")
static var _mats := {}


static func mat(colour: Color, kind := WOOD, gloss := 0.62, accent := Color.WHITE) -> ShaderMaterial:
	var key := [colour, kind, gloss, accent]
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = preload("res://scripts/world/painted.gdshader")
		m.set_shader_parameter("colour", colour)
		m.set_shader_parameter("kind", kind)
		m.set_shader_parameter("gloss", gloss)
		m.set_shader_parameter("accent", accent)
		_mats[key] = m
	return _mats[key]


static func _add(parent: Node, mesh: Mesh, pos: Vector3, material: Material, size: Vector3) -> MeshInstance3D:
	var mi := Kit.add(parent, mesh, pos, material)
	mi.set_instance_shader_parameter("grain", size.max_axis_index())
	return mi


static func box(parent: Node, size: Vector3, pos: Vector3, material: Material, bevel := 0.01) -> MeshInstance3D:
	return _add(parent, Kit.bevel_box(size, bevel), pos, material, size)


## A turned or flared post. Each ring is [height, half width, half depth, lean x, lean z].
static func loft(parent: Node, rings: Array, pos: Vector3, material: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var loops: Array = []
	for r in rings:
		var hx: float = r[1]
		var hz: float = r[2]
		var c := minf(hx, hz) * 0.42
		var loop: Array[Vector3] = []
		for p in [[hx, -hz + c], [hx, hz - c], [hx - c, hz], [-hx + c, hz], [-hx, hz - c], [-hx, -hz + c], [-hx + c, -hz], [hx - c, -hz]]:
			loop.append(Vector3(p[0] + (r[3] if r.size() > 3 else 0.0), r[0], p[1] + (r[4] if r.size() > 4 else 0.0)))
		loops.append(loop)
	for i in loops.size() - 1:
		var mid: Vector3 = (loops[i][0] + loops[i][4] + loops[i + 1][0] + loops[i + 1][4]) / 4.0
		for k in 8:
			var j := (k + 1) % 8
			var quad: Array[Vector3] = [loops[i][k], loops[i][j], loops[i + 1][j], loops[i + 1][k]]
			var out: Vector3 = (quad[0] + quad[1] + quad[2] + quad[3]) / 4.0 - mid
			_face(st, quad, Vector3(out.x, 0, out.z), 1.0 if k % 2 == 1 else 0.9)
	_face(st, loops[0], Vector3.DOWN, 0.9)
	_face(st, loops[-1], Vector3.UP, 1.0)
	return _add(parent, st.commit(), pos, material, Vector3(0, 1, 0))


static func _face(st: SurfaceTool, p: Array, out: Vector3, shade: float) -> void:
	var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0])
	if n.length_squared() < 1e-16:
		n = (p[3 % p.size()] - p[0]).cross(p[2] - p[0]) if p.size() > 3 else n
	if n.length_squared() < 1e-16:
		return
	n = n.normalized()
	var order := p.duplicate()
	if n.dot(out) < 0.0:
		order.reverse()
		n = -n
	for i in range(1, order.size() - 1):
		for v in [order[0], order[i], order[i + 1]]:
			st.set_color(Color(shade, shade, shade))
			st.set_normal(n)
			st.add_vertex(v)


## A flat cut-out standing upright and facing +z, with a chamfered front edge.
static func plate(parent: Node, outline: PackedVector2Array, depth: float, pos: Vector3, material: Material, chamfer := 0.0, axis := 0) -> MeshInstance3D:
	if Geometry2D.is_polygon_clockwise(outline):
		outline.reverse()
	var centre := Vector2.ZERO
	for p in outline:
		centre += p / outline.size()
	var front := PackedVector2Array()
	for p in outline:
		front.append(p + (centre - p).normalized() * chamfer)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(outline)
	for i in range(0, tris.size(), 3):
		var t: Array = []
		var b: Array = []
		for k in 3:
			var f := front[tris[i + k]]
			var o := outline[tris[i + k]]
			t.append(Vector3(f.x, f.y, depth / 2))
			b.append(Vector3(o.x, o.y, -depth / 2))
		_face(st, t, Vector3.BACK, 0.9)
		_face(st, b, Vector3.FORWARD, 0.9)
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var out := Vector3(b.y - a.y, a.x - b.x, 0)
		var fa := front[i]
		var fb := front[(i + 1) % outline.size()]
		var z := depth / 2 - chamfer
		_face(st, [Vector3(a.x, a.y, -depth / 2), Vector3(b.x, b.y, -depth / 2), Vector3(b.x, b.y, z), Vector3(a.x, a.y, z)], out, 0.9)
		if chamfer > 0.0:
			_face(st, [Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(fb.x, fb.y, depth / 2), Vector3(fa.x, fa.y, depth / 2)], out + Vector3.BACK * 0.01, 1.0)
	return _add(parent, st.commit(), pos, material, Vector3(1, 0, 0) if axis == 0 else Vector3(0, 1, 0))


## --- Outlines for plate() ---

## A panel with an arched top. y runs up from 0.
static func arch(w: float, h: float, rise: float) -> PackedVector2Array:
	var p := PackedVector2Array([Vector2(-w / 2, 0), Vector2(w / 2, 0)])
	for i in 11:
		var a := PI * i / 10
		p.append(Vector2(cos(a) * w / 2, h - rise + sin(a) * rise))
	return p


## The wood left over above a pointed window arch.
static func spandrel(w: float, h: float, foot: float, rise: float) -> PackedVector2Array:
	var p := PackedVector2Array([Vector2(w / 2, h), Vector2(-w / 2, h), Vector2(-w / 2, 0)])
	for i in 13:
		var x := lerpf(-1.0, 1.0, i / 12.0)
		p.append(Vector2(x * (w / 2 - foot), rise * (1.0 - pow(absf(x), 1.7))))
	p.append(Vector2(w / 2, 0))
	return p


## A strip with a wavy bottom edge, hung under shelves.
static func apron(w: float, h: float, waves: int) -> PackedVector2Array:
	var p := PackedVector2Array([Vector2(w / 2, 0), Vector2(-w / 2, 0)])
	var n := waves * 8
	for i in n + 1:
		var t := float(i) / n
		p.append(Vector2(-w / 2 + w * t, -h * (0.62 - 0.38 * cos(t * TAU * waves))))
	return p


static func bolt(s: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(0.12, 0.5) * s, Vector2(-0.3, -0.06) * s, Vector2(-0.04, -0.06) * s, Vector2(-0.14, -0.5) * s, Vector2(0.3, 0.1) * s, Vector2(0.05, 0.1) * s])


## --- Finished pieces ---

static func gold() -> StandardMaterial3D:
	return Kit.mat(GOLD, 0.0, 0.35)


## Shop furniture with a cream top, plum body and flared posts. It faces +z.
## front and back are "panels", "drawers" or "".
static func cabinet(parent: Node, w: float, d: float, h: float, bays: int, front: String, back := "") -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	var plum := mat(Color("71464a"))
	var dark := mat(Color("4b2d38"))
	var cream := mat(Color("e6c587"), WOOD, 0.42)
	box(n, Vector3(w + 0.1, 0.045, d + 0.08), Vector3(0, h - 0.0225, 0), cream, 0.012)
	box(n, Vector3(w + 0.05, 0.03, d + 0.04), Vector3(0, h - 0.058, 0), mat(Color("b98a55")), 0.01)
	box(n, Vector3(w - 0.04, 0.03, d - 0.04), Vector3(0, 0.1, 0), dark)
	box(n, Vector3(w - 0.02, 0.09, d - 0.02), Vector3(0, h - 0.115, 0), plum)
	var wall_z := 0.0 if front == "drawers" and back == "drawers" else (d / 2 - 0.05 if front == "panels" else -d / 2 + 0.03)
	box(n, Vector3(w - 0.04, h - 0.2, 0.03), Vector3(0, h / 2 - 0.01, wall_z), dark)
	for x in [-1, 1]:
		box(n, Vector3(0.03, h - 0.2, d - 0.08), Vector3(x * (w / 2 - 0.03), h / 2 - 0.01, 0), plum)
		plate(n, arch(d - 0.24, h - 0.36, 0.09), 0.02, Vector3(x * (w / 2 - 0.012), 0.16, 0), mat(Color("2f6f72"), PAINT), 0.008).rotation.y = x * PI / 2
	for i in bays + 1:
		var x := -w / 2 + 0.035 + (w - 0.07) * i / bays
		for z in [d / 2 - 0.035, -d / 2 + 0.035]:
			var s := signf(z)
			loft(n, [[0.0, 0.05, 0.045, 0, s * 0.012], [0.035, 0.052, 0.047, 0, s * 0.012], [0.075, 0.034, 0.03], [0.13, 0.046, 0.04, 0, s * 0.006], [0.3, 0.036, 0.032], [h - 0.26, 0.033, 0.03], [h - 0.17, 0.044, 0.042, 0, s * 0.008], [h - 0.075, 0.05, 0.048, 0, s * 0.012]], Vector3(x, 0, z), plum)
	for side in [[front, 1], [back, -1]]:
		var f := Node3D.new()
		f.rotation.y = 0.0 if side[1] > 0 else PI
		n.add_child(f)
		for i in bays:
			var bw := (w - 0.07) / bays
			var x := -w / 2 + 0.035 + bw * (i + 0.5)
			if side[0] == "panels":
				var ph := h - 0.34
				plate(f, arch(bw - 0.12, ph + 0.03, 0.1), 0.02, Vector3(x, 0.135, d / 2 - 0.03), mat(Color("9a6a48")), 0.006)
				plate(f, arch(bw - 0.165, ph - 0.015, 0.09), 0.03, Vector3(x, 0.157, d / 2 - 0.024), mat(Color("2f7478"), PAINT, 0.5), 0.012)
				plate(f, arch(bw - 0.25, ph - 0.1, 0.07), 0.012, Vector3(x, 0.2, d / 2 - 0.006), mat(Color("286468"), PAINT, 0.5), 0.004)
				if i % 2 == bays / 2 % 2:
					plate(f, bolt(0.2), 0.016, Vector3(x, 0.15 + ph / 2, d / 2 + 0.004), gold(), 0.003)
			elif side[0] == "drawers":
				box(f, Vector3(bw - 0.1, 0.15, 0.03), Vector3(x, h - 0.175, d / 2 - 0.03), mat(Color("9a7146")), 0.012)
				box(f, Vector3(bw - 0.15, 0.1, 0.034), Vector3(x, h - 0.175, d / 2 - 0.027), mat(Color("b0834f")), 0.01)
				Kit.cyl(f, 0.02, 0.024, 0.014, Vector3(x, h - 0.17, d / 2 - 0.004), GOLD, 10, 0.0, 0.35).rotation.x = PI / 2
				plate(f, PackedVector2Array([Vector2(-0.016, 0), Vector2(0.016, 0), Vector2(0.008, -0.035), Vector2(0, -0.045), Vector2(-0.008, -0.035)]), 0.008, Vector3(x, h - 0.185, d / 2 - 0.006), gold())
				Kit.box(f, Vector3(0.007, 0.018, 0.004), Vector3(x, h - 0.178, d / 2 + 0.003), Color("2b1a24"), 0.001)
				box(f, Vector3(bw - 0.06, 0.025, d * (0.45 if back != "" else 0.8)), Vector3(x, h * 0.42, d / 2 - d * (0.45 if back != "" else 0.8) / 2 - 0.05), plum)
	return n


## Crooked open shelving, facing +z. boards are the heights of the shelf tops.
static func shelves(parent: Node, w: float, d: float, h: float, boards: Array) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	var frame := mat(Color("a2694a"))
	var tan := mat(Color("dcb87c"), WOOD, 0.5)
	for x in [-1, 1]:
		for z in [-1, 1]:
			var k: float = 0.012 * x * (1 if z > 0 else -1)
			loft(n, [[0.0, 0.042, 0.042, x * 0.02], [0.05, 0.045, 0.045, x * 0.018], [0.09, 0.028, 0.028, x * 0.012], [0.16, 0.036, 0.034, x * 0.006], [h * 0.35, 0.028, 0.028, k], [h * 0.45, 0.038, 0.036, k], [h * 0.5, 0.03, 0.03, k * 1.5], [h * 0.86, 0.026, 0.026, k], [h * 0.93, 0.036, 0.034], [h, 0.032, 0.03]], Vector3(x * w / 2, 0, z * (d / 2 - 0.03)), frame)
			loft(n, [[0.0, 0.03, 0.03], [0.02, 0.022, 0.022], [0.05, 0.043, 0.043], [0.09, 0.037, 0.037], [0.15, 0.004, 0.004]], Vector3(x * w / 2, h, z * (d / 2 - 0.03)), tan)
	for y in boards + [h - 0.09]:
		box(n, Vector3(w + 0.02, 0.032, d), Vector3(0, y - 0.016, 0), tan, 0.009)
		plate(n, apron(w - 0.05, 0.062, maxi(2, roundi(w * 1.6))), 0.016, Vector3(0, y - 0.03, d / 2 - 0.012), mat(Color("2f7478"), PAINT, 0.5), 0.0)
		box(n, Vector3(w - 0.04, 0.009, 0.02), Vector3(0, y - 0.034, d / 2 - 0.006), gold(), 0.002)
	for s in [-1, 1]:
		var brace := box(n, Vector3(0.045, sqrt(w * w + h * h) * 0.72, 0.02), Vector3(0, h * 0.5, -d / 2 + 0.02 + 0.012 * s), mat(Color("7d4c40")))
		brace.rotation.z = s * atan2(w, h * 0.8)
	plate(n, arch(w * 0.5, 0.17, 0.13), 0.03, Vector3(0, h - 0.08, d / 2 - 0.03), frame, 0.008)
	plate(n, bolt(0.13), 0.016, Vector3(0, h + 0.0, d / 2 - 0.01), gold(), 0.002)
	return n


## Copper lantern hanging from the ceiling, its glass centred on pos.
static func lantern(parent: Node, pos: Vector3, ceiling: float) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	var copper := Color("b5633c")
	var drop := ceiling - pos.y - 0.26
	Kit.cyl(n, 0.008, 0.008, drop, Vector3(0, 0.26 + drop / 2, 0), Color("4b2d28"), 6)
	Kit.cyl(n, 0.05, 0.065, 0.03, Vector3(0, ceiling - pos.y - 0.015, 0), copper, 8, 0.0, 0.3)
	Kit.cyl(n, 0.012, 0.045, 0.05, Vector3(0, 0.245, 0), copper, 4, 0.0, 0.3)
	Kit.cyl(n, 0.05, 0.175, 0.1, Vector3(0, 0.17, 0), copper, 4, 0.0, 0.3)
	Kit.cyl(n, 0.165, 0.155, 0.022, Vector3(0, 0.112, 0), copper.darkened(0.25), 4, 0.0, 0.3)
	Kit.cyl(n, 0.128, 0.095, 0.21, Vector3(0, 0.0, 0), Color("ffdf9e"), 4, 1.5)
	for i in 4:
		var a := i * PI / 2
		var bar := Kit.box(n, Vector3(0.016, 0.225, 0.016), Vector3(sin(a) * 0.118, 0, cos(a) * 0.118), copper.darkened(0.2), 0.003)
		bar.rotation = Vector3(cos(a) * 0.155, 0, -sin(a) * 0.155)
	Kit.cyl(n, 0.115, 0.125, 0.026, Vector3(0, -0.115, 0), copper, 4, 0.0, 0.3)
	Kit.cyl(n, 0.05, 0.015, 0.035, Vector3(0, -0.145, 0), copper.darkened(0.2), 4, 0.0, 0.3)
	for g: GeometryInstance3D in n.get_children():
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


static func serif() -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Georgia", "DejaVu Serif", "serif"])
	f.font_weight = 700
	return f
