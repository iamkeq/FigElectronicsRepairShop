class_name Customer extends Node3D
## A visitor, one of the hand-written people or someone made up by CustomerCreator. Main decides where they go; this only builds, walks and talks.

signal arrived

var info := {}
var purpose := ""  ## "repair", "buy", "collect" or "talk"
var job: RepairJob
var waited := 0.0
var new_here := false  ## has not rung the bell yet
var greeted := ""  ## the last purpose they announced
var walking := false
var leaving := false
var patience := -1.0  ## seconds before they give up; below zero when they are in no hurry
var patience_full := 1.0
var playing := false  ## busy at an arcade cabinet
var worker: Worker  ## set for Sam, who only moves when there is work
var _path: Array[Vector3] = []
var _model: Node3D
var _anim: AnimationPlayer
var _size := 1.0
var _bubble: Node3D
var _bubble_half := 0.0
var _timer: Node3D
var _fill: MeshInstance3D
var _held: Node3D
var _bag: Node3D
var _card: Node3D
var _reach: Reach
var _skeleton: Skeleton3D
var _clock := randf() * 10.0

const FOLDER := "res://assets/people/"


func setup(data: Dictionary) -> void:
	info = data
	add_to_group("people")
	purpose = data.purpose
	_size = data.get("size", 1.0)
	var look: Dictionary = data.get("look", {})
	_model = load(FOLDER + look.get("model", data.get("model", "Customer_dad")) + ".glb").instantiate()
	_model.scale = Vector3.ONE * _size
	add_child(_model)
	if look.is_empty():
		for mi: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
			CustomerCreator.repaint(mi, data.get("paint", {}))
	else:
		CustomerCreator.dress(_model, look)
	_anim = _model.find_child("AnimationPlayer", true, false)
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0]
	_borrow_clip("CarryIdle")
	for clip in _anim.get_animation_list():
		_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_anim.play("Idle")
	_anim.seek(randf() * 2.0, true)
	if _size < 0.85:
		_child_head()


## A police officer's peaked cap and badge.
func uniform() -> void:
	var navy := Color("1c2740")
	var gold := Color("ffc22b")
	var hat: AABB = CustomerCreator.library()["hat_cap"].get_aabb()  # sized for this same head
	var r := hat.size.x / 2.0 + 0.012
	var at := Vector3(hat.get_center().x, hat.position.y + 0.055, hat.get_center().z)
	at.z = hat.position.z + r
	var head := _hook("head")
	Kit.cyl(head, r, r, 0.045, at, Color("14192a"), 20)
	Kit.cyl(head, r * 1.22, r, 0.055, at + Vector3(0, 0.05, 0), navy, 20)
	Kit.cyl(head, r * 0.9, r * 1.22, 0.02, at + Vector3(0, 0.087, 0), navy, 20)
	Kit.box(head, Vector3(0.04, 0.045, 0.012), at + Vector3(0, 0.035, r * 1.08), gold, 0.005)
	var face: MeshInstance3D = _skeleton.find_child("person_head", true, false)
	CustomerCreator.repaint(face, {"c0392b": "14192a", "902a20": "14192a"})
	var badge := _hook("chest")
	Kit.box(badge, Vector3(0.045, 0.055, 0.02), Vector3(-0.075, 0.045, 0.115), gold, 0.008)


func _hook(bone: String) -> BoneAttachment3D:
	var hook := BoneAttachment3D.new()
	hook.bone_name = bone
	_skeleton.add_child(hook)
	return hook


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


func _over_head() -> float:
	return 0.2 + 1.86 * _size + (0.1 if _size < 0.85 else 0.0)


## Starts the bar over their head. It empties until somebody serves them.
func hurry(seconds: float) -> void:
	patience = seconds
	patience_full = seconds
	_timer = Node3D.new()
	_timer.position.y = _over_head() - 0.13
	add_child(_timer)
	Kit.box(_timer, Vector3(0.44, 0.085, 0.012), Vector3(0.045, 0, -0.004), Color("14223c"), 0.03)
	_fill = Kit.box(_timer, Vector3(0.36, 0.044, 0.012), Vector3(0.065, 0, 0.004), Color.WHITE, 0.012)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fill.material_override = glow
	Kit.cyl(_timer, 0.068, 0.068, 0.014, Vector3(-0.19, 0, 0.002), Color("ffffff"), 16).rotation.x = PI / 2
	# An hourglass: two triangles, tip to tip.
	for s in [1.0, -1.0]:
		Kit.cyl(_timer, 0.03 if s > 0 else 0.004, 0.004 if s > 0 else 0.03, 0.036, Vector3(-0.19, 0.018 * s, 0.012), Color("1f63d8"), 6).scale.z = 0.3
		Kit.box(_timer, Vector3(0.066, 0.009, 0.01), Vector3(-0.19, 0.039 * s, 0.013), Color("14223c"), 0.001)
	for m in _timer.get_children():
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Somebody is looking after them, so the bar goes.
func calm() -> void:
	patience = -1.0
	if _timer:
		_timer.queue_free()
		_timer = null


## Something in their hands, a prop from the store, or "" for nothing.
func hold(id: String) -> void:
	if _held:
		_held.queue_free()
		_held = null
	if id != "":
		_held = ModernRoom.put(self, id, Vector3(0.0, 0.99 * _size, 0.33 * _size), 180)


