extends Node3D
## Runs the day: who comes in, the queue at the counter, jobs, sales and closing time.

const DOOR := Vector3(-2.52, 0, 3.2)
const OUTSIDE := Vector3(-2.52, 0, 6.5)
const AT_COUNTER := Vector3(-0.6, 0, 0.42)
const SHELF_SPOTS := {
	"battery": Vector3(2.85, 0, 1.2), "cable": Vector3(2.85, 0, 0.8), "headphones": Vector3(2.85, 0, 1.6),
	"mouse": Vector3(2.8, 0, -0.5), "keyboard": Vector3(2.8, 0, -0.7), "gamepad": Vector3(2.8, 0, -0.6), "speakers": Vector3(2.8, 0, -0.6),
	"monitor": Vector3(2.9, 0, 2.6),
}
const WAIT_SPOTS: Array[Vector3] = [Vector3(0.6, 0, 2.75), Vector3(1.3, 0, 2.75), Vector3(2.0, 0, 2.75), Vector3(2.7, 0, 2.75)]
const RACK_X: Array[float] = [-1.35, -0.55, 0.25, 1.05]
const FINE := 80
const SHADY_FINE := 90
const PLAY_PRICE := 3
const CLOSING := 17 * 60

signal reload_wanted

## Set by the automated play-through so it never grabs the real mouse.
static var hands_off := false
static var skip_welcome := false  ## tests start straight away
## In a browser the mouse is only captured after a click, and Esc frees it without telling the game.
static var web := OS.has_feature("web")

var room: ShopRoom = ModernRoom.new()
var player := Player.new()
var bench := RepairBench.new()
var hud := Hud.new()
var visitors: Array = []
var line: Array[Customer] = []
var people: Array[Customer] = []
var jobs: Array[RepairJob] = []
var rack: Array = [null, null, null, null]
var flags := {}
var cabinets: Array = [null, null]  ## who is playing each arcade cabinet
var workers: Array[Worker] = []
var parcels: Array[String] = []  ## ordered, not delivered yet
var minutes := 9 * 60
var gap := 32.0
var next_in := 3.0
var elapsed := 0.0
var busy := false
var _had_mouse := false
var day_over := false
var opened := false  ## false until the start screens are out of the way
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	_actions()
	rng.randomize()
	var ask := not Shop.running and Shop.has_save() and Shop.load_game()  # so the title screen shows the saved shop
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
	hud.restart_pressed.connect(func() -> void:
		Shop.new_game()
		_reload())
	hud.next_day_pressed.connect(func() -> void:
		Shop.next_day()
		_reload())
	Shop.upgraded.connect(_upgraded)
	Interactable.make(self, Vector3(0.55, 0.5, 0.5), Vector3(0.35, 1.18, -0.35),
		func() -> String: return "Check stock and prices", _use_computer, room.computer)
	Interactable.make(self, Vector3(0.6, 0.5, 0.3), Vector3(-2.52, 1.6, 3.6),
		func() -> String: return "Close up for the day" if _all_served() or (minutes >= CLOSING and not day_over) else "",
		_end_day, room.door_sign_node)
	player.camera.make_current()
	_list_jobs()
	_show_clock()
	if ask:
		_pause_for_panel()
		hud.show_start()
		hud.continue_pressed.connect(func() -> void:
			Shop.running = true
			_reload(), CONNECT_ONE_SHOT)
		await hud.panel_closed
		Shop.new_game()
		Shop.running = true
		_reload()
		return
	Shop.running = true
	if Shop.day == 1 and not skip_welcome:
		_pause_for_panel()
		hud.show_welcome()
		await hud.panel_closed
		_resume()
	opened = true
	for u in ["helper", "screen_press"]:
		if Shop.has(u):
			_hire(u)
	visitors = Guests.for_day(Shop.day, rng)
	gap = 32.0 if Shop.day == 1 else clampf(480.0 / visitors.size(), 24.0, 45.0)
	_mouse(false)
	if Shop.day == 1:
		hud.toast("Good morning! Your first customer is on the way. Look at them and press E." if not web else "Good morning! Click to look with the mouse, or use the arrow keys. Press E to talk to customers.", 6 if not web else 10)
	elif Shop.day == 2:
		hud.toast("Day 2. Word is spreading, so expect new kinds of devices. The computer sells shop upgrades.", 7)
	else:
		hud.toast("Day %d. Rent is $%d today." % [Shop.day, Shop.rent()], 6)


func _reload() -> void:
	if hands_off:
		reload_wanted.emit()
	else:
		get_tree().reload_current_scene()


