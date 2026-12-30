class_name PhoneDevice extends RepairDevice
## Cracked screen: unclip its ribbon, bin it, line up a new one, clip the ribbon back in.
## The battery clip underneath may have been knocked loose too.

const SIZE := Vector3(0.17, 0.02, 0.32)
const SEAT := Vector3(0, 0.03, 0)

var new_screen: RepairPart  ## fitted replacement, or null
var ribbon_in := true
var clip_in := true
var old_gone := false
var ribbon: RepairPart
var clip: RepairPart


func setup(colour: Color, loose_clip: bool, sticker: bool) -> void:
	view_distance = 0.5
	set_meta("colour", colour)
	cover_away = Vector3(-0.3, 0.02, -0.02)
	clip_in = not loose_clip
	Kit.slab(self, SIZE, Vector3(0, 0.01, 0), colour, 0.024)
	Kit.slab(self, Vector3(0.15, 0.004, 0.29), Vector3(0, 0.0205, 0), Color("1b2437"), 0.016)
	Kit.box(self, Vector3(0.09, 0.006, 0.15), Vector3(-0.02, 0.023, 0.03), Color("39455f"), 0.002)
	Kit.label(self, "BATTERY", Vector3(-0.02, 0.0268, 0.03), 0.018, Color("c7cdf0"), true)
	Kit.box(self, Vector3(0.05, 0.006, 0.07), Vector3(-0.035, 0.023, -0.09), Color("2f8a66"), 0.002)
	Kit.box(self, Vector3(0.025, 0.007, 0.03), Vector3(0.05, 0.023, 0.09), Color("d0a34a"), 0.002)
	Kit.box(self, Vector3(0.022, 0.006, 0.026), Vector3(0.05, 0.022, 0.0), Color("10141d"), 0.001)
	clip = RepairPart.make(self, "clip", Vector3(0.05, 0.03, 0.05), Vector3(0.05, 0.027, 0))
	Kit.box(clip, Vector3(0.026, 0.008, 0.02), Vector3.ZERO, Color("f2e6c8"), 0.002)
	Kit.box(clip, Vector3(0.02, 0.004, 0.006), Vector3(-0.02, 0, 0), Color("e8483f"), 0.001)
	_place_clip()
	ribbon = RepairPart.make(self, "ribbon", Vector3(0.07, 0.03, 0.05), Vector3(0.04, 0.03, -0.175))
	Kit.box(ribbon, Vector3(0.045, 0.004, 0.05), Vector3(0, 0, 0), Color("f09a3e"), 0.001)
	Kit.box(ribbon, Vector3(0.05, 0.01, 0.014), Vector3(0, 0.002, -0.02), Color("ffffff"), 0.002)
	var cracked := RepairPart.make(self, "cover", Vector3(0.16, 0.014, 0.3), SEAT)
	_screen_model(cracked, true)
	set_cover(cracked)
	add_screw(Vector3(-0.05, 0.022, 0.172))
	add_screw(Vector3(0.05, 0.022, 0.172))
	Kit.box(self, Vector3(0.15, 0.018, 0.025), Vector3(0, 0.009, 0.168), colour.darkened(0.15), 0.004)
	if sticker:
		Kit.box(self, Vector3(0.034, 0.003, 0.03), Vector3(0.0, 0.021, 0.17), Color("ff9a3c"), 0.001)
		for x in [-0.01, 0.01]:
			Kit.box(self, Vector3(0.008, 0.004, 0.01), Vector3(x, 0.021, 0.153), Color("ff9a3c"), 0.001)
			Kit.box(self, Vector3(0.004, 0.002, 0.004), Vector3(x * 0.8, 0.0235, 0.168), Color("221a2c"), 0.0005)
	var tray := add_tray("phone_screen", Vector3(0.33, 0, 0))
	var spare := Node3D.new()
	spare.scale = Vector3(0.5, 1, 0.45)
	tray.add_child(spare)
	_screen_model(spare, false)
	_dress()


