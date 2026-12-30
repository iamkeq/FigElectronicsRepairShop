extends TestDriver
## Checks the small things players noticed: what fits on screen, whose words are showing, trays, lines and closing time.
## godot --path . res://tests/polish.tscn -- polish [screenshot folder]

const KINDS := ["remote", "robot", "stereo", "phone", "laptop", "handheld", "console", "tv", "cassette", "pad", "printer", "pc", "pc_gaming", "pc_up_gpu", "phone_battery", "phone_swap"]


func run_test() -> void:
	main.visitors.clear()
	for id in Shop.stock:
		Shop.stock[id] = 5
	Shop.changed.emit()
	await wait(0.3)
	await _bench()
	await _rack()
	await _trays()
	await _counter()
	await _orders()
	await _arcade()
	_lines()
	finish()


func _job(kind: String) -> RepairJob:
	var c := Customer.new()
	c.setup({"purpose": "", "name": kind, "id": kind, "thanks": ""})
	c.position = Vector3(2, 0, 2.5)
	main.add_child(c)
	var j := RepairJob.new()
	j.kind = kind
	j.title = kind
	j.customer = c
	j.info = c.info
	j.device = main._make_device({"device": kind})
	main.jobs.append(j)
	main._to_rack(j)
	return j


func _drop(j: RepairJob) -> void:
	main._off_rack(j)
	main.jobs.erase(j)
	j.customer.queue_free()
	j.device.queue_free()
	await get_tree().process_frame


## Everything on the bench must fit above the hint bar, in short and narrow windows too.
func _bench() -> void:
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(1280, 610), Vector2i(1024, 700)]:
		get_window().size = size
		await wait(0.2)
		for kind: String in KINDS:
			var j := _job(kind)
			main._start_job(j)
			await get_tree().process_frame
			var d := j.device
			var view := get_viewport().get_visible_rect().size
			var bar: Control = main.hud._bench.get_child(0)
			var out := Rect2(Vector2(view.x / 2, 200), Vector2.ZERO)
			for p in d.bench_corners():
				out = out.expand(main.bench.camera.unproject_position(d.to_global(p)))
			check(out.position.y >= 0 and out.end.y <= bar.global_position.y and out.position.x >= 0 and out.end.x <= view.x,
				"%s fits a %dx%d window %s" % [kind, size.x, size.y, out])
			if d.cover and size.y != 700:
				for s in d.screws.duplicate():
					d.press(s, Vector3.ZERO)
				d.press(d.cover, Vector3.ZERO)
				await wait(0.6)
			await shot("bench_%d_%s" % [size.y, kind])
			main.bench.leave()
			await _drop(j)
	get_window().size = Vector2i(1280, 720)
	await wait(0.2)


func _rack() -> void:
	for set_ in [["remote", "phone", "laptop", "console", "tv", "phone_battery"], ["robot", "handheld", "pc", "stereo", "tv", "stereo"]]:
		var all := []
		for k: String in set_:
			all.append(_job(k))
		await stand(Vector3(-0.15, 0.02, -1.3), Vector3(-0.15, 1.6, -3.06))
		await shot("rack_" + set_[0])
		for i in set_.size():
			await stand(Vector3(Main.RACK_X[i], 0.02, -1.95), Vector3(Main.RACK_X[i], 1.68, -3.06))
			check(main.player.target != null and main.player.target.prompt.call().begins_with("Repair the " + set_[i]), set_[i] + " can be picked from the rack")
		for j in all:
			await _drop(j)


func _trays() -> void:
	Shop.stock.battery = 1
	Shop.stock.fuse = 0
	Shop.changed.emit()
	for kind in ["robot", "stereo"]:
		var j := _job(kind)
		main._start_job(j)
		await wait(0.2)
		var tray: Node = j.device._trays.values()[0]
		var shown := 0
		for i in range(tray.get_meta("bare"), tray.get_child_count()):
			shown += int(tray.get_child(i).visible)
		check(shown == (1 if kind == "robot" else 0), kind + " tray shows only what is in stock (%d)" % shown)
		await shot("tray_" + kind)
		main.bench.leave()
		await _drop(j)
	Shop.stock.battery = 5


