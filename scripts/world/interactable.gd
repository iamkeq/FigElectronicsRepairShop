class_name Interactable extends Area3D
## Something the player can look at and press E on. An empty prompt switches it off.

signal used

var prompt: Callable
var glow_target: Node


static func make(parent: Node, size: Vector3, pos: Vector3, prompt_fn: Callable, on_use: Callable, glow: Node = null) -> Interactable:
	var i := Interactable.new()
	i.collision_layer = 2
	i.collision_mask = 0
	i.monitoring = false
	i.position = pos
	i.add_child(Kit.shape(size))
	i.prompt = prompt_fn
	i.glow_target = glow
	i.used.connect(on_use)
	parent.add_child(i)
	return i
