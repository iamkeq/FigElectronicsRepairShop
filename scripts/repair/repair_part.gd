class_name RepairPart extends Area3D
## A piece of a device the mouse can point at on the bench.

var kind := ""
var index := 0
var data := {}


static func make(parent: Node, part_kind: String, size: Vector3, pos: Vector3, i := 0) -> RepairPart:
	var p := RepairPart.new()
	p.kind = part_kind
	p.index = i
	p.position = pos
	p.collision_layer = 4
	p.collision_mask = 0
	p.monitoring = false
	p.add_child(Kit.shape(size))
	parent.add_child(p)
	return p
