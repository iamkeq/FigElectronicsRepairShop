class_name RepairDevice extends Node3D
## Shared repair steps for every device: undo screws, lift the cover, fix the insides, test.
## A new device extends this, builds its model, and fills in _on_press() and find_problem().
## Local axes on the bench: +x right, +y up, +z towards the player.

signal said(text: String, tone: String)  ## tone: "info", "good" or "bad"
signal repaired

enum Stage { CLOSED, OPEN, DONE }

const HOLD_HEIGHT := 0.11

var stage := Stage.CLOSED
var mistakes := 0
var screws: Array[RepairPart] = []
var cover: RepairPart
var held: RepairPart
var bench_only := Node3D.new()  ## parts tray and screw dish, hidden away from the bench
var view_distance := 0.62
var cover_away := Vector3(-0.36, 0.0, -0.08)

var _cover_home: Transform3D
var _screw_homes: Array[Vector3] = []
var _screws_left := 0
var tray_labels := {}  ## item id: its count label
var _trays := {}  ## item id: the tray
var _free_test_used := false


func _init() -> void:
	add_child(bench_only)
	bench_only.visible = false
	# Little magnetic dish the screws drop into.
	var dish := Detail.new()
	dish.box(Vector3(0.17, 0.006, 0.052), Vector3(-0.24, 0.003, 0.2), Color("8d94a6"), 0.0, 0.003, 0.0, 0.4)
	dish.box(Vector3(0.158, 0.002, 0.04), Vector3(-0.24, 0.0062, 0.2), Color("333a4e"), 0.0, 0.0008)
	dish.build(bench_only)


## --- For each device to override ---

func hint() -> String:
	return ""


func find_problem() -> String:
	return ""


func parts_needed() -> Dictionary:
	return {}


## Roughly where the next thing to fix is, for the magnifier lamp. INF when nothing is wrong.
func look_spot() -> Vector3:
	return Vector3.INF


func set_repaired() -> void:
	stage = Stage.DONE


func _on_press(_part: RepairPart, _point: Vector3) -> void:
	pass


func on_release(_part: RepairPart, _point: Vector3) -> void:
	pass


func on_move(point: Vector3) -> void:
	if held:
		held.position = Vector3(point.x, HOLD_HEIGHT, point.z)


## --- Called by the bench ---

func press(part: RepairPart, point: Vector3) -> void:
	if stage == Stage.DONE:
		return
	if part and part.kind == "screw":
		if Shop.has("driver"):
			for s in screws:
				if s.collision_layer != 0:
					_undo_screw(s)
		else:
			_undo_screw(part)
	elif part and part.kind == "cover":
		_lift_cover()
	elif part and stage == Stage.CLOSED:
		tell("The cover is still on. Undo the screws first.")
	else:
		_on_press(part, point)


func test() -> void:
	if stage == Stage.DONE:
		return
	if held:
		tell("Put down what you are holding first.")
		return
	if stage == Stage.CLOSED:
		tell("Still broken. Undo the screws and look inside.")
		return
	var problem := find_problem()
	if problem != "":
		if Shop.has("meter") and not _free_test_used:
			_free_test_used = true
			problem += "  (The meter caught it, so no harm done.)"
		else:
			mistakes += 1
		Sfx.play("bad")
		said.emit(problem, "bad")
		return
	stage = Stage.DONE
	_close_up()
	Sfx.play("good")
	said.emit("It works! Closing it up.", "good")
	await get_tree().create_timer(1.4).timeout
	repaired.emit()


func quality() -> float:
	return maxf(0.4, 1.0 - 0.2 * mistakes)


## Returns a held part to stock, for when the player walks away from the bench.
func drop_held() -> void:
	if held:
		if held.data.get("item", "") != "":
			Shop.give(held.data.item)
		held.queue_free()
		held = null


func turn_held() -> void:
	if held and held.data.get("turn", 0.0) != 0.0:
		held.rotation.y = wrapf(held.rotation.y + held.data.turn, -PI, PI)
		Sfx.play("click")


## --- Building blocks for devices ---

func tell(text: String, tone := "info") -> void:
	said.emit(text, tone)


func add_screw(pos: Vector3) -> void:
	var s := RepairPart.make(self, "screw", Vector3(0.036, 0.03, 0.036), pos, screws.size())
	var d := Detail.new()
	d.cyl(0.0155, 0.0025, Vector3(0, -0.003, 0), Color("9aa0ae"), Basis(), 14, 0.0, 0.4)
	d.cyl(0.0125, 0.007, Vector3(0, 0.0005, 0), Color("d9dbe6"), Basis(), 14, 0.0, 0.4, 0.0105)
	d.box(Vector3(0.0165, 0.0016, 0.0038), Vector3(0, 0.0038, 0), Color("35323f"), 0.0, 0.0003)
	d.box(Vector3(0.0038, 0.0016, 0.0165), Vector3(0, 0.0038, 0), Color("35323f"), 0.0, 0.0003)
	d.build(s)
	screws.append(s)
	_screw_homes.append(pos)
	_screws_left += 1


func set_cover(part: RepairPart) -> void:
	cover = part
	_cover_home = part.transform


