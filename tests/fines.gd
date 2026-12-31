extends TestDriver
## Stolen things: paying a fine, disputing one, and handing the thing to the police.
## godot --path . res://tests/fines.tscn -- fines


func run_test() -> void:
	# Never looked: let off once, then half.
	for round in 2:
		await jones(false)
		var before := Shop.cash
		await front("officer")
		await use_customer()
		await shot("fine_ask")
		await press("Dispute it")
		await shot("fine_answer_%d" % round)
		await press("OK")
		await wait(0.3)
		var due := 0 if round == 0 else Main.SHADY_FINE / 2
		check(before - Shop.cash == due and Shop.stats.fines == due, "without looking, dispute %d costs $%d" % [round + 1, before - Shop.cash])
		check(Shop.case.is_empty() and not main.busy, "the case is closed")
	# Saw the name: arguing makes it worse, paying does not.
	for argue in [true, false]:
		await jones(true)
		var before := Shop.cash
		await front("officer")
		await use_customer()
		await press("Dispute it" if argue else "Pay the fine")
		if argue:
			await shot("fine_lost")
			await press("OK")
		await wait(0.3)
		check(before - Shop.cash == Main.SHADY_FINE + (Main.LOST_DISPUTE if argue else 0), "having looked, %s costs $%d" % ["arguing" if argue else "paying", before - Shop.cash])
	# Handed in: a reward, no job and no officer.
	await jones(true, true)
	check(Shop.stats.rewards == Main.REWARD and main.jobs.is_empty() and Shop.case.is_empty(), "the police pay a reward of $%d" % Shop.stats.rewards)
	check(Shop.net() == Main.REWARD - Shop.rent() - Shop.wages(), "the reward counts in the day's result")
	# Mr. Smith's phone, handed in: Priya comes to have it repaired and nobody is fined.
	Shop.day = 1
	cast = Guests.regulars().filter(func(g: Dictionary) -> bool: return g.id in ["smith", "priya"])
	again()
	await front("smith")
	await use_customer()
	await press("Look closer")
	await wait(0.1)
	await press("Hand it to the police")
	await front("priya")
	check(main.line[0].purpose == "repair" and "police gave me" in main.line[0].info.line and Shop.stats.fines == 0, "Priya thanks you and wants it repaired")
	# The same phone, repaired: Priya brings the officer, and both leave once it is settled.
	Shop.day = 1
	cast = Guests.regulars().filter(func(g: Dictionary) -> bool: return g.id in ["smith", "priya"])
	again()
	await front("smith")
	await use_customer()
	await press("Look closer")
	await wait(0.1)
	await press("That will be done tomorrow")
	await front("priya")
	await wait(2.5)
	await use_customer()
	await shot("fine_priya")
	check(main.people.any(func(c: Customer) -> bool: return c.info.id == "officer"), "the officer came in with Priya")
	await press("Pay the fine")
	await until("both to leave", func() -> bool: return main.people.is_empty(), 30.0)
	check(Shop.stats.fines == Main.FINE and main.jobs.is_empty(), "the phone goes back and the fine is $%d" % Shop.stats.fines)
	# An officer who did not make it before closing comes the next morning, also after loading the game.
	Shop.case = {"looked": true}
	Shop.finish_day()
	Shop.new_game()
	check(Shop.load_game() and Shop.case.get("looked", false) and Shop.excused, "the case is saved")
	again()
	check(main.visitors.any(func(v: Dictionary) -> bool: return v.id == "officer"), "the officer comes the next morning")
	# Nothing odd about an honest customer.
	var honest: Dictionary = Guests.regulars()[0]
	main.hud.show_intake(honest)
	await press("Look closer")
	check(not main.hud.find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.is_visible_in_tree() and b.text == "Hand it to the police"), "honest customers get no warning")
	finish()


func again() -> void:
	Shop.start_day()
	open_shop()


## One shady customer. Repairs the handheld for him, or hands it in.
func jones(look: bool, police := false) -> void:
	Shop.day = 3
	var g := Guests._shady(RandomNumberGenerator.new())
	g.id = "jones"
	g.erase("only")
	cast = [g]
	again()
	await front("jones")
	await use_customer()
	if look:
		await press("Look closer")
		await wait(0.1)
		await shot("fine_warning")
	if police:
		await press("Hand it to the police")
		await wait(0.4)
		return
	await press("I can do that today")
	await wait(0.5)
	main.jobs[0].do_for_player("test", 1.0)
	await front("jones")
	await use_customer()