## Looks only: nothing here can be clicked.
func _dress() -> void:
	var shell: Color = get_meta("colour")
	Detail.board(self, Rect2(-0.071, -0.141, 0.142, 0.282), 0.0226, Color("1f7f5e"), 3, [], false)
	var d := Detail.new()
	_phone_frame(d, shell)
	# Battery wrapper, pull tab, camera and shielded chips.
	d.box(Vector3(0.094, 0.0045, 0.154), Vector3(-0.02, 0.0225, 0.03), Color("262f45"), 0.0, 0.0015)
	d.box(Vector3(0.09, 0.0008, 0.01), Vector3(-0.02, 0.0262, -0.037), Color("f2c14e"), 0.0, 0.0002)
	d.box(Vector3(0.022, 0.001, 0.018), Vector3(-0.02, 0.0264, 0.095), Color("7be09a"), 0.0, 0.0003)
	for i in 3:
		d.box(Vector3(0.05 - i * 0.012, 0.0006, 0.0018), Vector3(-0.026 - i * 0.004, 0.0262, 0.056 + i * 0.006), Color("8a90b8"), 0.0, 0.0002)
	d.cyl(0.011, 0.007, Vector3(-0.047, 0.0265, -0.108), Detail.BLACK, Basis(), 14)
	d.cyl(0.007, 0.008, Vector3(-0.047, 0.0265, -0.108), Color("4a6fa8"), Basis(), 12)
	d.cyl(0.0085, 0.006, Vector3(-0.022, 0.0265, -0.108), Detail.BLACK, Basis(), 14)
	d.cyl(0.005, 0.007, Vector3(-0.022, 0.0265, -0.108), Color("4a6fa8"), Basis(), 12)
	d.box(Vector3(0.036, 0.002, 0.02), Vector3(-0.035, 0.0268, -0.074), Detail.STEEL, 0.0, 0.0005, 0.0, 0.4)
	d.build(self)


func _phone_frame(d: Detail, shell: Color) -> void:
	for z in [-0.06, -0.025]:
		d.box(Vector3(0.004, 0.007, 0.026), Vector3(-0.0855, 0.011, z), shell.darkened(0.25), 0.0, 0.001)
	d.box(Vector3(0.004, 0.007, 0.034), Vector3(0.0855, 0.011, -0.05), shell.darkened(0.25), 0.0, 0.001)
	d.vents(5, Vector3(0.004, 0.005, 0.003), Vector3(0.0075, 0, 0), Vector3(-0.045, 0.009, 0.1805), shell.darkened(0.55))
	d.box(Vector3(0.022, 0.0065, 0.003), Vector3(0.012, 0.009, 0.1805), Detail.BLACK, 0.0, 0.001)


func hint() -> String:
	return "Unclip the orange ribbon to free the old screen, and have a look underneath before you fit the new one."


func parts_needed() -> Dictionary:
	return {} if new_screen else {"phone_screen": 1}


func find_problem() -> String:
	if new_screen == null:
		return "It cannot show much without a screen."
	if absf(new_screen.rotation.y) > 0.1:
		return "The picture is sideways. The screen is turned the wrong way."
	if not ribbon_in:
		return "Black screen. The orange ribbon is not clipped in."
	if not clip_in:
		return "Still no power. Something under the screen may have come loose."
	return ""


func look_spot() -> Vector3:
	if old_gone and not clip_in:
		return clip.position
	if new_screen == null:
		return ribbon.position if ribbon_in else SEAT
	return ribbon.position if not ribbon_in else SEAT


func set_repaired() -> void:
	super()
	if not new_screen:
		cover.queue_free()
		new_screen = RepairPart.make(self, "screen", Vector3(0.16, 0.014, 0.3), SEAT)
		_screen_model(new_screen, false)
	ribbon_in = true
	clip_in = true
	_place_clip()


