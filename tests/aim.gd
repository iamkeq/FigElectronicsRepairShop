extends TestDriver
## Whatever is in your hand sits right under the mouse, and the socket that lights up is the one it goes into.
## godot --path . res://tests/aim.tscn -- aim


func run_test() -> void:
	var gus := Guests.regulars().filter(func(g: Dictionary) -> bool: return g.id == "gus")
	Shop.start_day()
	cast = gus
	open_shop()
	await front("gus")
	await use_customer()
	await press("I can do that today")
	await wait(0.4)
	var d := await open_job("gus") as StereoDevice
	await wait(0.6)
	for held in 5:
		for row in 5:
			await move_mouse(at(d.plugs[held]))
			await button(at(d.plugs[held]), true)
			for off in [Vector2.ZERO, Vector2(-14, -8), Vector2(12, 8)]:
				var p: Vector2 = at(d.sockets[row]) + off
				await move_mouse(p)
				if at(d.plugs[held]).distance_to(p) > 2.0:
					check(false, "plug %d is drawn %s from the mouse" % [held, at(d.plugs[held]) - p])
				if main.bench._hover != d.sockets[row]:
					check(false, "wire %d over socket %d at %s lights the wrong thing" % [held, row, off])
			if held == 0:
				await shot("aim_%d" % row)
			await button(at(d.sockets[row]), false)
			check(d.joined[held] == row, "wire %d goes into socket %d" % [held, row])
	# Coming in high still finds the top one, and letting go in the middle leaves the wire loose.
	await button(at(d.plugs[0]), true)
	var high := at(d.sockets[0]) - Vector2(0, 26)
	await move_mouse(high)
	check(main.bench._hover == d.sockets[0], "just above the top socket still lights it")
	await button(high, false)
	check(d.joined[0] == 0, "and the wire goes in")
	await button(at(d.plugs[0]), true)
	var middle: Vector2 = main.bench.camera.unproject_position(d.to_global(Vector3(-0.02, 0.06, 0)))
	await move_mouse(middle)
	check(main.bench._hover == null, "nothing lights up away from the sockets")
	await button(middle, false)
	check(d.joined[0] == -1, "and the wire stays loose")
	# Every other repair carries its parts the same way.
	var plain := RepairDevice.new()
	main.bench.add_child(plain)
	var spare := RepairPart.make(plain, "spare", Vector3.ONE * 0.02, Vector3.ZERO)
	for p in [Vector2(500, 260), Vector2(700, 330), Vector2(860, 420)]:
		plain.hold(spare, main.bench._plane_point(p))
		check(at(spare).distance_to(p) < 2.0, "a held part follows the mouse exactly")
	finish()