func _actions() -> void:
	var keys := {"forward": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
		"use": [KEY_E], "turn": [KEY_R], "menu": [KEY_ESCAPE],
		"look_left": [], "look_right": [], "look_up": [], "look_down": []}
	if web:  # arrows look around, for when the browser will not hand over the mouse
		keys.merge({"forward": [KEY_W], "back": [KEY_S], "left": [KEY_A], "right": [KEY_D],
			"look_left": [KEY_LEFT], "look_right": [KEY_RIGHT], "look_up": [KEY_UP], "look_down": [KEY_DOWN]}, true)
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


## --- Day loop ---

func _process(delta: float) -> void:
	if web and player.enabled:
		var has_mouse := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		if _had_mouse and not has_mouse and not day_over:
			_pause_game()
		_had_mouse = has_mouse
	hud.set_prompt("[E]  " + player.target.prompt.call() if is_instance_valid(player.target) and player.enabled else "")
	if day_over or not opened:
		return
	elapsed += delta
	var was := minutes
	minutes = mini(9 * 60 + int(elapsed * 0.8), CLOSING)
	room.set_clock(minutes)
	if minutes != was:
		_show_clock()
		_list_jobs()
	if minutes >= CLOSING and was < CLOSING and Shop.day > 1:
		visitors.clear()
		hud.toast("Five o'clock. Nobody new will come in. Close up at the door whenever you are ready.", 8)
	for c in people:
		if c.job and not c.job.done and not c.playing:
			c.waited += delta
		if not c.walking and c.job and not c.job.done and not c.playing:
			c.face(player.position, delta)
		elif not c.walking and c in line:
			c.face(player.position if line[0] == c else AT_COUNTER, delta)
			if line[0] == c and c.greeted != c.purpose:
				c.greeted = c.purpose
				_greet(c)
	if visitors.is_empty():
		return
	next_in -= delta
	if people.all(func(c: Customer) -> bool: return c.info.purpose == "play"):  # nobody here needs you
		next_in = minf(next_in, 2.5)
	if next_in <= 0.0:
		for v in visitors:
			if _may_arrive(v):
				visitors.erase(v)
				_arrive(v)
				next_in = gap if v.purpose != "play" else minf(gap, 6.0)
				break


func _show_clock() -> void:
	hud.set_clock("Day %d   %d:%02d %s" % [Shop.day, (minutes / 60 - 1) % 12 + 1, minutes % 60, "AM" if minutes < 720 else "PM"])


func _may_arrive(v: Dictionary) -> bool:
	if v.has("after") and not flags.has(v.after + "_gone"):
		return false
	match v.purpose:
		"play": return _free_cabinet() >= 0
		"repair": return people.filter(func(p: Customer) -> bool: return p.info.purpose == "repair").size() < 4
	return people.size() < 7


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
	Interactable.make(c, Vector3(0.75, 1.95, 0.6), Vector3(0, 0.98, 0), _customer_prompt.bind(c), _serve.bind(c))
	Sfx.play("bell")
	if v.purpose == "play":
		await _play(c, v.rounds)
		if is_instance_valid(c):
			_send_home(c)
	elif v.purpose == "buy":
		var stop: Vector3 = SHELF_SPOTS.get(v.item, SHELF_SPOTS.battery)
		c.walk([DOOR, Vector3(-0.8, 0, 2.0), stop] as Array[Vector3])
		await c.arrived
		c.face(Vector3(4, 0, stop.z))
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


## A short speech bubble for whoever has just reached the front of the line.
func _greet(c: Customer) -> void:
	hud.clear_spoken(2.0)
	var lines := {
		"repair": ["Got a minute?", "Can you fix this?", "Hi! I need help."],
		"buy": ["Just this, please.", "I'll take it!", "How much for this?"],
		"collect": ["Is it ready?", "Moment of truth...", "Does it work now?"],
		"talk": ["We need to talk."],
	}
	if c.purpose in lines:
		c.speak(lines[c.purpose][rng.randi_range(0, lines[c.purpose].size() - 1)])


func _customer_prompt(c: Customer) -> String:
	if line.is_empty() or line[0] != c or c.walking:
		return ""
	match c.purpose:
		"repair": return "Talk to " + c.info.name
		"buy": return "Ring up " + c.info.name
		"collect": return "Hand it back and take $%d" % (c.job.quote - c.job.deposit)
		"talk": return "Talk to " + c.info.name
	return ""


