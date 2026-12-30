extends Node3D
## Runs the day: who comes in, the queue at the counter, jobs, sales and closing time.

const DOOR := Vector3(-2.52, 0, 3.2)
const OUTSIDE := Vector3(-2.52, 0, 6.5)
const AT_COUNTER := Vector3(-0.6, 0, 0.42)
const SHELF_SPOT := Vector3(2.85, 0, 1.2)
const WAIT_SPOTS: Array[Vector3] = [Vector3(0.6, 0, 2.75), Vector3(1.3, 0, 2.75), Vector3(2.0, 0, 2.75), Vector3(2.7, 0, 2.75)]
const RACK_X: Array[float] = [-1.35, -0.55, 0.25, 1.05]
const FINE := 80

## Set by the automated play-through so it never grabs the real mouse.
static var hands_off := false

var room := ShopRoom.new()
var player := Player.new()
var bench := RepairBench.new()
var hud := Hud.new()
var visitors: Array = []
var line: Array[Customer] = []
var people: Array[Customer] = []
var jobs: Array[RepairJob] = []
var rack: Array = [null, null, null, null]
var flags := {}
var next_in := 3.0
var elapsed := 0.0
var busy := false
var day_over := false
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	_actions()
	rng.randomize()
	Shop.reset()
	add_child(room)
	add_child(player)
	player.position = Vector3(-0.6, 0.02, -1.35)
	player.rotation.y = PI
	bench.position = Vector3(-0.2, 0.906, -2.85)
	add_child(bench)
	add_child(hud)
	bench.said.connect(hud.bench_say)
	bench.closed.connect(_bench_closed)
	hud.test_pressed.connect(func() -> void:
		if bench.job:
			bench.job.device.test())
	hud.leave_pressed.connect(func() -> void: bench.leave())
	hud.ordered.connect(_order)
	hud.panel_closed.connect(_resume)
	hud.restart_pressed.connect(func() -> void: get_tree().reload_current_scene())
	Interactable.make(self, Vector3(0.55, 0.5, 0.5), Vector3(0.35, 1.18, -0.35),
		func() -> String: return "Check stock and prices", _use_computer, room.computer)
	Interactable.make(self, Vector3(0.6, 0.5, 0.3), Vector3(-2.52, 1.6, 3.6),
		func() -> String: return "Close up for the day" if _all_served() else "",
		_end_day, room.door_sign_node)
	visitors = _guest_list()
	_list_jobs()
	player.camera.make_current()
	_mouse(false)
	hud.toast("Good morning! Your first customer is on the way. Look at them and press E.", 6)


