class_name Detail
## Many little boxes joined into one mesh, for markings the game has to work out as it goes. None of it can be clicked.

var _sets := {}  ## material: SurfaceTool


func box(size: Vector3, pos: Vector3, colour: Color, yaw := 0.0, bevel := 0.0012, glow := 0.0, metal := 0.0) -> void:
	_join(Kit.bevel_box(size, bevel), Transform3D(Basis(Vector3.UP, yaw), pos), Kit.mat(colour, glow, metal))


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
