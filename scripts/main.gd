extends Node3D
## Runs the day: opening up, who comes in, the queue at the counter, jobs, sales, closing time and the evening after it.

const DOOR := Vector3(-2.52, 0, 3.2)
const OUTSIDE := Vector3(-2.52, 0, 6.5)
const AT_COUNTER := Vector3(-0.6, 0, 0.42)
const SHELF_SPOTS := {
	"battery": Vector3(2.85, 0, 1.2), "cable": Vector3(2.85, 0, 0.8), "headphones": Vector3(2.85, 0, 1.6),
	"mouse": Vector3(2.8, 0, -0.5), "keyboard": Vector3(2.8, 0, -0.7), "gamepad": Vector3(2.8, 0, -0.6), "speakers": Vector3(2.8, 0, -0.6),
	"monitor": Vector3(2.9, 0, 2.6), "tv": Vector3(2.75, 0, -4.9), "game_pc": Vector3(2.75, 0, -2.6),
}
const WAIT_SPOTS: Array[Vector3] = [Vector3(0.6, 0, 2.75), Vector3(1.3, 0, 2.75), Vector3(2.0, 0, 2.75), Vector3(2.7, 0, 2.75)]
const MORE_SEATS: Array[Vector3] = [Vector3(4.4, 0, 2.75), Vector3(5.1, 0, 2.75), Vector3(5.8, 0, 2.75), Vector3(5.0, 0, -5.95), Vector3(5.8, 0, -5.95)]  ## in the bigger shops
const QUEUE: Array[Vector3] = [AT_COUNTER, Vector3(-1.35, 0, 0.75), Vector3(-2.1, 0, 1.0), Vector3(-2.15, 0, 1.9), Vector3(-1.5, 0, 2.35)]  ## spread out, so nobody hides behind the first
const RACK_X: Array[float] = [-1.62, -1.06, -0.5, 0.06, 0.62, 1.18]  ## one device each, so this is how many jobs you can hold
const BENCH := Vector3(-0.2, 0.906, -2.85)
const READY_X: Array[float] = [-2.72, -3.18, -3.64]
const AT_LOCKER := Vector3(1.2, 0, 0.55)
const FINE := 80
const SHADY_FINE := 90
const LOST_DISPUTE := 30  ## added to a fine for arguing when you had seen the name on it
const REWARD := 20  ## for handing in something stolen
const PLAY_PRICE := 3
const SNACK_PRICE := 2
const OPENING := 8 * 60
const CLOSING := 20 * 60
const LAST_HOUR := 19 * 60  ## when the player is told that closing time is near
const CLOCK := 1.2  ## game minutes in a second, so a full day is ten minutes long
const PATIENCE := 75.0  ## seconds a new customer waits to be served; twice that on day 1
const DUE_IN := 4 * 60  ## game minutes to finish a same-day repair, though never past closing time
const DUE_SOON := 45  ## how long before that the player is reminded
const RUSH := 1.15  ## same-day repairs cost this much more
const MISSED := 0.9  ## a same-day repair that is not done in time pays this share of the ordinary price, and no tip
const WALK_IN_GAP := 35.0  ## seconds between drop-ins once everyone expected has been

signal reload_wanted

## Set by the automated play-through so it never grabs the real mouse.
static var hands_off := false
static var walk_ins := true
static var moved_in := false  ## the shop moved last night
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
var rack: Array = []  ## one slot for each job the shop has room for, shown above both benches, so you can work at either
var ready_spots: Array = [null, null, null]  ## finished devices on the counter
var lockers: Array = [null, null, null, null]  ## finished jobs waiting behind the locker doors
var pickups: Array = []  ## people coming back for yesterday's devices: {job, at}
var treats := {"coffee": null, "vending": null}  ## who is using each machine
var coffees := 0  ## cups and doughnuts taken today
var flags := {}
var cabinets: Array = [null, null, null, null]  ## who is playing each arcade cabinet
var workers: Array[Worker] = []
var parcels: Array[String] = []  ## ordered, not delivered yet
var minutes := OPENING
var open := false  ## the sign says OPEN and the clock is running
var closed := false  ## after eight: the door is locked and the clock has stopped
var gap := 32.0
var next_in := 3.0
var elapsed := 0.0
var list_open := false  ## the job list shows every job, not only the totals
var _back_in := 4.0
var _second := 0.0
var busy := false
var serving: Customer  ## who the player is making a deal with right now
var _had_mouse := false
var day_over := false
var opened := false  ## false until the start screens are out of the way
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	_actions()
	rack.resize(Places.here().jobs)
	rng.randomize()
	var ask := not Shop.running and Shop.has_save() and Shop.load_game()  # so the title screen shows the saved shop
	add_child(room)
	add_child(player)
	player.position = Vector3(-0.6, 0.02, -1.35)
	player.rotation.y = PI
	bench.position = BENCH
	add_child(bench)
	add_child(hud)
	bench.said.connect(hud.bench_say)
	bench.closed.connect(_bench_closed)
	hud.test_pressed.connect(func() -> void:
		if bench.job:
			bench.job.device.test())
	hud.lens_pressed.connect(bench.magnify)
	hud.leave_pressed.connect(func() -> void: bench.leave())
	hud.ordered.connect(_order)
	hud.panel_closed.connect(_resume)
	hud.restart_pressed.connect(func() -> void:
		Shop.new_game()
		_reload())
	hud.next_day_pressed.connect(func() -> void:
		moved_in = Shop.moving_to >= 0
		Shop.next_day()
		_reload())
	Shop.upgraded.connect(_upgraded)
	Interactable.make(self, Vector3(0.55, 0.5, 0.5), Vector3(0.35, 1.18, -0.35),
		func() -> String: return "Check stock and prices", _use_computer, room.computer)
	Interactable.make(self, Vector3(0.45, 1.9, 2.55), Vector3(1.38 + (ModernRoom.PARTS_MOVE if Places.bigger() else 0.0), 1.05, -5.2),
		func() -> String: return "Order repair parts", _use_computer.bind("parts"))
	Interactable.make(self, Vector3(0.6, 0.5, 0.3), Vector3(-2.52, 1.6, 3.6),
		_sign_prompt, _use_sign, room.door_sign_node)
	Interactable.make(self, Vector3(0.6, 0.6, 0.6), room.day_book.position + Vector3(0, 0.2, 0.1),
		func() -> String: return "" if not closed or day_over else ("Finish day %d in the day book" % Shop.day if people.is_empty() else "See everyone off first"),
		_end_day, room.day_book)
	room.flip_sign(false, false)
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
	_bring_back()
	for u in ["helper", "helper_2", "screen_press"]:
		if Shop.has(u):
			_hire(u)
	visitors = Guests.for_day(Shop.day, rng)
	if not Shop.case.is_empty():  # the officer did not get here yesterday
		visitors.insert(1, Guests.officer())
	gap = 32.0 if Shop.day == 1 else clampf(480.0 / visitors.size(), 24.0, 45.0)
	_mouse(false)
	_list_jobs()
	if moved_in:
		moved_in = false
		hud.toast("Welcome to %s! Everything you own came along. Have a look round, then flip the sign when you are ready." % Places.here().name, 12)
	elif web:
		hud.toast("Click to look with the mouse, or use the arrow keys. Go to the door and press E to flip the sign to OPEN.", 10)
	elif Shop.day == 1:
		hud.toast("Good morning! Go to the door and press E to flip the sign to OPEN.", 8)
	else:
		hud.toast("Day %d. Rent is $%d tonight. Flip the sign on the door when you are ready." % [Shop.day, Shop.rent()], 8)