func _send_home(c: Customer) -> void:
	line.erase(c)
	_shuffle_line()
	c.purpose = ""
	_leave_cabinet(c)
	c.walk([Vector3(-1.9, 0, 1.6), DOOR, OUTSIDE] as Array[Vector3])
	await c.arrived
	people.erase(c)
	flags[c.info.id + "_gone"] = true
	c.queue_free()
	_list_jobs()
	if _all_served():
		hud.toast("That was the last customer. Flip the sign on the door to close up.", 10)


## A customer's parting words, with their name so nobody else gets the blame.
func _quote(c: Customer, text: String) -> void:
	hud.toast("%s: %s" % [c.info.name.replace("\"", ""), text], 4.5, true)


func _serve(c: Customer) -> void:
	c.speak("")
	hud.clear_spoken()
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
			_quote(c, "\"Fine. Never liked this place.\" He hurries out, and something clatters on the pavement.")
		else:
			_quote(c, "\"No? I'll try somewhere else, then.\"" if result[1] == 0 else "\"I'll find someone cheaper.\"")
			if c.info.get("shady", false):
				Shop.notes.append("You turned away somebody else's handheld.")
		_send_home(c)
		return
	var job := RepairJob.new()
	job.customer = c
	job.kind = c.info.device
	job.title = c.info.device_name
	job.quote = result[1]
	job.device = device
	c.job = job
	if c.info.get("deposit", false):
		job.deposit = job.quote / 2
		Shop.earn(job.deposit, "repairs")
	jobs.append(job)
	job.completed.connect(_job_done.bind(job))
	_to_rack(job)
	Sfx.play("place")
	hud.toast("Deal! It is on the rack above your workbench." + ("  $%d paid up front." % job.deposit if job.deposit > 0 else ""))
	c.purpose = ""
	line.erase(c)
	_shuffle_line()
	_list_jobs()
	if _free_cabinet() >= 0 and rng.randf() < 0.8:
		await _play(c, 5)
		if not is_instance_valid(c) or job.done:
			return
	_sit(c)


func _sit(c: Customer) -> void:
	var taken := people.filter(func(p: Customer) -> bool: return p != c).map(func(p: Customer) -> int: return p.get_meta("seat", -1))
	for i in WAIT_SPOTS.size():
		if not i in taken:
			c.set_meta("seat", i)
			c.walk([Vector3(WAIT_SPOTS[i].x, 0, 1.6), WAIT_SPOTS[i]] as Array[Vector3])
			break


func _make_device(info: Dictionary) -> RepairDevice:
	match info.device:
		"stereo":
			var s := StereoDevice.new()
			s.setup(rng)
			return s
		"phone":
			var p := PhoneDevice.new()
			p.setup(Color("ff7fa3") if info.get("sticker", false) else Color("2fb8a6"), true, info.get("sticker", false))
			return p
		"pc", "pc_basic", "pc_gaming", "pc_up_gpu", "pc_up_ram", "pc_up_ssd":
			var d := PcDevice.new()
			var kind: String = info.device
			d.setup(kind in ["pc_basic", "pc_gaming"], kind == "pc_gaming", rng, kind.trim_prefix("pc_up_") if kind.begins_with("pc_up_") else "")
			return d
		"tv":
			var t := TvDevice.new()
			t.setup(rng)
			return t
		"console":
			var c := ConsoleDevice.new()
			c.setup(rng)
			return c
		"laptop":
			var l := LaptopDevice.new()
			l.setup(rng)
			return l
		"handheld":
			var h := HandheldDevice.new()
			h.setup([Color("f2554a"), Color("ffc22b"), Color("8a63e8")][rng.randi_range(0, 2)])
			return h
		"phone_battery":
			var pb := PhoneBatteryDevice.new()
			pb.setup(Color("2fb8a6"))
			return pb
		"phone_swap":
			var ps := PhoneSwapDevice.new()
			ps.setup()
			return ps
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
	_lean(d, Vector3(RACK_X[i], 1.53, -3.06))
	var spot := Interactable.make(self, Vector3(0.6, 0.42, 0.5), Vector3(RACK_X[i], 1.68, -3.0),
		func() -> String: return "Repair the " + job.title, Callable(self, "_start_job").bind(job), d)
	job.set_meta("spot", spot)


## Props a device up against the wall with its front showing, so you can tell what it is from across the room.
func _lean(d: RepairDevice, at: Vector3) -> void:
	d.scale = Vector3.ONE * 0.9
	d.rotation = Vector3(deg_to_rad(68), 0, 0)
	d.position = at
	var low := INF
	for m: MeshInstance3D in d.find_children("*", "MeshInstance3D", true, false):
		if not d.bench_only.is_ancestor_of(m):
			low = minf(low, (m.global_transform * m.get_aabb()).position.y)
	if low < INF:
		d.position.y += at.y - low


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
	d.rotation = Vector3(0, PI, 0)
	d.scale = Vector3.ONE * 0.9
	_leave_cabinet(job.customer)
	job.customer.purpose = "collect"
	job.customer.set_meta("seat", -1)
	_join_line(job.customer)
	hud.toast("%s is ready. %s is coming to the counter to collect it." % [job.title, job.customer.info.name])
	_list_jobs()


