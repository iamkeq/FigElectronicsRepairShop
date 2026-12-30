class_name RepairBench extends Node3D
## The close-up repair view: aims the camera at a device and passes the mouse to it.

signal closed(job: RepairJob, finished: bool)
signal said(text: String, tone: String)

const HINT_BAR := 116.0  ## how much of the bottom the hints cover

var job: RepairJob
var camera := Camera3D.new()
var _hover: RepairPart
var _leaving := false


func _ready() -> void:
	camera.fov = 50
	camera.near = 0.02
	add_child(camera)
	get_viewport().size_changed.connect(_frame)


func start(new_job: RepairJob) -> void:
	job = new_job
	_leaving = false
	var d := job.device
	if d.get_parent():
		d.get_parent().remove_child(d)
	add_child(d)
	d.position = Vector3.ZERO
	d.rotation = Vector3.ZERO
	d.scale = Vector3.ONE
	d.bench_only.visible = true
	if not d.said.is_connected(_relay):
		d.said.connect(_relay)
		d.repaired.connect(_finished)
	camera.make_current()
	_frame()
	said.emit(d.hint() if d.stage == RepairDevice.Stage.OPEN else "Click the screws to undo them, then lift the cover.", "info")


## Backs away and shifts the picture just enough to show everything above the hint bar, whatever the window's shape.
## The camera itself never slides, so parts keep facing you at the same angle and stay easy to click.
func _frame() -> void:
	if job == null:
		return
	var corners := job.device.bench_corners()
	var near := job.device.view_distance * 1.12
	var dist := near
	var view := get_viewport().get_visible_rect().size
	var safe := Rect2(Vector2(10, 10), view - Vector2(20, HINT_BAR + 20))
	var size := 2.0 * camera.near * tan(deg_to_rad(camera.fov / 2.0))
	camera.set_frustum(size, Vector2.ZERO, camera.near, camera.far)
	var seen: Rect2
	while true:
		camera.position = Vector3(0.06, dist, dist * 0.62)
		camera.look_at(global_position + Vector3(0.06, 0, 0.0))
		seen = Rect2(camera.unproject_position(to_global(corners[0])), Vector2.ZERO)
		for c in corners:
			seen = seen.expand(camera.unproject_position(to_global(c)))
		if (seen.size.y <= safe.size.y and seen.size.x <= safe.size.x) or dist > near * 1.5:
			break
		dist *= 1.03
	var off := Vector2(minf(0.0, seen.position.x - safe.position.x) + maxf(0.0, seen.end.x - safe.end.x),
		minf(0.0, seen.position.y - safe.position.y) + maxf(0.0, seen.end.y - safe.end.y))
	camera.set_frustum(size, Vector2(off.x, -off.y) * size / view.y, camera.near, camera.far)


func leave(finished := false) -> void:
	if job == null or (_leaving and not finished):
		return
	if job.device.stage == RepairDevice.Stage.DONE and not finished:
		return
	_set_hover(null)
	job.device.drop_held()
	job.device.bench_only.visible = false
	var j := job
	job = null
	closed.emit(j, finished)


func _relay(text: String, tone: String) -> void:
	said.emit(text, tone)


func _finished() -> void:
	_leaving = true
	var j := job
	leave(true)
	j.complete(j.device.quality(), "you")


func _unhandled_input(event: InputEvent) -> void:
	if job == null:
		return
	var d := job.device
	if event is InputEventMouseMotion:
		d.on_move(_plane_point(event.position))
		_set_hover(_pick(event.position))
	elif event is InputEventMouseButton:
		var point := _plane_point(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				d.press(_pick(event.position), point)
			else:
				d.on_release(_pick(event.position), point)
			_set_hover(null)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			d.turn_held()
	elif event.is_action_pressed("turn"):
		d.turn_held()


func _set_hover(part: RepairPart) -> void:
	if part == _hover:
		return
	if is_instance_valid(_hover):
		Kit.highlight(_hover, false)
	_hover = part
	if part:
		Kit.highlight(part, true)


## The direction under the mouse. Godot's own project_ray_normal() leaves out the shift made in _frame().
func _pointing(screen: Vector2) -> Vector3:
	var view := get_viewport().get_visible_rect().size
	var half := Vector2(view.x / view.y, 1.0) * camera.size / 2.0
	var at := (screen / view * 2.0 - Vector2.ONE) * Vector2(half.x, -half.y) + camera.frustum_offset
	return (camera.global_basis * Vector3(at.x, at.y, -camera.near)).normalized()


func _pick(screen: Vector2) -> RepairPart:
	var from := camera.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from + _pointing(screen) * 4.0, 4)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.collider as RepairPart if hit else null


## Where the mouse points on a flat plane just above the bench, in the device's space.
func _plane_point(screen: Vector2) -> Vector3:
	var plane := Plane(Vector3.UP, global_position.y + 0.06)
	var p = plane.intersects_ray(camera.global_position, _pointing(screen))
	if p == null:
		return Vector3.ZERO
	var local := to_local(p)
	return Vector3(clampf(local.x, -0.6, 0.6), local.y, clampf(local.z, -0.35, 0.35))
