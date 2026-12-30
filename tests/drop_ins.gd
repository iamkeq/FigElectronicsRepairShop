extends TestDriver
## A full day with drop-in customers, first with nobody at the counter, then with everyone served.
## godot --path . res://tests/drop_ins.tscn -- drop_ins


func run_test() -> void:
	Main.walk_ins = true
	for lazy in [true, false]:
		Shop.start_day()
		Shop.day = 4
		for id in Shop.stock:
			Shop.stock[id] = 20
		open_shop()
		var seen := {}
		Engine.time_scale = 12.0
		var t := 0.0
		while t < 900.0 and not (main.closed and main.people.is_empty()):
			await get_tree().process_frame
			t += get_process_delta_time()
			for c in main.people:
				seen[c.info.id] = true
			if lazy or main.busy or main.line.is_empty() or main.line[0].walking:
				continue
			var c: Customer = main.line[0]
			main._serve(c)
			if main.busy:
				await get_tree().process_frame
				var room: bool = main._room_on_rack()
				main.hud.intake_done.emit("no" if not room else ("today" if main.rng.randf() < 0.5 else "tomorrow"), c.info.fair[0])
				if room and main.rng.randf() < 0.7:
					main.jobs[-1].do_for_player("test", 1.0)
		Engine.time_scale = 1.0
		var drop_ins := seen.keys().filter(func(id: String) -> bool: return id.begins_with("walk_in")).size()
		print("INFO  seen %d, drop-ins %d, lost %d, %s, jobs left %d" % [seen.size(), drop_ins, Shop.lost, Shop.stats, main.jobs.size()])
		check(main.closed and main.minutes == Main.CLOSING and main.people.is_empty(), "the day ends by itself and everyone goes home")
		check(drop_ins > 0, "people drop in once the rush is over (%d)" % drop_ins)
		check(Shop.lost > 5 if lazy else Shop.lost <= 2, "%d customers gave up" % Shop.lost)
		main._end_day()
		check(main.day_over, "the day book closes the day")
	finish()