func _on_press(part: RepairPart, point: Vector3) -> void:
	if held:
		if part and part.kind == "tray":
			drop_held()
			Sfx.play("click")
		elif absf(point.x) < 0.1 and absf(point.z) < 0.17:
			if ribbon_in:
				tell("The old ribbon is still clipped in. Put the screen back in the tray and unclip it.")
				return
			new_screen = place_held(SEAT)
			tell("Screen seated. Clip the ribbon back in. If everything underneath is plugged in, it is ready to test.")
		return
	if part == null:
		return
	match part.kind:
		"ribbon":
			ribbon_in = not ribbon_in
			Sfx.play("click")
			ribbon.position.z = -0.175 if ribbon_in else -0.205
			ribbon.rotation.x = 0.0 if ribbon_in else 0.5
			if not ribbon_in and not old_gone:
				old_gone = true
				bin(cover)
				tell("Old screen is free. Check that nothing has shaken loose in there, then take a new one from the tray.")
		"clip":
			clip_in = true
			_place_clip()
			Sfx.play("place")
			tell("The battery clip is pressed in tight.", "good")
		"screen":
			if ribbon_in:
				tell("Unclip the ribbon before lifting the screen.")
				return
			new_screen = null
			hold(part, point)
		"tray":
			if new_screen:
				tell("There is already a new screen fitted.")
				return
			if not old_gone:
				tell("Unclip the orange ribbon to free the old screen first.")
				return
			if not Shop.take("phone_screen"):
				tell("No screens in stock. Order one at the computer.", "bad")
				return
			var s := RepairPart.make(self, "screen", Vector3(0.16, 0.014, 0.3), Vector3.ZERO)
			_screen_model(s, false)
			s.rotation.y = [PI / 2, PI, -PI / 2].pick_random()
			grab_from_tray(part, s, PI / 2, point)
			tell("Right-click or R turns it. The camera notch goes at the top.")


func _place_clip() -> void:
	clip.position = Vector3(0.05, 0.027, 0) if clip_in else Vector3(0.056, 0.032, 0.03)
	clip.rotation.y = 0.0 if clip_in else 0.6


func _screen_model(parent: Node, cracked: bool) -> void:
	Kit.slab(parent, Vector3(0.16, 0.01, 0.3), Vector3.ZERO, Color("11151e"), 0.02)
	Kit.slab(parent, Vector3(0.144, 0.002, 0.27), Vector3(0, 0.0055, 0), Color("33415c") if cracked else Color("2f7cf0"), 0.014, 0.0 if cracked else 0.5)
	Kit.box(parent, Vector3(0.045, 0.002, 0.012), Vector3(0, 0.0068, -0.12), Color("11151e"), 0.0005)
	var d := Detail.new()
	d.box(Vector3(0.022, 0.0006, 0.0025), Vector3(0, 0.0052, -0.142), Color("4a4a5c"), 0.0, 0.0002)
	d.cyl(0.0035, 0.0008, Vector3(0.014, 0.0079, -0.12), Color("2f4a7a"), Basis(), 8)
	if cracked:
		# Splinters between the big cracks.
		for i in 9:
			var a := i * 0.7
			d.box(Vector3(0.012 + 0.005 * (i % 3), 0.0008, 0.0012), Vector3(0.02 + cos(a) * (0.022 + 0.004 * (i % 4)), 0.0071, -0.03 - sin(a) * (0.022 + 0.004 * (i % 4))), Color("b9c8da"), a + 1.3, 0.0002)
	else:
		d.box(Vector3(0.1, 0.0008, 0.018), Vector3(0, 0.0068, -0.07), Color("eafcff"), 0.0, 0.0003, 0.4)
		d.box(Vector3(0.11, 0.0008, 0.026), Vector3(0, 0.0068, 0.11), Color("bff0f7"), 0.0, 0.0003, 0.3)
		for i in 4:
			d.box(Vector3(0.018, 0.0008, 0.018), Vector3((i - 1.5) * 0.026, 0.0075, 0.11), [Color("4cc26a"), Color("e2574c"), Color("8f62b5"), Color("f2c14e")][i], 0.0, 0.0003, 0.3)
	d.build(parent)
	if cracked:
		var at := Vector3(0.02, 0.0072, -0.03)
		for a in [0.3, 1.1, 1.9, 2.7, 3.6, 4.4, 5.4]:
			var length := 0.05 + 0.02 * sin(a * 5.0)
			var c := Kit.box(parent, Vector3(length, 0.0012, 0.0022), at + Vector3(cos(a), 0, -sin(a)) * length / 2, Color("dfeaf5"), 0.0003)
			c.rotation.y = a
	else:
		for i in 6:
			Kit.box(parent, Vector3(0.028, 0.0015, 0.028), Vector3((i % 3 - 1) * 0.042, 0.007, 0.0 + (i / 3) * 0.045),
				[Color("ff9a5c"), Color("ffffff"), Color("7be09a")][i % 3], 0.0004)