func _visitor(id: String, purpose: String) -> Dictionary:
	return {"id": id, "name": id, "purpose": purpose, "model": "Customer_dad", "item": "cable", "count": 1, "limit": 1, "thanks": "", "rounds": 9}


func _counter() -> void:
	main._arrive(_visitor("Oscar", "buy"))
	await front("Oscar")
	main._arrive(_visitor("Priya", "buy"))
	await wait(6.0)
	# Turned towards the computer, the bubble must not run under the money or off the top.
	main.line[0].speak("Got a minute?")
	var bubble: Node3D = main.line[0]._bubble
	await stand(Vector3(-0.6, 0.02, -1.2), main.line[0].position + Vector3(0, 1.4, 0))
	check(bubble.visible, "bubble shows when you face the customer")
	await shot("bubble_front")
	var hidden := false
	for i in 14:
		await stand(Vector3(-0.6, 0.02, -1.2), Vector3(-0.6 - i * 0.3, 0.9, 0.42))
		await wait(0.1)
		var p: Vector2 = main.player.camera.unproject_position(bubble.global_position)
		var view := get_viewport().get_visible_rect().size
		if bubble.visible:
			check(p.y > 0 and not (p.y < 90 and (p.x > view.x - 150 or p.x < 150)), "bubble is clear of the corners (%s)" % p)
		else:
			hidden = true
	check(hidden, "bubble hides when it would not fit")
	main._serve(main.line[0])  # Oscar says no to the price
	check(main.hud._toast.text.begins_with("Oscar: "), "parting words carry a name: " + main.hud._toast.text)
	await shot("parting_words")
	await until("Priya at the front", func() -> bool: return main.line.size() == 1 and main.line[0].info.id == "Priya" and not main.line[0].walking)
	main.hud.toast("Oscar: \"Bye.\"", 9.0, true)
	await wait(2.2)
	main._greet(main.line[0])
	check(main.hud._toast_box.modulate.a == 0.0, "old words go once the next customer speaks")
	Shop.stock.cable = 0
	main._serve(main.line[0])
	await wait(0.4)
	Engine.time_scale = 8.0
	await until("shop empty", main._all_served)
	Engine.time_scale = 1.0
	await wait(0.2)
	main._use_sign()
	await wait(0.6)
	check("day book" in main.hud._jobs.text, "closing goal stays on screen")
	await stand(Vector3(-0.6, 0.02, -1.35), Vector3(-0.6, 1.5, 3))
	await wait(6.0)
	await shot("all_done")


func _orders() -> void:
	var had: int = Shop.stock.battery
	var cash := Shop.cash
	await stand(Vector3(0.35, 0.02, -1.3), Vector3(0.35, 1.18, -0.35))
	await key(KEY_E)
	await wait(0.2)
	await shot("computer_shelf")
	await press("5 for $10")
	check(Shop.cash == cash - 10 and main.parcels.size() == 5, "five batteries ordered with one click")
	await press("Repair parts")
	await wait(0.2)
	await shot("computer_parts")
	var panel: Control = main.hud.modal.get_child(0)
	check(panel.size.y < get_viewport().get_visible_rect().size.y, "parts page fits (%d high)" % panel.size.y)
	await press("Done")
	await wait(10.5)
	check(Shop.stock.battery == had + 5 and main.parcels.is_empty(), "all five delivered")


## Somebody at the arcade must not hold up the next customer.
func _arcade() -> void:
	Shop.owned.append("arcade_1")
	Shop.upgraded.emit("arcade_1")
	main.visitors.clear()
	main.closed = false
	main.elapsed = 0.0
	main._open_shop()
	main._arrive(_visitor("Gamer", "play"))
	await wait(0.5)
	main.next_in = 40.0
	main.visitors.append(_visitor("Next", "buy"))
	await wait(3.2)
	check(main.visitors.is_empty(), "next customer comes while somebody plays")


## Ten days of customers: nobody repeats a line within three days.
func _lines() -> void:
	var said := []
	var closest := 99
	for day in range(2, 12):
		for g: Dictionary in Guests.for_day(day, main.rng):
			if g.has("line"):
				for back in said:
					if back[1] == g.line:
						closest = mini(closest, day - back[0])
				said.append([day, g.line])
	check(closest >= 2, "closest repeat of a line was %d days apart (%d lines)" % [closest, said.size()])