## Holds a bank card to the reader. Returns once the reader has beeped.
func tap_card(reader: Vector3) -> void:
	_reach = Reach.new()
	_reach.target = reader + Vector3(0, 0.05, 0.05)
	_skeleton.add_child(_reach)
	_card = ModernRoom.prop("card")
	add_child(_card)
	var t := create_tween()
	t.tween_property(_reach, "amount", 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(_model, "rotation:x", 0.14, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.35)
	await t.finished


## Reaches out and taps something, such as the bell on the counter.
func tap(what: Vector3) -> void:
	if _reach:
		return
	var reach := Reach.new()
	_reach = reach
	reach.target = what + Vector3(0, 0.05, 0.03)
	_skeleton.add_child(reach)
	var t := create_tween()
	t.tween_property(reach, "amount", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	await t.finished
	t = create_tween()
	t.tween_property(reach, "amount", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void:
		reach.queue_free()
		if _reach == reach:
			_reach = null)


## Puts the card away and takes the bag.
func put_card_away() -> void:
	var t := create_tween()
	t.tween_interval(0.25)
	t.tween_property(_reach, "amount", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(_model, "rotation:x", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	await t.finished
	_reach.queue_free()
	_reach = null
	_card.queue_free()
	_card = null
	_bag = ModernRoom.prop("carrier_bag")
	add_child(_bag)


func _hand(side: String) -> Vector3:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(Reach.bone(_skeleton, "hand", side)).origin


## Shows a short line beside the customer's head, below the sign over the window.
func speak(text: String) -> void:
	if _bubble:
		_bubble.queue_free()
		_bubble = null
	if text == "":
		return
	_bubble = Node3D.new()
	add_child(_bubble)
	var width := 0.14 + text.length() * 0.042
	_bubble_half = width / 2.0
	Kit.box(_bubble, Vector3(width + 0.016, 0.176, 0.012), Vector3(0, 0, -0.006), Color("1f63d8"), 0.03)
	Kit.box(_bubble, Vector3(width, 0.16, 0.016), Vector3.ZERO, Color("ffffff"), 0.03, 0.35)
	Kit.box(_bubble, Vector3(0.055, 0.055, 0.012), Vector3(_bubble_half, 0, -0.002), Color("ffffff"), 0.004, 0.35).rotation.z = PI / 4
	Kit.label(_bubble, text, Vector3(0, 0, 0.0095), 0.085, Color("14223c"))
	for m in _bubble.get_children():
		if m is MeshInstance3D:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## False while the bubble would run off the top or sit behind the clock or the money.
func _bubble_fits(cam: Camera3D) -> bool:
	if cam.is_position_behind(_bubble.global_position):
		return false
	var half: Vector3 = _bubble.global_basis.x * _bubble_half
	var a := cam.unproject_position(_bubble.global_position - half + Vector3(0, 0.1, 0))
	var b := cam.unproject_position(_bubble.global_position + half + Vector3(0, 0.1, 0))
	var wide := get_viewport().get_visible_rect().size.x
	return a.y > 4.0 and (a.y > Hud.CORNER.y or (minf(a.x, b.x) > Hud.CORNER.x and maxf(a.x, b.x) < wide - Hud.CORNER.x))


func walk(points: Array[Vector3]) -> void:
	_path = points.duplicate()
	walking = not _path.is_empty()


func _process(delta: float) -> void:
	_clock += delta
	var cam := get_viewport().get_camera_3d()
	if _bubble and cam:
		var beside := Vector3(cam.global_basis.x.x, 0, cam.global_basis.x.z).normalized()
		_bubble.global_position = global_position + Vector3(0, 1.66 * _size, 0) - beside * (_bubble_half + 0.27)
		var to_cam := cam.global_position - _bubble.global_position
		_bubble.global_rotation = Vector3(0, atan2(to_cam.x, to_cam.z), 0)
		_bubble.visible = _bubble_fits(cam)
	if _timer and cam:
		_timer.position = Vector3(0, _over_head() - 0.16, 0)  # small while they stand in line
		if _bubble and _bubble.visible:  # tucked under what they are saying
			var beside := Vector3(cam.global_basis.x.x, 0, cam.global_basis.x.z).normalized()
			_timer.global_position = global_position + Vector3(0, 1.66 * _size - 0.15, 0) - beside * 0.54
		var over := cam.global_position - _timer.global_position
		_timer.global_rotation = Vector3(0, atan2(over.x, over.z), 0)
		var share := clampf(patience / patience_full, 0.0, 1.0)
		_fill.scale.x = maxf(share, 0.01)
		_fill.position.x = 0.065 - 0.18 * (1.0 - share)
		_fill.material_override.albedo_color = Color("ff4d3d").lerp(Color("ffc22b"), clampf(share * 2.5, 0, 1)).lerp(Color("4fd07c"), clampf(share * 2.5 - 1.0, 0, 1))
		_timer.scale = Vector3.ONE * (1.0 if _bubble and _bubble.visible else 0.62) * (1.0 + (0.08 * sin(_clock * 12.0) if share < 0.25 else 0.0))
	if _held:
		_held.visible = not walking
	if _bag:
		_bag.global_position = _hand("L") - Vector3(0, 0.07, 0)
	if _card:
		var hand := _reach.hand_at
		_card.visible = _reach.amount > 0.15
		_card.global_position = hand + (_reach.target - hand).normalized() * (Reach.FINGERS - 0.02)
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
	_clip("CarryIdle" if busy_hands or _held else "Idle", 2.2 if busy_hands else 1.0)
	_model.rotation.z = sin(_clock * 9.0) * 0.012 if busy_hands else 0.0
	_model.position.x = sin(_clock * 3.1) * 0.02 if playing else 0.0


func face(point: Vector3, delta := 1.0) -> void:
	var d := point - position
	rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, delta * 9.0))
