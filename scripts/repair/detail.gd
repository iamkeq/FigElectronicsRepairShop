class_name Detail
## Small dressing for devices: many little shapes joined into one mesh, so detail stays cheap.
## None of it can be clicked.

const FRONT := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))  ## stands a cylinder on the front face
const GOLD := Color("e8b64c")
const STEEL := Color("c3c8d2")
const BLACK := Color("1b1c26")

var _sets := {}  ## material: SurfaceTool


func box(size: Vector3, pos: Vector3, colour: Color, yaw := 0.0, bevel := 0.0012, glow := 0.0, metal := 0.0) -> void:
	_join(Kit.bevel_box(size, bevel), Transform3D(Basis(Vector3.UP, yaw), pos), Kit.mat(colour, glow, metal))


func cyl(radius: float, height: float, pos: Vector3, colour: Color, turn := Basis(), sides := 10, glow := 0.0, metal := 0.0, top := -1.0) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = radius
	c.top_radius = radius if top < 0.0 else top
	c.height = height
	c.radial_segments = sides
	c.rings = 0
	_join(Kit.flat(c), Transform3D(turn, pos), Kit.mat(colour, glow, metal))


func _join(mesh: Mesh, at: Transform3D, material: Material) -> void:
	if not _sets.has(material):
		_sets[material] = SurfaceTool.new()
		_sets[material].begin(Mesh.PRIMITIVE_TRIANGLES)
	_sets[material].append_from(mesh, 0, at)


func build(parent: Node) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	for m in _sets:
		_sets[m].set_material(m)
		_sets[m].commit(mesh)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	parent.add_child(mi)
	return mi


## A thin groove running round a flat lid, a little way in from the edge.
func seam(size: Vector2, y: float, colour: Color, inset := 0.012) -> void:
	var w := size.x - inset * 2
	var d := size.y - inset * 2
	for s in [-1, 1]:
		box(Vector3(w, 0.0008, 0.0022), Vector3(0, y, s * d / 2), colour, 0.0, 0.0002)
		box(Vector3(0.0022, 0.0008, d), Vector3(s * w / 2, y, 0), colour, 0.0, 0.0002)


## Row of slots, centred on pos.
func vents(count: int, size: Vector3, step: Vector3, pos: Vector3, colour: Color) -> void:
	for i in count:
		box(size, pos + step * (i - (count - 1) / 2.0), colour, 0.0, 0.0006)


func feet(w: float, d: float) -> void:
	for x in [-1, 1]:
		for z in [-1, 1]:
			cyl(0.013, 0.008, Vector3(x * (w / 2 - 0.03), 0.002, z * (d / 2 - 0.03)), BLACK)


## Screw posts in the corners and ribs down the inside of an open case.
func case_inside(w: float, d: float, floor_y: float, top_y: float, colour: Color) -> void:
	var h := top_y - floor_y
	for x in [-1, 1]:
		for z in [-1, 1]:
			var at := Vector3(x * (w / 2 - 0.013), floor_y + h / 2, z * (d / 2 - 0.013))
			cyl(0.0095, h, at, colour.darkened(0.12), Basis(), 8)
			cyl(0.005, 0.001, at + Vector3(0, h / 2, 0), GOLD, Basis(), 8, 0.0, 0.4)
			cyl(0.0028, 0.0014, at + Vector3(0, h / 2, 0), BLACK, Basis(), 8)
	for i in 5:
		var x := (i - 2) * w / 6
		box(Vector3(0.004, h * 0.8, 0.005), Vector3(x, floor_y + h * 0.4, -d / 2 + 0.002), colour.darkened(0.18))


## Covers a circuit board with traces, chips and other parts. Anything already on the board,
## including every clickable part, is left clear. "keep" adds more areas to stay out of.
static func board(device: Node3D, area: Rect2, y: float, colour: Color, luck: int, keep: Array[Rect2] = [], cans := true) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = luck
	var d := Detail.new()
	var taken := keep.duplicate()
	_obstacles(device, device, Transform3D.IDENTITY, area, y, taken)
	var line := colour.lightened(0.13)
	var inner := area.grow(-0.008)
	for i in int(area.get_area() * 260):
		var a := Vector2(rng.randf_range(inner.position.x, inner.end.x), rng.randf_range(inner.position.y, inner.end.y)).snapped(Vector2.ONE * 0.008)
		var along := Vector2.RIGHT if rng.randf() < 0.6 else Vector2.DOWN
		var across := Vector2(along.y, along.x) * (1 if rng.randf() < 0.5 else -1)
		var b := a + along * rng.randf_range(0.02, 0.06)
		var c := b + (along + across) * rng.randf_range(0.006, 0.02)
		var e := c + along * rng.randf_range(0.01, 0.05)
		for n in rng.randi_range(1, 3):
			var side := across * 0.005 * n
			for leg in [[a, b], [b, c], [c, e]]:
				var p: Vector2 = leg[0] + side
				var q: Vector2 = leg[1] + side
				if inner.has_point(p) and inner.has_point(q):
					d.box(Vector3(p.distance_to(q) + 0.001, 0.0005, 0.0016), Vector3((p.x + q.x) / 2, y, (p.y + q.y) / 2), line, -(q - p).angle(), 0.0001)
			for p in [a + side, e + side]:
				if inner.has_point(p):
					d.cyl(0.0021, 0.0008, Vector3(p.x, y, p.y), GOLD, Basis(), 6, 0.0, 0.3)
	for sx in [0.0, 1.0]:
		for sz in [0.0, 1.0]:
			var p := inner.position + inner.size * Vector2(sx, sz)
			var spot := Rect2(p - Vector2.ONE * 0.007, Vector2.ONE * 0.014)
			if _free(spot, taken):
				taken.append(spot)
				d.cyl(0.0065, 0.001, Vector3(p.x, y, p.y), GOLD, Basis(), 10, 0.0, 0.3)
				d.cyl(0.0045, 0.003, Vector3(p.x, y + 0.001, p.y), STEEL, Basis(), 8, 0.0, 0.4)
	for i in int(area.get_area() * 2200):
		var kind := rng.randi_range(0, 9) if i > 12 else rng.randi_range(0, 1)
		var size := Vector2(0.014, 0.008)
		if kind <= 1:
			size = [Vector2(0.03, 0.03), Vector2(0.034, 0.018), Vector2(0.022, 0.022)][rng.randi_range(0, 2)]
		elif kind == 2:
			size = Vector2(0.012, 0.012) if cans else Vector2(0.01, 0.007)
		elif kind == 3:
			size = Vector2(0.03, 0.009)
		var turned := rng.randf() < 0.5
		if turned:
			size = Vector2(size.y, size.x)
		var p := Vector2(rng.randf_range(inner.position.x, inner.end.x), rng.randf_range(inner.position.y, inner.end.y)).snapped(Vector2.ONE * 0.004)
		var spot := Rect2(p - size / 2, size).grow(0.0025)
		if not inner.encloses(spot) or not _free(spot, taken):
			continue
		taken.append(spot)
		d._part(kind, Vector3(p.x, y, p.y), size, turned, cans, rng)
	d.build(device)


