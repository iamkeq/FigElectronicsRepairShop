class_name Customer extends Node3D
## A visitor, using one of the shop's Blender-made people. Main decides where they go; this only builds, walks and talks.

signal arrived

var info := {}
var purpose := ""  ## "repair", "buy", "collect" or "talk"
var job: RepairJob
var waited := 0.0
var greeted := ""  ## the last purpose they announced
var walking := false
var playing := false  ## busy at an arcade cabinet
var worker: Worker  ## set for Sam, who only moves when there is work
var _path: Array[Vector3] = []
var _model: Node3D
var _anim: AnimationPlayer
var _size := 1.0
var _bubble: Node3D
var _clock := randf() * 10.0

const FOLDER := "res://assets/people/"
static var _paints := {}


func setup(data: Dictionary) -> void:
	info = data
	add_to_group("people")
	purpose = data.purpose
	_size = data.get("size", 1.0)
	_model = load(FOLDER + data.get("model", "Customer_dad") + ".glb").instantiate()
	_model.scale = Vector3.ONE * _size
	add_child(_model)
	_repaint(data.get("paint", {}))
	_anim = _model.find_child("AnimationPlayer", true, false)
	_borrow_clip("CarryIdle")
	for clip in _anim.get_animation_list():
		_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_anim.play("Idle")
	_anim.seek(randf() * 2.0, true)
	if _size < 0.85:
		_child_head()


## The models name each material after its colour, so a shirt can be found and changed.
func _repaint(paint: Dictionary) -> void:
	for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as BaseMaterial3D
			var id := m.resource_name.trim_prefix("c")
			var colour: String = paint.get(id, id)
			if not _paints.has(colour):
				var copy := m.duplicate() as BaseMaterial3D
				copy.albedo_color = Color(colour)
				copy.roughness = 0.8
				copy.rim_enabled = true
				copy.rim = 0.25
				copy.rim_tint = 0.6
				_paints[colour] = copy
			mi.set_surface_override_material(i, _paints[colour])


## Hands held out in front, which only the stockroom worker's model comes with.
func _borrow_clip(clip: String) -> void:
	var lib := _anim.get_animation_library("")
	if lib.has_animation(clip):
		return
	var other: Node = load(FOLDER + "Worker_stocker_m.glb").instantiate()
	var from: AnimationPlayer = other.find_child("AnimationPlayer", true, false)
	lib.add_animation(clip, from.get_animation(clip))
	other.free()


## Children have bigger heads for their height.
func _child_head() -> void:
	var sk: Skeleton3D = _model.find_children("*", "Skeleton3D", true, false)[0]
	sk.set_bone_pose_scale(sk.find_bone("head"), Vector3.ONE * 1.22)


func _clip(clip: String, speed := 1.0) -> void:
	if _anim.current_animation != clip:
		_anim.play(clip, 0.25)
	_anim.speed_scale = speed


## Shows a short line over the customer's head.
func speak(text: String) -> void:
	if _bubble:
		_bubble.queue_free()
		_bubble = null
	if text == "":
		return
	_bubble = Node3D.new()
	_bubble.position.y = 0.2 + 1.86 * _size + (0.1 if _size < 0.85 else 0.0)
	add_child(_bubble)
	var width := 0.14 + text.length() * 0.042
	Kit.box(_bubble, Vector3(width + 0.016, 0.176, 0.012), Vector3(0, 0, -0.006), Color("1f63d8"), 0.03)
	Kit.box(_bubble, Vector3(width, 0.16, 0.016), Vector3.ZERO, Color("ffffff"), 0.03, 0.35)
	Kit.box(_bubble, Vector3(0.055, 0.055, 0.012), Vector3(0, -0.085, 0), Color("ffffff"), 0.004, 0.35).rotation.z = PI / 4
	Kit.label(_bubble, text, Vector3(0, 0, 0.0095), 0.085, Color("14223c"))
	for m in _bubble.get_children():
		if m is MeshInstance3D:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func walk(points: Array[Vector3]) -> void:
	_path = points.duplicate()
	walking = not _path.is_empty()


func _process(delta: float) -> void:
	_clock += delta
	var cam := get_viewport().get_camera_3d()
	if _bubble and cam:
		var to_cam := cam.global_position - _bubble.global_position
		_bubble.global_rotation = Vector3(0, atan2(to_cam.x, to_cam.z), 0)
	if not walking:
		_stand(delta)
		return
	var to := _path[0] - position
	to.y = 0
	if to.length() < 0.05:
		_path.pop_front()
		if _path.is_empty():
			walking = false
			arrived.emit()
		return
	position += to.normalized() * minf(to.length(), 1.7 * delta)
	face(position + to, delta)
	_clip("Walk", 1.25 / _size)


func _stand(_delta: float) -> void:
	var busy_hands := playing or (worker != null and worker.job != null)
	_clip("CarryIdle" if busy_hands else "Idle", 2.2 if busy_hands else 1.0)
	_model.rotation.z = sin(_clock * 9.0) * 0.012 if busy_hands else 0.0
	_model.position.x = sin(_clock * 3.1) * 0.02 if playing else 0.0


func face(point: Vector3, delta := 1.0) -> void:
	var d := point - position
	rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, delta * 9.0))