func _actions() -> void:
	var keys := {"forward": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
		"use": [KEY_E], "turn": [KEY_R], "menu": [KEY_ESCAPE]}
	for a in keys:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a)
		for k in keys[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	if not InputMap.action_has_event("use", click):
		InputMap.action_add_event("use", click)


func _guest_list() -> Array:
	return [
		{"id": "edna", "purpose": "repair", "name": "Edna", "skin": Color("e8b796"), "top": Color("8f62b5"), "hair": Color("d8d3df"), "style": "bun", "size": 0.92,
			"line": "My remote has stopped working. My stories start at four, and I refuse to stand up to change the channel.",
			"device": "remote", "device_name": "TV remote", "clue": "It rattles when you shake it. Two AA batteries, and they have been in there since the last century.",
			"parts": "2 AA batteries", "fair": [15, 25], "budget": 30, "thanks": "It clicks! You have saved my afternoon."},
		{"id": "theo", "purpose": "buy", "name": "Theo", "skin": Color("a86f4c"), "top": Color("e2574c"), "hair": Color("2a1c2e"), "style": "cap",
			"item": "cable", "count": 1, "limit": 14},
		{"id": "gus", "purpose": "repair", "name": "Gus", "skin": Color("f0c3a0"), "top": Color("d08a3a"), "hair": Color("8a4a2a"), "beard": true, "size": 1.06,
			"line": "This stereo only plays polka, and only after midnight. My cousin rewired it to help. Now it plays nothing, and I miss the polka.",
			"device": "stereo", "device_name": "Vintage stereo", "clue": "Somebody has been inside with more confidence than skill. There is a faint burnt smell too.",
			"parts": "maybe 1 glass fuse", "fair": [40, 65], "budget": 75, "thanks": "Listen to that! Polka, in broad daylight!"},
		{"id": "smith", "purpose": "repair", "name": "\"Mr. Smith\"", "skin": Color("e5bfa5"), "top": Color("3a3a4c"), "hair": Color("26222f"), "style": "hat", "legs": Color("26222f"),
			"line": "Smashed my phone. My own phone, which is mine. Quick and quiet, and I'll pay double. Don't turn it on.",
			"device": "phone", "device_name": "Phone with a smashed screen", "clue": "A fox sticker with a name on it: \"Priya\". The lock screen shows somebody who is definitely not Mr. Smith.",
			"parts": "1 phone screen", "fair": [55, 85], "budget": 150, "sticker": true, "thanks": "Pleasure. You never saw me."},
		{"id": "mei", "purpose": "buy", "name": "Mei", "skin": Color("f2cda6"), "top": Color("4fb3a5"), "hair": Color("1d1626"), "style": "long",
			"item": "battery", "count": 4, "limit": 6},
		{"id": "oscar", "purpose": "repair", "name": "Oscar", "skin": Color("8a5a3c"), "top": Color("f2c14e"), "hair": Color("1d1626"), "size": 0.72,
			"line": "Sir Beeps-a-Lot fell asleep and won't wake up. I left him in the bath, but only for a bit. I have my birthday money!",
			"device": "robot", "device_name": "Toy robot, slightly damp", "clue": "Four AA batteries, and something green is growing by one of the contacts.",
			"parts": "4 AA batteries", "fair": [20, 35], "budget": 40, "thanks": "SIR BEEPS-A-LOT! He says thank you. He says it in beeps."},
		{"id": "priya", "after": "smith", "purpose": "repair", "name": "Priya", "skin": Color("b57a52"), "top": Color("e87fa8"), "hair": Color("2a1c2e"), "style": "long",
			"line": "Someone stole my phone, then dropped it outside your shop when you sent them packing! The screen is wrecked, but I have it back. Can you fix it?",
			"device": "phone", "device_name": "Phone with a fox sticker", "clue": "The fox sticker says \"Priya\", and so does she. This one is genuine.",
			"parts": "1 phone screen", "fair": [55, 85], "budget": 95, "sticker": true, "bonus": 15, "thanks": "It's perfect. Here is something extra for being honest."},
	]


## --- Day loop ---

func _process(delta: float) -> void:
	hud.set_prompt("[E]  " + player.target.prompt.call() if is_instance_valid(player.target) and player.enabled else "")
	if day_over:
		return
	elapsed += delta
	var minutes := mini(9 * 60 + int(elapsed * 1.2), 17 * 60)
	hud.set_clock("Day 1   %d:%02d %s" % [(minutes / 60 - 1) % 12 + 1, minutes % 60, "AM" if minutes < 720 else "PM"])
	for c in people:
		if c.job and not c.job.done:
			c.waited += delta
		if not c.walking and c.job and not c.job.done:
			c.face(player.position, delta)
		elif not c.walking and c in line:
			c.face(player.position if line[0] == c else AT_COUNTER, delta)
	if visitors.is_empty():
		return
	next_in -= delta
	if people.is_empty():
		next_in = minf(next_in, 2.5)
	if next_in <= 0.0 and people.size() < 4 and _may_arrive(visitors[0]):
		_arrive(visitors.pop_front())
		next_in = 32.0


func _may_arrive(v: Dictionary) -> bool:
	return not v.has("after") or flags.has(v.after + "_gone")


func _all_served() -> bool:
	return visitors.is_empty() and people.is_empty() and not day_over


func _arrive(v: Dictionary) -> void:
	if v.id == "priya" and flags.has("fixed_stolen"):
		v.purpose = "talk"
	var c := Customer.new()
	c.setup(v)
	c.position = OUTSIDE
	add_child(c)
	c.rotation.y = PI
	people.append(c)
	Interactable.make(c, Vector3(0.75, 1.95, 0.6), Vector3(0, 0.98, 0), _customer_prompt.bind(c), _serve.bind(c), c._body)
	Sfx.play("bell")
	if v.purpose == "buy":
		c.walk([DOOR, Vector3(-0.8, 0, 2.0), SHELF_SPOT] as Array[Vector3])
		await c.arrived
		c.face(Vector3(4, 0, 1.2))
		await get_tree().create_timer(2.5).timeout
		if is_instance_valid(c):
			_join_line(c)
	else:
		_join_line(c)


func _join_line(c: Customer) -> void:
	line.append(c)
	_shuffle_line()


func _shuffle_line() -> void:
	for i in line.size():
		var spot := AT_COUNTER + Vector3(-0.25 * i, 0, 0.85 * i)
		var path: Array[Vector3] = [spot]
		if line[i].position.z > 3.3:
			path.push_front(DOOR)
		if line[i].position.distance_to(spot) > 0.06:
			line[i].walk(path)


func _customer_prompt(c: Customer) -> String:
	if line.is_empty() or line[0] != c or c.walking:
		return ""
	match c.purpose:
		"repair": return "Talk to " + c.info.name
		"buy": return "Ring up " + c.info.name
		"collect": return "Hand it back and take $%d" % c.job.quote
		"talk": return "Talk to " + c.info.name
	return ""


func _send_home(c: Customer) -> void:
	line.erase(c)
	_shuffle_line()
	c.purpose = ""
	c.walk([Vector3(-1.9, 0, 1.6), DOOR, OUTSIDE] as Array[Vector3])
	await c.arrived
	people.erase(c)
	flags[c.info.id + "_gone"] = true
	c.queue_free()
	if _all_served():
		hud.toast("That was the last customer. Flip the sign on the door to close up.", 10)


func _serve(c: Customer) -> void:
	match c.purpose:
		"repair": _take_in(c)
		"buy": _sell(c)
		"collect": _collect(c)
		"talk": _priya_talk(c)


## --- Jobs ---

func _take_in(c: Customer) -> void:
	var device := _make_device(c.info)
	device.position = Vector3(-0.6, 0.95, -0.35)
	device.rotation.y = PI
	add_child(device)
	_pause_for_panel()
	hud.show_intake(c.info)
	var result: Array = await hud.intake_done
	_resume()
	if not result[0]:
		device.queue_free()
		if c.info.id == "smith":
			flags.refused_smith = true
			Shop.notes.append("You turned away a stolen phone.")
			hud.toast("\"Fine. Never liked this place.\" He hurries out, and something clatters on the pavement.")
		else:
			hud.toast("\"No? I'll try somewhere else, then.\"" if result[1] == 0 else "\"I'll find someone cheaper.\"")
		_send_home(c)
		return
	var job := RepairJob.new()
	job.customer = c
	job.kind = c.info.device
	job.title = c.info.device_name
	job.quote = result[1]
	job.device = device
	c.job = job
	jobs.append(job)
	job.completed.connect(_job_done.bind(job))
	_to_rack(job)
	Sfx.play("place")
	hud.toast("Deal! It is on the rack above your workbench.")
	c.purpose = ""
	line.erase(c)
	_shuffle_line()
	var taken := people.filter(func(p: Customer) -> bool: return p != c).map(func(p: Customer) -> int: return p.get_meta("seat", -1))
	for i in WAIT_SPOTS.size():
		if not i in taken:
			c.set_meta("seat", i)
			c.walk([Vector3(WAIT_SPOTS[i].x, 0, 1.6), WAIT_SPOTS[i]] as Array[Vector3])
			break
	_list_jobs()


func _make_device(info: Dictionary) -> RepairDevice:
	match info.device:
		"stereo":
			var s := StereoDevice.new()
			s.setup(rng)
			return s
		"phone":
			var p := PhoneDevice.new()
			p.setup(Color("e87fa8"), true, info.get("sticker", false))
			return p
		_:
			var b := BatteryDevice.new()
			b.setup(4 if info.device == "robot" else 2, info.device == "robot", info.device == "robot")
			return b


func _to_rack(job: RepairJob) -> void:
	var i := rack.find(null)
	rack[i] = job
	var d := job.device
	if d.get_parent():
		d.get_parent().remove_child(d)
	add_child(d)
	d.position = Vector3(RACK_X[i], 1.53, -3.06)
	d.rotation = Vector3.ZERO
	d.scale = Vector3.ONE * 0.9
	var spot := Interactable.make(self, Vector3(0.6, 0.3, 0.5), Vector3(RACK_X[i], 1.62, -3.0),
		func() -> String: return "Repair the " + job.title, Callable(self, "_start_job").bind(job), d)
	job.set_meta("spot", spot)


func _off_rack(job: RepairJob) -> void:
	var i := rack.find(job)
	if i < 0:
		return
	rack[i] = null
	Kit.highlight(job.device, false)
	job.get_meta("spot").queue_free()


func _start_job(job: RepairJob) -> void:
	if busy:
		return
	_off_rack(job)
	_pause_for_panel()
	hud.show_bench(job.title)
	bench.start(job)


func _bench_closed(job: RepairJob, finished: bool) -> void:
	hud.hide_bench()
	player.camera.make_current()
	_resume()
	if not finished:
		_to_rack(job)


## Runs however the job was finished, so helpers and machines can plug in here later.
func _job_done(job: RepairJob) -> void:
	_off_rack(job)
	var d := job.device
	if d.get_parent():
		d.get_parent().remove_child(d)
	add_child(d)
	d.position = Vector3(-2.15 - 0.55 * (jobs.find(job) % 3), 0.95, -0.35)
	d.rotation.y = PI
	d.scale = Vector3.ONE * 0.9
	job.customer.purpose = "collect"
	job.customer.set_meta("seat", -1)
	_join_line(job.customer)
	hud.toast("%s is ready. %s is coming to the counter to collect it." % [job.title, job.customer.info.name])
	_list_jobs()


func _collect(c: Customer) -> void:
	var job := c.job
	Shop.earn(job.quote, "repairs")
	Shop.stats.jobs += 1
	var rate := 0.2 if job.quality > 0.95 else (0.1 if job.quality > 0.7 else 0.0)
	if c.waited > 180.0:
		rate *= 0.5
	var tip := int(round(job.quote * rate)) + int(c.info.get("bonus", 0))
	if tip > 0:
		Shop.earn(tip, "tips")
	Sfx.play("cash")
	hud.toast("\"%s\"   +$%d%s" % [c.info.thanks, job.quote, "  and a $%d tip" % tip if tip > 0 else ""])
	if c.info.id == "smith":
		flags.fixed_stolen = true
	job.device.queue_free()
	jobs.erase(job)
	_list_jobs()
	_send_home(c)


func _priya_talk(c: Customer) -> void:
	_pause_for_panel()
	hud.show_message("Priya", "\"Hi. My phone was stolen this morning. It has a fox sticker with my name on it. The police say somebody had it repaired here... by you.\"\n\nYou hand over your work records. The officer with her hands you a $%d fine for handling stolen goods." % FINE, "Pay the fine")
	await hud.panel_closed
	Shop.cash -= FINE
	Shop.stats.fines += FINE
	Shop.notes.append("You repaired a stolen phone, and its owner found out.")
	Shop.changed.emit()
	_send_home(c)


func _list_jobs() -> void:
	var t := "Jobs"
	for j in jobs:
		t += "\n%s for %s, $%d%s" % [j.title, j.customer.info.name, j.quote, "  (ready)" if j.done else ""]
	hud.set_jobs(t if jobs.size() > 0 else "No jobs waiting")


## --- Selling and stock ---

func _sell(c: Customer) -> void:
	var id: String = c.info.item
	var price: int = Shop.prices[id]
	var count := mini(c.info.count, Shop.stock[id])
	if count == 0:
		hud.toast("\"Sold out of %s? Never mind.\"" % Shop.ITEMS[id].name.to_lower())
	elif price > c.info.limit:
		hud.toast("\"$%d each? No thanks.\"" % price)
	else:
		Shop.take(id, count)
		Shop.earn(price * count, "sales")
		Sfx.play("cash")
		hud.toast("%s buys %d x %s.   +$%d" % [c.info.name, count, Shop.ITEMS[id].name, price * count])
	_send_home(c)


func _use_computer() -> void:
	_pause_for_panel()
	hud.show_computer()


func _order(id: String) -> void:
	if not Shop.spend(Shop.ITEMS[id].cost, "orders"):
		hud.toast("You cannot afford that.")
		return
	hud.toast("%s ordered." % Shop.ITEMS[id].name, 2)
	await get_tree().create_timer(10.0).timeout
	Shop.give(id)
	hud.toast("The courier dropped off: %s." % Shop.ITEMS[id].name.to_lower(), 3)


func _end_day() -> void:
	day_over = true
	room.door_sign.text = "CLOSED"
	room.door_sign.modulate = Color("c9443c")
	Shop.cash -= Shop.RENT
	Shop.changed.emit()
	_pause_for_panel()
	hud.show_summary()


## --- Switching between walking and panels ---

func _pause_for_panel() -> void:
	busy = true
	player.enabled = false
	_mouse(true)


func _resume() -> void:
	get_tree().paused = false
	hud.close_modal()
	busy = false
	player.enabled = true
	_mouse(false)


func _mouse(shown: bool) -> void:
	if not hands_off:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if shown else Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("menu") or day_over:
		return
	if bench.job:
		bench.leave()
	elif not busy:
		_pause_for_panel()
		hud.show_pause()
		get_tree().paused = true
