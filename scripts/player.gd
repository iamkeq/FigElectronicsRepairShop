class_name Player extends CharacterBody3D
## First-person walking, looking and using things.

const SPEED := 3.2
const REACH := 2.6

var camera := Camera3D.new()
var enabled := true
var target: Interactable
var mouse_speed := 0.0022


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	add_child(cs)
	camera.position.y = 1.62
	camera.fov = 72
	camera.near = 0.03
	add_child(camera)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.y -= event.relative.x * mouse_speed
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * mouse_speed, -1.4, 1.4)
	elif OS.has_feature("web") and event is InputEventKey and event.pressed and not event.echo:
		_tap(event)
	if event.is_action_pressed("use") and target:
		get_viewport().set_input_as_handled()
		target.used.emit()


## A quick tap can begin and end between two frames, so in a browser every key press moves or turns a little.
func _tap(event: InputEvent) -> void:
	var turn := {"look_left": Vector2(0.05, 0), "look_right": Vector2(-0.05, 0), "look_up": Vector2(0, 0.05), "look_down": Vector2(0, -0.05)}
	var step := {"forward": Vector3.FORWARD, "back": Vector3.BACK, "left": Vector3.LEFT, "right": Vector3.RIGHT}
	for a in turn:
		if event.is_action_pressed(a):
			rotation.y += turn[a].x
			camera.rotation.x = clampf(camera.rotation.x + turn[a].y, -1.4, 1.4)
	for a in step:
		if event.is_action_pressed(a):
			var push: Vector3 = basis * step[a] * SPEED
			velocity.x = push.x
			velocity.z = push.z


func _physics_process(delta: float) -> void:
	var dir := Vector3.ZERO
	if enabled:
		var v := Input.get_vector("left", "right", "forward", "back")
		dir = basis * Vector3(v.x, 0, v.y)
		var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
		rotation.y -= look.x * 1.8 * delta
		camera.rotation.x = clampf(camera.rotation.x - look.y * 1.2 * delta, -1.4, 1.4)
	velocity.x = move_toward(velocity.x, dir.x * SPEED, delta * 22)
	velocity.z = move_toward(velocity.z, dir.z * SPEED, delta * 22)
	velocity.y = 0.0 if is_on_floor() else velocity.y - 9.8 * delta
	move_and_slide()
	_find_target()


func _find_target() -> void:
	var found: Interactable = null
	if enabled:
		var from := camera.global_position
		var q := PhysicsRayQueryParameters3D.create(from, from - camera.global_basis.z * REACH, 2)
		q.collide_with_areas = true
		q.collide_with_bodies = false
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if hit and hit.collider is Interactable and (hit.collider.global_position.z < ShopRoom.WALL_Z) == (from.z < ShopRoom.WALL_Z) and hit.collider.prompt.call() != "":
			found = hit.collider
	if found == target:
		return
	if is_instance_valid(target) and is_instance_valid(target.glow_target):
		Kit.highlight(target.glow_target, false)
	target = found
	if target and target.glow_target:
		Kit.highlight(target.glow_target, true)