## Tray of new parts to the right of the device.
func add_tray(item: String, pos: Vector3) -> RepairPart:
	var t := RepairPart.make(bench_only, "tray", Vector3(0.17, 0.05, 0.17), pos + Vector3(0, 0.025, 0))
	t.data.item = item
	var d := Detail.new()
	var rim := Color("1f63d8")
	d.box(Vector3(0.17, 0.012, 0.17), Vector3(0, -0.018, 0), Color("24324f"), 0.0, 0.004)
	for i in 5:
		d.box(Vector3(0.146, 0.001, 0.0025), Vector3(0, -0.012, -0.056 + i * 0.028), Color("3b4d78"), 0.0, 0.0003)
	for z in [-0.08, 0.08]:
		d.box(Vector3(0.17, 0.03, 0.01), Vector3(0, -0.008, z), rim, 0.0, 0.003)
	for x in [-0.08, 0.08]:
		d.box(Vector3(0.01, 0.03, 0.17), Vector3(x, -0.008, 0), rim, 0.0, 0.003)
	d.box(Vector3(0.18, 0.012, 0.024), Vector3(0, 0.002, 0.084), Color("16243f"), 0.0, 0.003)
	d.box(Vector3(0.18, 0.003, 0.003), Vector3(0, -0.005, 0.0965), Color("f2b33a"), 0.0, 0.001)
	d.build(t)
	tray_labels[item] = Kit.label(bench_only, "", pos + Vector3(0, 0.034, 0.083), 0.0175, Color("ffffff"), true)
	tray_labels[item].outline_size = 14
	tray_labels[item].outline_modulate = Color("16243f")
	t.set_meta("bare", t.get_child_count())
	_trays[item] = t
	if not Shop.changed.is_connected(_show_tray_counts):
		Shop.changed.connect(_show_tray_counts)
	_show_tray_counts()
	return t


## Counts on the labels, and nothing lying in a tray that has run out.
func _show_tray_counts() -> void:
	for item in tray_labels:
		tray_labels[item].text = "%s x%d" % [Shop.ITEMS[item].name, Shop.stock[item]]
		var tray: Node = _trays.get(item)
		if tray:
			var bare: int = tray.get_meta("bare")
			for i in range(bare, tray.get_child_count()):
				tray.get_child(i).visible = Shop.stock[item] > (i - bare if item == "battery" else 0)


## Everything to keep in view at the bench: the device, its trays, the screw dish and the lifted cover.
func bench_corners() -> Array[Vector3]:
	_show_tray_counts()
	var points: Array[Vector3] = []
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var on_cover: bool = is_instance_valid(cover) and cover.is_ancestor_of(m)
		var at := global_transform.affine_inverse() * m.global_transform
		for i in 8:
			var p := at * m.get_aabb().get_endpoint(i)
			points.append(p)
			if on_cover and stage == Stage.CLOSED:
				points.append(cover_away + p - cover.position)
	return points


## Takes one part out of stock and into the player's hand.
func grab_from_tray(tray: RepairPart, part: RepairPart, turn: float, point: Vector3) -> void:
	part.data.item = tray.data.item
	part.data.turn = turn
	hold(part, point)


func hold(part: RepairPart, point: Vector3) -> void:
	held = part
	part.collision_layer = 0
	on_move(point)
	Sfx.play("click")


func place_held(pos: Vector3) -> RepairPart:
	var p := held
	held = null
	p.collision_layer = 4
	create_tween().tween_property(p, "position", pos, 0.12)
	Sfx.play("place")
	return p


## Slides something off the left edge and removes it.
func bin(part: RepairPart) -> void:
	part.collision_layer = 0
	Sfx.play("click")
	var t := create_tween()
	t.tween_property(part, "position:y", part.position.y + 0.12, 0.12)
	t.tween_property(part, "position", Vector3(-0.75, 0.15, 0.1), 0.25)
	t.tween_callback(part.queue_free)


func _undo_screw(s: RepairPart) -> void:
	s.collision_layer = 0
	_screws_left -= 1
	Sfx.play("screw")
	var t := create_tween()
	t.tween_property(s, "rotation:y", TAU * 2.0, 0.3)
	t.parallel().tween_property(s, "position:y", s.position.y + 0.05, 0.3)
	t.tween_property(s, "position", Vector3(-0.3 + 0.03 * s.index, 0.012, 0.2), 0.2)


func _lift_cover() -> void:
	if stage != Stage.CLOSED:
		return
	if _screws_left > 0:
		tell("%d screw%s still holding it shut." % [_screws_left, "" if _screws_left == 1 else "s"])
		return
	stage = Stage.OPEN
	Sfx.play("place")
	cover.collision_layer = 0
	var t := create_tween()
	t.tween_property(cover, "position:y", cover.position.y + 0.15, 0.18)
	t.tween_property(cover, "position", cover_away, 0.25)
	tell(hint())


func _close_up() -> void:
	var t := create_tween()
	t.tween_interval(0.05)
	if is_instance_valid(cover) and not cover.is_queued_for_deletion():
		t.parallel().tween_property(cover, "transform", _cover_home, 0.4)
	for i in screws.size():
		t.parallel().tween_property(screws[i], "position", _screw_homes[i], 0.5)
