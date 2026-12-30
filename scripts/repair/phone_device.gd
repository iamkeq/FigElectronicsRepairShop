class_name PhoneDevice extends RepairDevice
## Cracked screen: unclip its ribbon, bin it, line up a new one, clip the ribbon back in.
## The battery clip underneath may have been knocked loose too.

const SEAT := Vector3(0, 0.03, 0)

var new_screen: RepairPart  ## fitted replacement, or null
var ribbon_in := true
var clip_in := true
var old_gone := false
var ribbon: RepairPart
var clip: RepairPart


func setup(colour: Color, loose_clip: bool, sticker: bool) -> void:
	view_distance = 0.5
	cover_away = Vector3(-0.3, 0.02, -0.02)
	clip_in = not loose_clip
	DeviceModels.put(self, "phone_body", Vector3.ZERO, colour)
	clip = RepairPart.make(self, "clip", Vector3(0.05, 0.03, 0.05), Vector3(0.05, 0.027, 0))
	DeviceModels.put(clip, "phone_clip")
	_place_clip()
	ribbon = RepairPart.make(self, "ribbon", Vector3(0.07, 0.03, 0.05), Vector3(0.04, 0.03, -0.175))
	DeviceModels.put(ribbon, "phone_ribbon")
	var cracked := RepairPart.make(self, "cover", Vector3(0.16, 0.014, 0.3), SEAT)
	_screen_model(cracked, true)
	set_cover(cracked)
	add_screw(Vector3(-0.05, 0.022, 0.172))
	add_screw(Vector3(0.05, 0.022, 0.172))
	if sticker:
		DeviceModels.put(self, "fox_sticker", Vector3(0, 0.0208, 0.1645)).scale = Vector3(0.68, 1, 0.68)
	var tray := add_tray("phone_screen", Vector3(0.33, 0, 0))
	var spare := Node3D.new()
	spare.scale = Vector3.ONE * 0.46
	tray.add_child(spare)
	_screen_model(spare, false)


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
	clip.position = Vector3(0.05, 0.027, 0) if clip_in else Vector3(0.056, 0.025, 0.03)
	clip.rotation.y = 0.0 if clip_in else 0.6


func _screen_model(parent: Node, cracked: bool) -> void:
	DeviceModels.put(parent, "phone_screen_cracked" if cracked else "phone_screen")