func _reload() -> void:
	if hands_off:
		reload_wanted.emit()
	else:
		get_tree().reload_current_scene()


func _actions() -> void:
	var keys := {"forward": [KEY_W, KEY_UP], "back": [KEY_S, KEY_DOWN], "left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
		"use": [KEY_E], "turn": [KEY_R], "list": [KEY_TAB], "lens": [KEY_F], "menu": [KEY_ESCAPE],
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
	_look_after(delta)
	if not open:
		return
	elapsed += delta
	var was := minutes
	minutes = mini(OPENING + int(elapsed * CLOCK), CLOSING)
	if minutes != was:
		room.set_clock(minutes)
		_show_clock()
		if was < LAST_HOUR and minutes >= LAST_HOUR and minutes < CLOSING:
			_warn_closing()
		if minutes < CLOSING:
			_check_due()
	if minutes >= CLOSING:
		_close_shop()
		return
	var quiet := people.all(func(c: Customer) -> bool: return c.info.purpose == "play" or c.purpose == "locker")  # nobody here needs you
	_back_in -= delta
	if _back_in <= 0.0:
		for p in pickups:
			if minutes >= p.at or (quiet and p.job.done):
				pickups.erase(p)
				_come_back(p.job)
				_back_in = 7.0
				return
	next_in -= delta
	if visitors.is_empty():
		if walk_ins and next_in <= 0.0 and minutes < CLOSING - 45:
			next_in = WALK_IN_GAP
			var v := Guests.walk_in(Shop.day, rng)
			v.id = "walk_in_%d" % minutes
			if _may_arrive(v):
				_arrive(v)
		return
	if quiet:
		next_in = minf(next_in, 2.5)
	if next_in <= 0.0:
		for v in visitors:
			if _may_arrive(v):
				visitors.erase(v)
				_arrive(v)
				next_in = gap if v.purpose != "play" else minf(gap, 6.0)
				if visitors.is_empty():
					next_in = WALK_IN_GAP
				break


## Everyone in the shop: who they look at, how long they have waited, and who has had enough.
func _look_after(delta: float) -> void:
	var talking := busy and bench.job == null
	for c: Customer in people.duplicate():
		if c.leaving:
			continue
		if c.job and not c.job.done and not c.playing:
			c.waited += delta
		if c.has_meta("officer") and not c.get_meta("officer").walking:
			c.get_meta("officer").face(player.position, delta)
		if not c.walking and c.job and not c.job.done and not c.playing and not c in treats.values():
			c.face(player.position, delta)
		elif not c.walking and c in line:
			c.face(player.position if line[0] == c else AT_COUNTER, delta)
			if line[0] == c and c.greeted != c.purpose:
				c.greeted = c.purpose
				_greet(c)
		if c.patience > 0.0 and not talking:
			var before := c.patience
			c.patience -= delta
			if c.patience <= 0.0:
				_give_up(c)
			elif before > 15.0 and c.patience <= 15.0:
				Sfx.play("bad")
				hud.toast("%s is about to leave!" % c.info.name, 3.0)
	_second -= delta
	if _second <= 0.0:
		_second = 0.5
		_restock()
		_list_jobs()


func _give_up(c: Customer) -> void:
	c.calm()
	Shop.lost += 1
	_quote(c, "\"I can't wait any longer. Goodbye.\"")
	_send_home(c)


## --- Opening and closing ---

func _sign_prompt() -> String:
	if not opened or closed or day_over:
		return ""
	if not open:
		return "Flip the sign to OPEN"
	return "Close early" if _all_served() else ""


func _use_sign() -> void:
	if not open:
		_open_shop()
	elif _all_served():
		elapsed = (CLOSING - OPENING) / CLOCK
		minutes = CLOSING
		room.set_clock(minutes)
		_show_clock()
		_close_shop()


func _open_shop() -> void:
	open = true
	room.flip_sign(true)
	Sfx.play("bell")
	hud.toast("You are open! Serve people before the bar over their head runs out." if Shop.day <= 2 else "Open for business.", 6 if Shop.day <= 2 else 3)
	_list_jobs()


## Eight o'clock: the door locks and the clock stops, but you can work for as long as you like.
func _close_shop() -> void:
	open = false
	closed = true
	visitors.clear()
	room.flip_sign(false)
	Sfx.play("bell")
	var unserved: Array[String] = []
	var missed := 0
	for c: Customer in people.duplicate():
		if c.leaving:
			continue
		if c.info.purpose == "play":
			_send_home(c)
		elif c.job and not c.job.done and not _in_hand(c.job):
			missed += 0 if c.job.due else 1
			_send_off(c, true)
		elif c.job == null and c.purpose in ["repair", "buy"] and c != serving:
			unserved.append(String(c.info.name).replace("\"", ""))
			_send_home(c)
	var text := "Eight o'clock. The door is locked and the clock has stopped.\nFinish any repairs you like, then use the day book by the back shelves."
	if not unserved.is_empty():
		text += "\n%s will come back another day." % (unserved[0] if unserved.size() == 1 else ", ".join(unserved.slice(0, -1)) + " and " + unserved[-1])
	if missed > 0:
		text += "\n%d %s promised for today will now pay less, with no tip." % [missed, "repair" if missed == 1 else "repairs"]
	hud.toast(text, 10)
	_list_jobs()


## When a same-day repair would have to be ready if it were taken in now, on the next quarter of an hour.
func _due_time() -> int:
	return mini(ceili((minutes + DUE_IN) / 15.0) * 15, CLOSING)


func _time(at: int) -> String:
	return "%d:%02d %s" % [(at / 60 - 1) % 12 + 1, at % 60, "AM" if at < 720 else "PM"]


## Same-day repairs whose time is nearly up, or has run out. Nobody walks out while theirs is being worked on.
func _check_due() -> void:
	for j: RepairJob in jobs.duplicate():
		if j.done or j.missed or not j.today or not _waiting(j.customer):
			continue
		if minutes >= j.due_at:
			if not _in_hand(j):
				Sfx.play("bad")
				_send_off(j.customer)
		elif minutes >= j.due_at - DUE_SOON and not j.warned:
			j.warned = true
			if j.due_at < CLOSING and not _in_hand(j):
				Sfx.play("bell")
				hud.toast("%s for %s is due at %s." % [j.title, j.info.name, _time(j.due_at)], 5)


func _warn_closing() -> void:
	var due := jobs.filter(func(j: RepairJob) -> bool: return not j.done and not j.missed and _waiting(j.customer)).size()
	Sfx.play("bell")
	hud.toast("Seven o'clock. The door locks at eight." + ("" if due == 0 else " %d %s still due today." % [due, "repair is" if due == 1 else "repairs are"]), 7)


## Somebody is working on it at this very moment, so its owner stays to see how it goes.
func _in_hand(job: RepairJob) -> bool:
	return job == bench.job or workers.any(func(w: Worker) -> bool: return w.job == job)


## Time is up for somebody whose device is not done. The first time they leave it until tomorrow, for less than
## the ordinary price and no tip. Anyone who already came back for it takes it home.
func _send_off(c: Customer, quiet := false) -> void:
	var job := c.job
	if job.due:
		if not quiet:
			_quote(c, "\"Still not done? I'll take it as it is.\"")
		Shop.notes.append("%s went home unfixed." % job.title)
		_drop_job(job)
	else:
		job.missed = true
		job.quote = roundi(job.base * MISSED)
		Shop.notes.append("%s was promised to %s by %s. It now pays $%d and no tip." % [job.title, job.info.name, _time(job.due_at), job.quote])
		if not quiet:
			_quote(c, "\"You said %s. I'll pay $%d tomorrow, and no tip.\"" % [_time(job.due_at), job.quote])
	_send_home(c)


func _drop_job(job: RepairJob) -> void:
	_off_rack(job)
	for w in workers:
		if w.job == job:
			w.job = null
	jobs.erase(job)
	if job.device:
		job.device.queue_free()


## Yesterday's devices, back where they were left.
func _bring_back() -> void:
	for d in Shop.overnight:
		var job := RepairJob.unpack(d)
		job.device = _make_device(job.info)
		jobs.append(job)
		job.completed.connect(_job_done.bind(job))
		if job.done:
			add_child(job.device)
			job.device.set_repaired()
			_show_ready(job)
		else:
			_to_rack(job)
		pickups.append({"job": job, "at": rng.randi_range(OPENING + 45, 16 * 60)})
	Shop.overnight = []


func _come_back(job: RepairJob) -> void:
	var c := _enter(job.info)
	c.new_here = false
	c.job = job
	job.customer = c
	if job in lockers:
		_open_up(c)
	elif job.done:
		c.purpose = "collect"
		_join_line(c)
	else:
		c.purpose = ""
		_quote(c, "\"Not ready yet? I'll wait here, then.\"")
		_wait_about(c)


func _show_clock() -> void:
	hud.set_clock("Day %d   %s" % [Shop.day, _time(minutes)])


func _may_arrive(v: Dictionary) -> bool:
	if v.has("after") and not flags.has(v.after + "_gone"):
		return false
	match v.purpose:
		"play": return _free_cabinet() >= 0
		"repair": return people.filter(func(p: Customer) -> bool: return p.info.purpose == "repair").size() < 4 + Shop.place
	return people.size() < 7 + 2 * Shop.place and line.size() < QUEUE.size()


func _all_served() -> bool:
	return visitors.is_empty() and people.is_empty() and pickups.is_empty() and not day_over


func _enter(info: Dictionary) -> Customer:
	var c := Customer.new()
	c.setup(info)
	c.position = OUTSIDE
	add_child(c)
	c.rotation.y = PI
	people.append(c)
	if info.has("officer"):
		c.uniform()
	c.new_here = info.purpose != "play"
	Interactable.make(c, Vector3(0.75, 1.95, 0.6), Vector3(0, 0.98, 0), _customer_prompt.bind(c), _serve.bind(c))
	return c


func _arrive(v: Dictionary) -> void:
	if v.id == "priya" and (flags.has("fixed_stolen") or _stolen_phone() != null):
		v.purpose = "talk"
	var c := _enter(v)
	if v.purpose in ["repair", "buy"]:
		c.hurry(PATIENCE * (2.0 if Shop.day == 1 else 1.0))
	if v.purpose == "play":
		await _play(c, v.rounds)
		if is_instance_valid(c) and not c.leaving:
			_send_home(c)
	elif v.purpose == "buy":
		var stop: Vector3 = SHELF_SPOTS.get(v.item, SHELF_SPOTS.battery)
		stop += Places.shift()
		c.walk(([DOOR, Vector3(-0.8, 0, 2.0)] as Array[Vector3]) + Places.way(Vector3(-0.8, 0, 2.0), stop))
		await c.arrived
		c.face(stop + Vector3.RIGHT)
		await get_tree().create_timer(2.5).timeout
		if is_instance_valid(c) and not c.leaving:
			_join_line(c)
	else:
		_join_line(c)
		if v.id == "priya" and v.purpose == "talk":
			_escort(c)


## The officer who comes in with Priya, and stands beside her at the counter.
func _escort(c: Customer) -> void:
	await get_tree().create_timer(1.2).timeout
	if not is_instance_valid(c) or c.leaving:
		return
	var officer := _enter(Guests.officer())
	officer.purpose = ""
	officer.new_here = false
	c.set_meta("officer", officer)
	officer.walk([DOOR, Vector3(-0.8, 0, 1.7), Vector3(0.15, 0, 0.5)] as Array[Vector3])


func _join_line(c: Customer) -> void:
	line.append(c)
	_shuffle_line()


## How somebody walks there from where they are: through the door, and round whatever is in the way.
func _route(c: Customer, to: Vector3) -> Array[Vector3]:
	if c.position.z > 3.3:
		return ([DOOR] as Array[Vector3]) + Places.way(DOOR, to)
	return Places.way(c.position, to)


func _shuffle_line() -> void:
	for i in line.size():
		var spot := QUEUE[mini(i, QUEUE.size() - 1)] + Vector3(-0.3, 0, 0.3) * maxi(0, i - QUEUE.size() + 1)
		var path := _route(line[i], spot)
		if line[i].position.z < 3.3 and line[i].position.x > 1.5 and path.size() == 1 and Shop.has("lockers"):  # round the lockers
			path.push_front(Vector3(1.9, 0, 1.35))
		if line[i].position.distance_to(spot) > 0.06:
			line[i].walk(path)


## A short speech bubble for whoever has just reached the front of the line.
func _greet(c: Customer) -> void:
	hud.clear_spoken(2.0)
	if c.purpose == "collect":  # their device comes to the front of the counter
		_clear_ready(c.job)
		c.job.device.visible = true
		c.job.device.scale = Vector3.ONE * 0.9
		c.job.device.position = Vector3(-0.6, 0.95, -0.35)
	var lines := {
		"repair": ["Got a minute?", "Can you fix this?", "Hi! I need help."],
		"buy": ["Just this, please.", "I'll take it!", "How much for this?"],
		"collect": ["Is it ready?", "Moment of truth...", "Does it work now?"],
		"talk": ["We need to talk."],
	}
	if c.new_here:
		c.new_here = false
		_ring(c)
	elif c.purpose == "collect" and in_workroom():
		hud.toast("%s is at the counter for the %s." % [c.info.name.replace("\"", ""), c.job.title.to_lower()], 4)
	if c.purpose in lines:
		c.speak(lines[c.purpose][rng.randi_range(0, lines[c.purpose].size() - 1)])


## New customers tap the bell on the counter, loud enough to hear in the workroom.
func _ring(c: Customer) -> void:
	if in_workroom():
		hud.toast("Ding ding! %s is at the counter." % c.info.name.replace("\"", ""), 4)
	await c.tap(ShopRoom.BELL)
	room.ring_bell()


func in_workroom() -> bool:
	return player.position.z < ShopRoom.WALL_Z


func _customer_prompt(c: Customer) -> String:
	if line.is_empty() or line[0] != c or c.walking:
		return ""
	match c.purpose:
		"repair": return "Talk to " + c.info.name
		"buy": return "Ring up " + c.info.name
		"collect": return "Hand it back for $%d" % c.job.quote
		"talk": return "Talk to " + c.info.name
	return ""


func _send_home(c: Customer) -> void:
	line.erase(c)
	_shuffle_line()
	c.purpose = ""
	c.leaving = true
	c.speak("")
	c.calm()
	c.hold("")
	_leave_cabinet(c)
	c.walk(Places.way(c.position, Vector3(-0.9, 0, 1.6)) + ([DOOR, OUTSIDE] as Array[Vector3]))
	await c.arrived
	people.erase(c)
	flags[c.info.id + "_gone"] = true
	c.queue_free()
	_list_jobs()
	if open and _all_served() and not flags.has("rush_over"):
		flags.rush_over = true
		hud.toast("The rush is over. You can close early at the door, or stay open for anyone who drops in.", 8)


## A customer's parting words, with their name so nobody else gets the blame.
func _quote(c: Customer, text: String) -> void:
	hud.toast("%s: %s" % [c.info.name.replace("\"", ""), text], 4.5, true)


func _serve(c: Customer) -> void:
	c.speak("")
	c.calm()
	hud.clear_spoken()
	match c.purpose:
		"repair": _take_in(c)
		"buy": _sell(c)
		"collect": _collect(c)
		"talk":
			if c.info.has("officer"):
				_officer_talk(c)
			else:
				_priya_talk(c)


## --- Jobs ---

func _take_in(c: Customer) -> void:
	var device := _make_device(c.info)
	device.position = Vector3(-0.6, 0.95, -0.35)
	device.rotation.y = PI
	add_child(device)
	_pause_for_panel()
	serving = c
	var due_at := _due_time()
	hud.show_intake(c.info, RUSH, MISSED, "" if _room_on_rack() else "Your rack is full, so finish something first.", closed, _time(due_at))
	var result: Array = await hud.intake_done
	serving = null
	_resume()
	if result[0] == "police":
		device.queue_free()
		Shop.earn(REWARD, "rewards")
		Shop.notes.append("You handed a stolen %s to the police, who thanked you with $%d." % ["phone" if c.info.id == "smith" else "handheld", REWARD])
		_quote(c, "\"The police? I just remembered I'm late for something.\" You hand it in.   +$%d reward" % REWARD)
		if c.info.id == "smith":
			flags.handed_in = true
			for v in visitors:
				if v.id == "priya":
					v.line = "The police gave me my phone back, and they say I have you to thank! The thief smashed the screen, though. Can you fix it?"
		_send_home(c)
		return
	if result[0] == "no":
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
	job.info = c.info
	job.base = result[1]
	job.quote = result[1] if result[0] == "tomorrow" else roundi(result[1] * RUSH)
	job.today = result[0] == "today"
	job.due_at = due_at
	job.device = device
	c.job = job
	jobs.append(job)
	job.completed.connect(_job_done.bind(job))
	_to_rack(job)
	Sfx.play("place")
	hud.toast(("Deal! It is on the rack above your workbench, and due by %s." % _time(due_at) if job.today else "Deal! It is on the rack, and %s will be back tomorrow." % c.info.name))
	c.purpose = ""
	line.erase(c)
	_shuffle_line()
	_list_jobs()
	if result[0] == "tomorrow":
		_send_home(c)
	elif closed:  # the clock struck eight while you were still talking
		_send_off(c)
	else:
		_wait_about(c)


## One slot for every unfinished job, wherever it is right now.
func _room_on_rack() -> bool:
	return jobs.filter(func(j: RepairJob) -> bool: return not j.done).size() < rack.size()


## Still here, with nothing to do until the repair is done. Untyped because they may have left and been freed.
func _waiting(c) -> bool:
	return is_instance_valid(c) and not c.leaving and c.purpose == "" and c.job and not c.job.done


## People waiting for a repair play the arcade, help themselves to coffee and buy snacks.
func _wait_about(c: Customer) -> void:
	if _free_cabinet() >= 0 and rng.randf() < 0.6:
		await _play(c, 4)
	var wants := ["coffee", "vending"]
	while _waiting(c):
		if not wants.is_empty():
			var t: String = wants.pop_at(rng.randi_range(0, wants.size() - 1))
			await _treat(c, t)
			if not _waiting(c):
				return
		_sit(c)
		await get_tree().create_timer(rng.randf_range(12.0, 20.0)).timeout
		if not _waiting(c):
			return
		c.hold("")
		if _free_cabinet() >= 0 and rng.randf() < 0.5:
			await _play(c, 3)
		elif wants.is_empty() and rng.randf() < 0.3:
			wants.append("coffee" if rng.randf() < 0.5 else "vending")


## Coffee and doughnuts are free and make the wait feel shorter. The vending machine earns money.
func _treat(c: Customer, what: String) -> void:
	if treats[what] != null:
		return
	treats[what] = c
	c.set_meta("seat", -1)
	var machine: Vector3 = ShopRoom.COFFEE if what == "coffee" else ShopRoom.VENDING
	var spot := machine + (Vector3(0.1, 0, -0.72) if what == "coffee" else Vector3(0.85, 0, 0))
	c.walk(_route(c, spot))
	await c.arrived
	if treats[what] != c or not _waiting(c):
		return
	c.face(machine)
	await get_tree().create_timer(1.6).timeout
	if not _waiting(c) or treats[what] != c:
		return
	if what == "vending":
		Shop.earn(SNACK_PRICE, "vending")
		Sfx.play("coin")
		c.hold("snack_%d" % rng.randi_range(0, 1))
	else:
		coffees += 1
		c.waited = maxf(0.0, c.waited - 60.0)
		c.hold("cup" if rng.randf() < 0.5 else "doughnut")
	await get_tree().create_timer(2.0).timeout
	if treats[what] == c:
		treats[what] = null


func _sit(c: Customer) -> void:
	var taken := people.filter(func(p: Customer) -> bool: return p != c).map(func(p: Customer) -> int: return p.get_meta("seat", -1))
	var spots := WAIT_SPOTS.duplicate()
	if Places.bigger():
		spots.append_array(MORE_SEATS)
	for i in spots.size():
		if not i in taken:
			c.set_meta("seat", i)
			c.walk(_route(c, Vector3(spots[i].x, 0, 1.9 if spots[i].z > 0 else -5.2)) + ([spots[i]] as Array[Vector3]))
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
		"cassette":
			var ca := CassetteDevice.new()
			ca.setup(rng)
			return ca
		"pad":
			var pa := PadDevice.new()
			pa.setup(rng, [Color("35a7ff"), Color("5ad08a"), Color("ff7fa3")][rng.randi_range(0, 2)])
			return pa
		"printer":
			var pr := PrinterDevice.new()
			pr.setup(rng)
			return pr
		"cabinet":
			var ar := CabinetDevice.new()
			ar.setup(rng)
			return ar
		"crt":
			var cr := CrtDevice.new()
			cr.setup(rng)
			return cr
		"watch":
			var wa := WatchDevice.new()
			wa.setup([Color("35a7ff"), Color("ff7fa3"), Color("5ad08a")][rng.randi_range(0, 2)])
			return wa
		"drone":
			var dr := DroneDevice.new()
			dr.setup(rng, [Color("f2554a"), Color("35a7ff"), Color("ff9a3d")][rng.randi_range(0, 2)])
			return dr
		"vacuum":
			var va := VacuumDevice.new()
			va.setup(rng, [Color("35a7ff"), Color("5ad08a"), Color("ff7fa3")][rng.randi_range(0, 2)])
			return va
		"camera":
			var cm := CameraDevice.new()
			cm.setup(rng)
			return cm
		"headphones":
			var hp := PhonesDevice.new()
			hp.setup(rng, [Color("8a63e8"), Color("ff7fa3"), Color("35c3b0")][rng.randi_range(0, 2)])
			return hp
		"record":
			var re := RecordDevice.new()
			re.setup(rng)
			return re
		"drive":
			var hd := DriveDevice.new()
			hd.setup(rng)
			return hd
		"cartridge":
			var gc := CartridgeDevice.new()
			gc.setup([Color("8d97a8"), Color("ffc22b"), Color("5ad08a")][rng.randi_range(0, 2)])
			return gc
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


## Where the device in this slot leans, in the shop or in the workroom.
static func rack_spot(i: int, back := false) -> Vector3:
	var at := Vector3(RACK_X[i], 1.53, -3.06) if i < 6 else Vector3(2.18 + 0.56 * (i % 3), 1.53 + 0.52 * (i / 9), -3.06)  # the second shelf of the bigger shops
	return at + (ShopRoom.BACK if back else Vector3.ZERO)


## Every job waits on the rack above the front bench and on the one in the workroom, so it can be done at either.
func _to_rack(job: RepairJob) -> void:
	var i := rack.find(null)
	rack[i] = job
	job.device.visible = true
	var d := job.device
	if d.get_parent():
		d.get_parent().remove_child(d)
	add_child(d)
	_lean(d, rack_spot(i))
	var twin := _twin(d)
	add_child(twin)
	twin.transform = d.transform.translated(ShopRoom.BACK)
	job.set_meta("twin", twin)
	for back in [false, true]:
		job.set_meta("spot_back" if back else "spot", Interactable.make(self, Vector3(0.52, 0.42, 0.5), rack_spot(i, back) + Vector3(0, 0.15, 0.06),
			func() -> String: return "Repair the %s for %s (%s)" % [job.title, job.info.name, _when(job)], Callable(self, "_start_job").bind(job, back), twin if back else d))


## The same device to look at, with nothing working inside.
func _twin(d: RepairDevice) -> Node3D:
	var twin := Node3D.new()
	for m: GeometryInstance3D in d.find_children("*", "GeometryInstance3D", true, false):
		if m.is_visible_in_tree() and not d.bench_only.is_ancestor_of(m):
			var copy: GeometryInstance3D = m.duplicate(0)
			for c in copy.get_children():
				copy.remove_child(c)
				c.free()
			copy.transform = d.global_transform.affine_inverse() * m.global_transform
			twin.add_child(copy)
	return twin


## Props a device up against the wall with its front showing, so you can tell what it is from across the room.
func _lean(d: RepairDevice, at: Vector3) -> void:
	d.scale = Vector3.ONE * 0.72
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
	for m in ["spot", "spot_back", "twin"]:
		job.get_meta(m).queue_free()


func _start_job(job: RepairJob, back := false) -> void:
	if busy:
		return
	_off_rack(job)
	_pause_for_panel()
	Shop.counting = job.used
	hud.show_bench(job.title)
	bench.position = BENCH + (ShopRoom.BACK if back else Vector3.ZERO)
	bench.start(job)


func _bench_closed(job: RepairJob, finished: bool) -> void:
	hud.hide_bench()
	player.camera.make_current()
	_resume()
	Shop.counting = null
	if not finished:
		_to_rack(job)
		if closed and is_instance_valid(job.customer) and _waiting(job.customer):
			_send_off(job.customer)


## Runs however the job was finished, so helpers and machines can plug in here later.
func _job_done(job: RepairJob) -> void:
	_off_rack(job)
	var d := job.device
	if d.get_parent():
		d.get_parent().remove_child(d)
	add_child(d)
	_show_ready(job)
	if is_instance_valid(job.customer) and not job.customer.leaving:
		var c := job.customer
		_leave_cabinet(c)
		c.hold("")
		c.purpose = "collect"
		c.set_meta("seat", -1)
		_join_line(c)
		hud.toast("%s is ready. %s is coming to the counter to collect it." % [job.title, c.info.name])
	else:
		hud.toast("%s is ready for when %s comes back." % [job.title, job.info.name])
	_list_jobs()


## Finished devices line up on the counter. Any that don't fit stay under it until their owner is here.
func _show_ready(job: RepairJob) -> void:
	if Shop.has("lockers") and lockers.has(null) and not (is_instance_valid(job.customer) and not job.customer.leaving):
		_to_locker(job)
		return
	var i := ready_spots.find(null)
	if i == 2 and Shop.has("pc_builds"):  # the display PC stands there
		i = -1
	job.device.visible = i >= 0
	job.device.rotation = Vector3(0, PI, 0)
	job.device.scale = Vector3.ONE * 0.72
	job.device.position = Vector3(READY_X[maxi(i, 0)], 0.95, -0.35)
	if i >= 0:
		ready_spots[i] = job


## Shuts a finished device in a free locker, made small enough to fit.
func _to_locker(job: RepairJob) -> void:
	var i := lockers.find(null)
	lockers[i] = job
	var d := job.device
	d.visible = true
	d.scale = Vector3.ONE
	d.rotation = Vector3(deg_to_rad(76), 0, 0)
	d.position = Vector3.ZERO
	var size := _bounds(d).size
	d.scale = Vector3.ONE * minf(0.72, minf(0.31 / size.x, minf(0.42 / size.y, 0.34 / size.z)))
	var b := _bounds(d)
	d.position = room.locker_shelf(i) - Vector3(b.get_center().x, b.position.y, b.get_center().z)


## The space a device fills in the room, without the parts that only show at the bench.
func _bounds(d: RepairDevice) -> AABB:
	var all := AABB()
	for m: MeshInstance3D in d.find_children("*", "MeshInstance3D", true, false):
		if not d.bench_only.is_ancestor_of(m):
			var b := m.global_transform * m.get_aabb()
			all = b if all.size == Vector3.ZERO else all.merge(b)
	return all


## An owner pays at the locker, takes their device and leaves. Nobody has to serve them.
func _open_up(c: Customer) -> void:
	var job := c.job
	var i := lockers.find(job)
	c.purpose = "locker"
	c.walk([DOOR, Vector3(0.9, 0, 1.6), AT_LOCKER + Vector3(-0.2 if i % 2 == 0 else 0.2, 0, 0)] as Array[Vector3])
	await c.arrived
	if not is_instance_valid(c) or c.leaving:
		return
	c.face(ShopRoom.LOCKERS)
	await get_tree().create_timer(0.4).timeout
	await c.tap_card(ShopRoom.LOCKERS + Vector3(0, 0.9, 0.24))
	Sfx.play("cash")
	room.open_locker(i, true)
	await get_tree().create_timer(0.7).timeout
	lockers[i] = null
	_settle(c, _tip(c))
	await c.put_card_away()
	room.open_locker(i, false)
	_send_home(c)


func _clear_ready(job: RepairJob) -> void:
	if job in lockers:
		lockers[lockers.find(job)] = null
	var i := ready_spots.find(job)
	if i >= 0:
		ready_spots[i] = null


## Every customer pays by card at the reader, when they get what they came for.
func _pay(c: Customer, amount: int) -> void:
	c.purpose = "paying"
	room.reader_shows("$%d" % amount)
	await c.tap_card(ShopRoom.READER + Vector3(0, 0.12, 0.02))
	Sfx.play("cash")
	room.reader_shows("PAID", true)
	get_tree().create_timer(1.2).timeout.connect(room.reader_shows.bind("FIG TREE"))


func _tip(c: Customer) -> int:
	var job := c.job
	if job.missed:
		return 0
	var rate := 0.2 if job.quality > 0.95 else (0.1 if job.quality > 0.7 else 0.0)
	if c.waited > 180.0 and not Shop.has("seats"):
		rate *= 0.5
	return int(round(job.quote * rate)) + int(c.info.get("bonus", 0))


func _collect(c: Customer) -> void:
	var tip := _tip(c)
	await _pay(c, c.job.quote + tip)
	_settle(c, tip)
	await c.put_card_away()
	_send_home(c)


## The money for a finished repair goes in the till, and the device goes home.
func _settle(c: Customer, tip: int) -> void:
	var job := c.job
	Shop.earn(job.quote, "repairs")
	Shop.jobs_done += 1
	if tip > 0:
		Shop.earn(tip, "tips")
	_quote(c, "\"%s\"   +$%d%s" % [c.info.thanks, job.quote, "  and a $%d tip" % tip if tip > 0 else ""])
	if c.info.id == "smith":
		flags.fixed_stolen = true
		flags.saw_sticker = c.info.get("looked", false)
	if c.info.get("shady", false):
		Shop.case = {"looked": c.info.get("looked", false)}
		if not closed:
			visitors.insert(mini(1, visitors.size()), Guests.officer())
	job.device.queue_free()
	jobs.erase(job)
	_list_jobs()


## Priya's phone, if "Mr. Smith" left it here overnight.
func _stolen_phone() -> RepairJob:
	for j in jobs:
		if j.info.get("id", "") == "smith":
			return j
	return null


func _priya_talk(c: Customer) -> void:
	_pause_for_panel()
	var left_here := _stolen_phone()
	var looked: bool = left_here.info.get("looked", false) if left_here else flags.get("saw_sticker", false)
	if left_here:
		_clear_ready(left_here)
		_drop_job(left_here)
	var text := "\"Hi. My phone was stolen this morning. It has a fox sticker with my name on it. That's it, behind your counter!\"\n\nShe takes her phone back. The officer with her wants to fine you $%d for taking in stolen goods." if left_here else "\"Hi. My phone was stolen this morning. It has a fox sticker with my name on it. The police say somebody had it repaired here... by you.\"\n\nYou hand over your work records. The officer with her wants to fine you $%d for handling stolen goods."
	await _fine("Priya", text % FINE, FINE, looked, "a fox sticker with her name", "You took in a stolen phone, and its owner found out.")
	_send_home(c)
	if c.has_meta("officer"):
		_send_home(c.get_meta("officer"))


func _officer_talk(c: Customer) -> void:
	_pause_for_panel()
	var looked: bool = Shop.case.get("looked", false)
	Shop.case = {}
	await _fine(c.info.name, "\"Good day. A handheld went missing from Fig Street School, and it was repaired here for a man in a dark hat. That is handling stolen goods, and the fine is $%d.\"" % SHADY_FINE, SHADY_FINE, looked, "the school's name", "An officer called about a school's missing handheld. You had fixed it for the wrong person.")
	_send_home(c)


## Pay it, or argue. Arguing only works for somebody who did not see whose it was, and only the first time in full.
func _fine(who: String, text: String, amount: int, looked: bool, mark: String, note: String) -> void:
	hud.show_fine(who, text, amount)
	var answer: Array = await hud.intake_done
	if answer[0] == "dispute":
		var reply: String
		if looked:
			amount += LOST_DISPUTE
			reply = "\"You looked it over and saw %s on it. You knew.\"\n\nThe dispute fails, and wasting the officer's time costs $%d more. You pay $%d." % [mark, LOST_DISPUTE, amount]
		elif not Shop.excused:
			amount = 0
			Shop.excused = true
			reply = "\"So you never looked it over? It had %s on it.\"\n\nThe officer believes you and drops the fine, this once. \"Look closer before you take a job. Next time that excuse is only worth half.\"" % mark
		else:
			amount /= 2
			reply = "\"You didn't look it over again? You were told.\"\n\nThe officer halves the fine. You pay $%d." % amount
		Sfx.play("bad" if looked else "good")
		hud.show_message("Dispute lost" if looked else ("Fine dropped" if amount == 0 else "Fine halved"), reply)
		await hud.panel_closed
	else:
		_resume()
	if amount > 0:
		Shop.charge(amount, "fines")
	Shop.notes.append(note + (" The officer let you off." if amount == 0 else ""))


func _list_jobs() -> void:
	var t := ""
	if opened and not open:
		t = "Closed for the day\nFinish up in the day book" if closed else "The shop is closed\nFlip the sign on the door to open"
	var hurried := people.filter(func(c: Customer) -> bool: return c.patience > 0.0)
	hurried.sort_custom(func(a: Customer, b: Customer) -> bool: return a.patience < b.patience)
	if not hurried.is_empty():
		t += "\n%s leaves in %ds%s" % [hurried[0].info.name, ceili(hurried[0].patience), "  (+%d waiting)" % (hurried.size() - 1) if hurried.size() > 1 else ""]
	if not jobs.is_empty():
		var left := jobs.filter(func(j: RepairJob) -> bool: return not j.done).size()
		t += "\nRack %d of %d%s" % [left, rack.size(), ",  %d ready" % (jobs.size() - left) if left < jobs.size() else ""]
		var next := jobs.filter(func(j: RepairJob) -> bool: return j.today and not j.done and not j.missed)
		next.sort_custom(func(a: RepairJob, b: RepairJob) -> bool: return a.due_at < b.due_at)
		if not next.is_empty() and open:
			t += "\nNext due: %s, %s" % [next[0].title, _time(next[0].due_at)]
		if not list_open:
			t += "\n[Tab] Show jobs"
		else:
			for j in jobs:
				t += "\n%s, %s, $%d (%s)" % [j.title, j.info.name, j.quote, _when(j)]
			t += "\n[Tab] Hide jobs"
	hud.set_jobs(t.strip_edges() if t != "" else "No jobs waiting")


func _when(j: RepairJob) -> String:
	if j.done:
		return "in a locker" if j in lockers else "ready"
	if j.missed:
		return "MISSED, %s" % ("due today" if j.due else "for tomorrow")
	if is_instance_valid(j.customer) and not j.customer.leaving:
		return "waiting, due by %s" % _time(j.due_at if j.today else CLOSING)
	return "due today" if j.due else "for tomorrow"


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
		await _pay(c, price * count)
		Shop.earn(price * count, "sales")
		hud.toast("%s buys %d x %s.   +$%d" % [c.info.name, count, Shop.ITEMS[id].name, price * count])
		await c.put_card_away()
	_send_home(c)


func _use_computer(tab := "shelf") -> void:
	_pause_for_panel()
	hud.show_computer(tab)


func _order(id: String, count := 1, quiet := false) -> void:
	if not Shop.spend(Shop.ITEMS[id].cost * count, "orders"):
		hud.toast("You cannot afford that.")
		return
	var what: String = Shop.ITEMS[id].name if count == 1 else "%d x %s" % [count, Shop.ITEMS[id].name]
	if not quiet:
		hud.toast("%s ordered for $%d." % [what, Shop.ITEMS[id].cost * count], 3)
	for i in count:
		parcels.append(id)
	await get_tree().create_timer(1.0 if Shop.has("express") else 10.0).timeout
	if day_over:
		return
	for i in count:
		parcels.erase(id)
	var counting = Shop.counting
	Shop.counting = null
	Shop.give(id, count)
	Shop.counting = counting
	if not quiet or not hud.toast_showing():
		hud.toast("The courier dropped off: %s." % what, 3)


## The parts wall orders whatever has dropped below the number set at the computer, as far as the till allows.
func _restock() -> void:
	if not Shop.has("parts_wall"):
		return
	var what: Array[String] = []
	var spent := 0
	for id: String in Shop.keep:
		var short: int = Shop.keep[id] - Shop.stock[id] - parcels.count(id)
		var count := mini(short, maxi(0, Shop.cash) / int(Shop.ITEMS[id].cost))
		if count > 0:
			_order(id, count, true)
			what.append(Shop.ITEMS[id].name if count == 1 else "%d x %s" % [count, Shop.ITEMS[id].name])
			spent += int(Shop.ITEMS[id].cost) * count
	if spent > 0:
		hud.add_toast("The parts wall ordered %s for $%d." % [", ".join(what), spent])


func _end_day() -> void:
	if not closed or day_over:
		return
	if not people.is_empty():
		hud.toast("Somebody is still in the shop. See everyone off first.")
		return
	for w in workers:  # Sam and the machine finish what they started
		if w.job:
			var j := w.job
			w.job = null
			if not j.do_for_player(w.who, w.quality):
				_to_rack(j)
	day_over = true
	for id in parcels:
		Shop.give(id)
	parcels.clear()
	for j in jobs:
		if not j.done:  # it starts from the beginning tomorrow, so nothing you fitted is lost
			for id in j.used:
				if j.used[id] > 0:
					Shop.give(id, j.used[id])
	Shop.overnight = jobs.map(func(j: RepairJob) -> Dictionary: return j.pack())
	Shop.finish_day()
	_pause_for_panel()
	hud.show_summary()


## --- Arcade ---

func _free_cabinet() -> int:
	for i in cabinets.size():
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
	c.walk(_route(c, Vector3(at.x + 0.75, 0, at.z)))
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
	for t in treats:
		if treats[t] == c:
			treats[t] = null
	var i := cabinets.find(c)
	if i >= 0:
		cabinets[i] = null


## --- Upgrades, Sam and machines ---

func _upgraded(id: String) -> void:
	hud.toast(Shop.UPGRADES[id].get("bought", "%s is yours." % Shop.UPGRADES[id].name))
	if id in ["helper", "helper_2", "screen_press"]:
		_hire(id)
	elif id == "lockers":  # whatever is waiting for an owner who isn't here moves straight in
		for j in jobs:
			if j.done and j in ready_spots and not (is_instance_valid(j.customer) and not j.customer.leaving) and lockers.has(null):
				_clear_ready(j)
				_to_locker(j)
	elif id.begins_with("arcade"):
		for i in 2:
			var g := Guests.player(rng)
			g.id = "%s_%d" % [id, i]
			visitors.insert(mini(i, visitors.size()), g)


func _hire(id: String) -> void:
	var w := Worker.new()
	var at := ShopRoom.press_spot()
	if id == "helper":
		w.who = "Sam"
		w.seconds = 40.0
		w.quality = 0.8
		w.turn = PI / 2
		at = ShopRoom.SAM_DESK
		w.bench_spot = at + Vector3(0, 0.925, 0)
		var sam := Customer.new()
		sam.setup({"purpose": "", "name": "Sam", "model": "Worker_helper_f", "paint": {"8553bd": "2f8f7a", "633e8d": "236b5c"}})
		w.add_child(sam)
		sam.position = at + Vector3(0.72, 0, 0)
		sam.rotation.y = -PI / 2
		sam.worker = w
		at = sam.position + Vector3(0, 1.0, 0)
	elif id == "helper_2":
		w.who = "Ray"
		w.seconds = 30.0
		w.quality = 0.95
		at = ShopRoom.RAY_DESK
		w.bench_spot = at + Vector3(0, 0.925, 0)
		w.turn = PI
		var ray := Customer.new()
		ray.setup({"purpose": "", "name": "Ray", "model": "Worker_handyman_m", "paint": {"b0383a": "2f8f7a"}})
		w.add_child(ray)
		ray.position = at + Vector3(0, 0, -0.72)
		ray.worker = w
		at = ray.position + Vector3(0, 1.0, 0)
	else:
		w.who = "The screen press"
		w.kinds = ["phone"]
		w.seconds = 15.0
		w.turn = PI / 2 if Places.bigger() else -PI / 2
		w.quality = 1.0
		w.bench_spot = at + Vector3(0, 0.9, 0)
		at += Vector3(0.1 if Places.bigger() else -0.1, 1.1, 0)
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
	j.device.rotation = Vector3(0, w.turn, 0)
	w.start(j)
	Sfx.play("place")
	_list_jobs()


func _worker_done(w: Worker, j: RepairJob) -> void:
	if day_over:
		return
	if not j.do_for_player(w.who, w.quality):
		hud.toast("%s ran out of parts for the %s. It is back on the rack." % [w.who, j.title.to_lower()])
		_to_rack(j)
		if closed and is_instance_valid(j.customer) and _waiting(j.customer):
			_send_off(j.customer)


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
	if event.is_action_pressed("list") and not busy:
		list_open = not list_open
		_list_jobs()
		return
	if not event.is_action_pressed("menu") or day_over:
		return
	if bench.job:
		bench.leave()
	elif not busy:
		_pause_game()
