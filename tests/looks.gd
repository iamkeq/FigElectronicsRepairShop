extends TestDriver
## Checks the people made up by CustomerCreator: same dice give the same people, nobody comes twice, every part exists
## and everyone can be built and walk.
## godot --path . res://tests/looks.tscn -- looks <folder for screenshots>

const COLOURS := ["d9a27c", "b98863", "b8605c", "b97a55", "6b4a2f", "4a3222", "3b281b", "c94f3f", "9a3c30", "f0ece2", "2a2a2e", "3f7f8f", "2f6270"]


func run_test() -> void:
	var parts := CustomerCreator.library()
	var missing := {}
	for h: String in CustomerCreator.HEADS:
		for id in ["head_%s", "head_%s_stubble", "freckles_%s"]:
			missing[id % h] = true
		for b: String in CustomerCreator.BEARDS.slice(1):
			missing[b + "_" + h] = true
	for h: String in CustomerCreator.HAIR_ANY + CustomerCreator.HAIR_M + CustomerCreator.HAIR_F:
		if h != "bald":
			missing["hair_" + h] = true
			missing["hair_" + h + "_hat"] = true
	for id: String in CustomerCreator.HATS + CustomerCreator.BANDS + ["earrings", "hoops"] + CustomerCreator.GLASSES.map(func(g: String) -> String: return "glasses_" + g):
		missing[id] = true
	var count := missing.size()
	for id: String in missing.keys():
		if parts.has(id):
			missing.erase(id)
	check(missing.is_empty(), "all %d head parts are in parts.glb %s" % [count, missing.keys()])

	# The same dice and the same history give the same people, also after a trip through the saved game.
	var a := _week(7, 12)
	check(str(a) == str(_week(7, 12)), "the same seed gives the same people")
	check(str(a) != str(_week(8, 12)), "another seed gives other people")
	var kept: Array = JSON.parse_string(JSON.stringify(CustomerCreator.new(_dice(3), []).history))
	check(kept.is_empty(), "a new creator starts with no history")

	# A few hundred visitors over thirty days, twelve a day, carried over between days the way the game does it.
	var worst := 0.0
	var same_day := 0
	var names := 0
	var exact := {}
	var people: Array[Dictionary] = []
	for run in [11, 12, 13]:
		var days := _week(run, 30)
		for d in days.size():
			var lately: Array = []
			for back in range(maxi(0, d - 2), d):
				lately.append_array(days[back])
			for i in days[d].size():
				var p: Dictionary = days[d][i]
				people.append(p)
				exact[str(run) + str(p.look.traits)] = true
				for other: Dictionary in lately + days[d].slice(0, i):
					worst = maxf(worst, CustomerCreator.likeness(p.look.traits, other.look.traits))
					names += int(p.name == other.name)
				for other: Dictionary in days[d].slice(0, i):
					same_day += int(p.look.model == other.look.model and p.look.traits.get_slice("|", 1) == other.look.traits.get_slice("|", 1))
	check(people.size() == 1080 and exact.size() == people.size(), "%d people, %d different" % [people.size(), exact.size()])
	check(worst < 0.62, "nobody looks much like anyone from the last three days (closest %.2f)" % worst)
	check(same_day == 0, "no two people in a day wear the same clothes in the same colour")
	check(names == 0, "no name comes back within three days")

	# Build them all.
	var bad: Array[String] = []
	var kids := 0
	for n in people.size():
		if n % 5:
			continue
		var p: Dictionary = people[n]
		for id: String in p.look.head + p.look.chest:
			if not parts.has(id):
				bad.append(id)
		for id: String in p.look.parts:
			if not id in COLOURS or not Color.html_is_valid(p.look.parts[id]):
				bad.append("colour " + id)
		var c := Customer.new()
		c.setup(p.merged({"purpose": "buy"}))
		add_child(c)
		kids += int(c._size < 0.85)
		var ids := {}
		for mi: MeshInstance3D in c._model.find_children("*", "MeshInstance3D", true, false):
			for s in mi.mesh.get_surface_count():
				ids[mi.mesh.surface_get_material(s).resource_name.trim_prefix("c")] = true
		for id: String in p.look.paint:
			if not ids.has(id):
				bad.append("%s has no colour %s" % [p.look.model, id])
		if c._model.find_child("person_head", true, false) or c._model.find_children("*", "BoneAttachment3D", true, false).is_empty():
			bad.append(p.look.model + " head")
		for clip in ["Idle", "Walk", "CarryIdle"]:
			if not c._anim.has_animation(clip):
				bad.append(p.look.model + " " + clip)
			else:
				c._anim.play(clip)
				c._anim.advance(0.3)
		c.free()
		if n % 100 == 0:
			await get_tree().process_frame
	check(bad.is_empty(), "every fifth one can be built, painted and animated %s" % [bad.slice(0, 5)])
	check(kids > 10, "children come in too (%d)" % kids)

	# Every new game begins differently.
	var starts := []
	var orders := {}
	for n in 40:
		Shop.new_game()
		var list := Guests.for_day(1, _dice(700 + n))
		starts.append(list[0].device)
		orders[str(list.map(func(g: Dictionary) -> String: return g.name + g.get("device", g.get("item", ""))))] = true
		var ids := list.map(func(g: Dictionary) -> String: return g.id)
		if ids.has("priya") != ids.has("smith") or list.size() != 7 or list.filter(func(g: Dictionary) -> bool: return g.purpose == "repair").size() < 5 or list[0].has("only"):
			check(false, "day 1 is a fair day %s" % [list])
	check(range(3, 40).all(func(n: int) -> bool: return not starts[n] in starts.slice(n - 3, n)), "a new game never begins like the three before it %s" % [starts.slice(0, 10)])
	check(orders.size() == 40, "no two first days are alike (%d of 40)" % orders.size())

	# The game's own days.
	var rng := _dice(5)
	Shop.new_game()
	for day in range(2, 8):
		Guests.for_day(day, rng)
	check(Shop.recent_guests.size() > 20, "the shop remembers who came by (%d)" % Shop.recent_guests.size())
	var round_trip: Array = JSON.parse_string(JSON.stringify({"g": Shop.recent_guests})).g
	var one := CustomerCreator.new(_dice(9), Shop.recent_guests.duplicate()).person()
	check(str(one) == str(CustomerCreator.new(_dice(9), round_trip).person()), "history survives being saved")
	# A game saved before the shop remembered anyone, and one saved now.
	Shop.save_game()
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Shop.save_path))
	var remembered := Shop.recent_guests.duplicate()
	Shop.load_game()
	check(remembered.size() > 20 and Shop.recent_guests == remembered, "a saved game brings the memory back")
	saved.erase("recent_guests")
	saved.day = 4
	saved.cash = 321
	var file := FileAccess.open(Shop.save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(saved))
	file.close()
	Shop.load_game()
	check(Shop.day == 4 and Shop.cash == 321 and Shop.recent_guests.is_empty(), "a save from before this still loads")
	check(not Guests.for_day(Shop.day, rng).is_empty() and Shop.recent_guests.size() > 3, "and its next day has customers")
	var shady := CustomerCreator.new(_dice(1), []).person({"shady": true, "paint": Guests.SHADY_PAINT})
	check(shady.look.model == "Customer_angler" and "hat_bucket" in shady.look.head and shady.look.paint["a8925e"] == Guests.SHADY_PAINT["a8925e"], "shady customers keep the dark hat and coat")
	finish()


func _dice(from: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = from
	return rng


func _week(from: int, days: int) -> Array:
	var rng := _dice(from)
	var past: Array = []
	var out := []
	for d in days:
		var creator := CustomerCreator.new(rng, past)
		out.append(range(12).map(func(i: int) -> Dictionary: return creator.person({"kid": true} if i % 6 == 5 else {})))
	return out