func _collect(c: Customer) -> void:
	var job := c.job
	Shop.earn(job.quote - job.deposit, "repairs")
	Shop.jobs_done += 1
	var rate := 0.2 if job.quality > 0.95 else (0.1 if job.quality > 0.7 else 0.0)
	if c.waited > 180.0 and not Shop.has("seats"):
		rate *= 0.5
	var tip := int(round(job.quote * rate)) + int(c.info.get("bonus", 0))
	if tip > 0:
		Shop.earn(tip, "tips")
	Sfx.play("cash")
	_quote(c, "\"%s\"   +$%d%s" % [c.info.thanks, job.quote - job.deposit, "  and a $%d tip" % tip if tip > 0 else ""])
	if c.info.id == "smith":
		flags.fixed_stolen = true
	if c.info.get("shady", false):
		flags.fixed_shady = true
	job.device.queue_free()
	jobs.erase(job)
	_list_jobs()
	_send_home(c)


func _priya_talk(c: Customer) -> void:
	_pause_for_panel()
	hud.show_message("Priya", "\"Hi. My phone was stolen this morning. It has a fox sticker with my name on it. The police say somebody had it repaired here... by you.\"\n\nYou hand over your work records. The officer with her hands you a $%d fine for handling stolen goods." % FINE, "Pay the fine")
	await hud.panel_closed
	Shop.charge(FINE, "fines")
	Shop.notes.append("You repaired a stolen phone, and its owner found out.")
	_send_home(c)


func _list_jobs() -> void:
	var t := "Jobs"
	for j in jobs:
		t += "\n%s for %s, $%d%s" % [j.title, j.customer.info.name, j.quote, "  (ready)" if j.done else ""]
	if jobs.is_empty():
		var finished := opened and (_all_served() or (minutes >= CLOSING and people.is_empty()))
		t = "All done for today\nClose up at the door" if finished else "No jobs waiting"
	hud.set_jobs(t)


## --- Selling and stock ---

func _sell(c: Customer) -> void:
	var id: String = c.info.item
	var price: int = Shop.prices[id]
	var count := mini(c.info.count, Shop.stock[id])
	if count == 0:
		_quote(c, "\"Sold out of %s? Never mind.\"" % Shop.ITEMS[id].name.to_lower())
	elif price > c.info.limit:
		_quote(c, "\"$%d each? No thanks.\"" % price)
	else:
		Shop.take(id, count)
		Shop.earn(price * count, "sales")
		Sfx.play("cash")
		hud.toast("%s buys %d x %s.   +$%d" % [c.info.name, count, Shop.ITEMS[id].name, price * count])
	_send_home(c)


func _use_computer() -> void:
	_pause_for_panel()
	hud.show_computer()


func _order(id: String, count := 1) -> void:
	if not Shop.spend(Shop.ITEMS[id].cost * count, "orders"):
		hud.toast("You cannot afford that.")
		return
	var what: String = Shop.ITEMS[id].name if count == 1 else "%d x %s" % [count, Shop.ITEMS[id].name]
	hud.toast("%s ordered." % what, 2)
	for i in count:
		parcels.append(id)
	await get_tree().create_timer(10.0).timeout
	if day_over:
		return
	for i in count:
		parcels.erase(id)
	Shop.give(id, count)
	hud.toast("The courier dropped off: %s." % what, 3)


func _end_day() -> void:
	day_over = true
	room.door_sign.text = "CLOSED"
	room.door_sign.modulate = Color("c9443c")
	for id in parcels:
		Shop.give(id)
	parcels.clear()
	for j in jobs:
		if j.done:
			Shop.earn(j.quote - j.deposit, "repairs")
			Shop.jobs_done += 1
		else:
			if j.deposit > 0:
				Shop.charge(j.deposit, "refunds")
			Shop.notes.append("%s went home unfixed." % j.title)
	if flags.has("fixed_shady"):
		Shop.charge(SHADY_FINE, "fines")
		Shop.notes.append("A detective called about a school's missing handheld. You had fixed it for the wrong person.")
	Shop.finish_day()
	_pause_for_panel()
	hud.show_summary()


## --- Arcade ---