static func _free(spot: Rect2, taken: Array[Rect2]) -> bool:
	for t in taken:
		if t.intersects(spot):
			return false
	return true


static func _obstacles(device: Node3D, n: Node, at: Transform3D, area: Rect2, y: float, out: Array[Rect2]) -> void:
	for c in n.get_children():
		if c is RepairPart and c.kind in ["cover", "screw"] or c == device.get("bench_only") or not c is Node3D:
			continue
		var t: Transform3D = at * c.transform
		var b := AABB()
		if c is CollisionShape3D:
			b = t * AABB(-c.shape.size / 2, c.shape.size)
		elif c is VisualInstance3D:
			b = t * c.get_aabb()
		if b.size != Vector3.ZERO and b.end.y > y + 0.0003:
			var r := Rect2(b.position.x, b.position.z, b.size.x, b.size.z)
			if r.size.x < area.size.x * 0.85 or r.size.y < area.size.y * 0.5:
				out.append(r.grow(0.002))
		_obstacles(device, c, t, area, y, out)


func _part(kind: int, at: Vector3, size: Vector2, turned: bool, cans: bool, rng: RandomNumberGenerator) -> void:
	var long := maxf(size.x, size.y)
	var short := minf(size.x, size.y)
	var yaw := PI / 2 if turned else 0.0
	var turn := Basis(Vector3.UP, yaw)
	match kind:
		0, 1:  # chip with legs, a dot and a printed line
			var h := 0.005
			box(Vector3(long - 0.004, h, short - 0.004), at + Vector3(0, h / 2, 0), BLACK, yaw, 0.0008)
			for i in int(long / 0.0042):
				var x := (i - (int(long / 0.0042) - 1) / 2.0) * 0.0038
				box(Vector3(0.0018, 0.0014, short), at + turn * Vector3(x, 0.0009, 0), STEEL, yaw, 0.0002, 0.0, 0.4)
			cyl(0.0012, 0.0006, at + turn * Vector3(-long / 2 + 0.005, h, short / 2 - 0.005), Color("8b8fa0"), Basis(), 6)
			box(Vector3(long * 0.4, 0.0004, 0.0012), at + Vector3(0, h, 0), Color("8b8fa0"), yaw, 0.0001)
		2:
			if cans:
				cyl(0.0055, 0.011, at + Vector3(0, 0.0055, 0), Color("38405c"), Basis(), 10)
				cyl(0.0048, 0.0006, at + Vector3(0, 0.0112, 0), STEEL, Basis(), 10, 0.0, 0.4)
			else:
				box(Vector3(0.008, 0.004, 0.005), at + Vector3(0, 0.002, 0), Color("c98a3a"), yaw)
		3:  # pin header
			box(Vector3(long, 0.004, short), at + Vector3(0, 0.002, 0), Color("ece4d2"), yaw)
			for i in 6:
				box(Vector3(0.0016, 0.008, 0.0016), at + turn * Vector3((i - 2.5) * 0.0046, 0.004, 0), GOLD, yaw, 0.0002, 0.0, 0.4)
		4, 5, 6:  # little surface parts
			var c: Color = [Color("c9a06a"), Color("2c2d38"), Color("8c6a4a"), Color("d8d2c2")][rng.randi_range(0, 3)]
			box(Vector3(0.0115, 0.0024, 0.0055), at + Vector3(0, 0.0012, 0), STEEL, yaw, 0.0004, 0.0, 0.3)
			box(Vector3(0.0065, 0.003, 0.0058), at + Vector3(0, 0.0015, 0), c, yaw, 0.0004)
		_:  # striped resistor
			var lie := turn * Basis(Vector3(0, 0, 1), PI / 2)
			cyl(0.0006, 0.0135, at + Vector3(0, 0.0024, 0), STEEL, lie, 4, 0.0, 0.4)
			cyl(0.0023, 0.008, at + Vector3(0, 0.0024, 0), Color("e6cfa0"), lie, 6)
			for i in 3:
				cyl(0.0025, 0.0009, at + turn * Vector3((i - 1) * 0.0022, 0, 0) + Vector3(0, 0.0024, 0), [Color("b5382f"), Color("5a3a22"), Color("2f4f9a"), Color("e09a2a")][rng.randi_range(0, 3)], lie, 6)