func _free_cabinet() -> int:
	for i in 2:
		if Shop.has("arcade_%d" % (i + 1)) and cabinets[i] == null:
			return i
	return -1


## Walks to a free cabinet and pays for up to this many games. Stops early if called away.
func _play(c: Customer, rounds: int) -> void:
	var i := _free_cabinet()
	if i < 0:
		return
	cabinets[i] = c
	var at: Vector3 = ShopRoom.CABINETS[i]
	var path: Array[Vector3] = [Vector3(at.x + 0.75, 0, at.z)]
	if c.position.z > 3.3:
		path.push_front(DOOR)
	c.walk(path)
	await c.arrived
	if not is_instance_valid(c) or cabinets[i] != c:
		return
	c.playing = true
	c.rotation.y = -PI / 2
	for n in rounds:
		Shop.earn(PLAY_PRICE, "arcade")
		Sfx.play("coin")
		await get_tree().create_timer(8.0).timeout
		if not is_instance_valid(c) or cabinets[i] != c:
			return
	_leave_cabinet(c)


func _leave_cabinet(c: Customer) -> void:
	c.playing = false
	var i := cabinets.find(c)
	if i >= 0:
		cabinets[i] = null


## --- Upgrades, Sam and machines ---

func _upgraded(id: String) -> void:
	hud.toast("%s is yours." % Shop.UPGRADES[id].name)
	if id in ["helper", "screen_press"]:
		_hire(id)
	elif id.begins_with("arcade"):
		for i in 2:
			var g := Guests.player(rng)
			g.id = "%s_%d" % [id, i]
			visitors.insert(mini(i, visitors.size()), g)


func _hire(id: String) -> void:
	var w := Worker.new()
	var at := ShopRoom.PRESS
	if id == "helper":
		w.who = "Sam"
		w.seconds = 40.0
		w.quality = 0.8
		at = ShopRoom.SAM_DESK
		w.bench_spot = at + Vector3(0, 0.925, 0)
		var sam := Customer.new()
		sam.setup({"purpose": "", "name": "Sam", "model": "Worker_helper_f", "paint": {"8553bd": "2f8f7a", "633e8d": "236b5c"}})
		w.add_child(sam)
		sam.position = at + Vector3(0.72, 0, 0)
		sam.rotation.y = -PI / 2
		sam.worker = w
		at = sam.position + Vector3(0, 1.0, 0)
	else:
		w.who = "The screen press"
		w.kinds = ["phone"]
		w.seconds = 15.0
		w.quality = 1.0
		w.bench_spot = at + Vector3(0, 0.9, 0)
		at += Vector3(-0.1, 1.1, 0)
	add_child(w)
	workers.append(w)
	w.finished.connect(_worker_done)
	Interactable.make(w, Vector3(0.8, 1.7, 0.8), at, _worker_prompt.bind(w), _give_job.bind(w))


func _next_for(w: Worker) -> RepairJob:
	for j in jobs:
		if j in rack and w.can_do(j):
			return j
	return null


func _worker_prompt(w: Worker) -> String:
	if w.job:
		return "%s: %s, %d seconds left" % [w.who, w.job.title.to_lower(), ceili(w.left)]
	var j := _next_for(w)
	if j == null:
		return w.who + (" is free. Put a job on the rack first." if w.kinds.is_empty() else " is ready for a phone screen job.")
	return "Give %s the %s" % [w.who.replace("The ", "the "), j.title.to_lower()]


func _give_job(w: Worker) -> void:
	var j := _next_for(w)
	if w.job or j == null:
		return
	var missing := w.missing_part(j)
	if missing != "":
		hud.toast("%s needs a part you are out of: %s." % [w.who, missing.to_lower()])
		return
	_off_rack(j)
	j.device.position = w.bench_spot
	j.device.rotation = Vector3(0, PI / 2 if w.kinds.is_empty() else -PI / 2, 0)
	w.start(j)
	Sfx.play("place")
	_list_jobs()


func _worker_done(w: Worker, j: RepairJob) -> void:
	if day_over:
		return
	if not j.do_for_player(w.who, w.quality):
		hud.toast("%s ran out of parts for the %s. It is back on the rack." % [w.who, j.title.to_lower()])
		_to_rack(j)


## --- Switching between walking and panels ---

func _pause_for_panel() -> void:
	busy = true
	_had_mouse = false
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


func _input(event: InputEvent) -> void:
	if web and player.enabled and event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_mouse(false)


func _pause_game() -> void:
	_pause_for_panel()
	hud.show_pause()
	get_tree().paused = true


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("menu") or day_over:
		return
	if bench.job:
		bench.leave()
	elif not busy:
		_pause_game()
