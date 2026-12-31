class_name Guests
## Decides who visits on each day, mixed from the lists here with people made up by CustomerCreator.
## A few customers are written by hand, and some of them turn up on day 1.

const EASY := ["remote", "robot", "stereo", "laptop", "handheld"]  ## one of these is the first job of a new game
const ONLY_TODAY := 0.25  ## share of customers who will not leave their device overnight
const ONLY_TOMORROW := 0.25  ## share who cannot wait in the shop

static var _creator: CustomerCreator  ## makes up everyone who isn't written by hand

## Each device: name, clue, parts text, fair price, first day it can turn up, and what people say.
const REPAIRS := {
	"remote": {"name": "TV remote", "clue": "Two AA batteries, both long dead.", "parts": "2 AA batteries", "fair": [15, 25], "day": 2,
		"lines": ["The TV has been stuck on the fishing channel for nine days. I know so much about trout now.", "I sat on it, and now the TV only listens to the dog.",
			"It only works if I hold it above my head and stand on one leg. I'm tired.", "I've been getting up to change the channel. Like some kind of pioneer."]},
	"robot": {"name": "Toy robot", "clue": "Four AA batteries, and something green by one of the contacts.", "parts": "4 AA batteries", "fair": [22, 38], "day": 2,
		"lines": ["He used to dance. Now he just stares at me from the shelf.", "My daughter says he's sleeping. It has been a month.",
			"He said 'Danger' very quietly, and then he stopped.", "He was going to be my best man. The wedding is on Saturday."]},
	"stereo": {"name": "Vintage stereo", "clue": "The wires are in a tangle, and there is a faint burnt smell.", "parts": "maybe 1 glass fuse", "fair": [42, 68], "day": 2,
		"lines": ["My roommate 'improved' the wiring. My roommate is a poet.", "It hums. Not music. It just hums, like it knows something.",
			"It only plays the left half of every song. I miss the drummer.", "The neighbors sent a thank-you card when it broke. Please fix it."]},
	"phone": {"name": "Phone with a cracked screen", "clue": "Cracked right across, and it rattles a little.", "parts": "1 phone screen", "fair": [55, 85], "day": 2,
		"lines": ["I dropped it while filming a video on how not to drop your phone.", "It was fine until the goose. Please don't ask about the goose.",
			"It fell out of my pocket on a roller coaster. I heard it land. Twice.", "I was using it to hammer in a nail. In my defense, it nearly worked."]},
	"handheld": {"name": "Games handheld", "clue": "Something inside is cracked. You will need the soldering iron.", "parts": "none", "fair": [40, 60], "day": 2,
		"lines": ["I was one level from the end when it died. One level!", "I threw it. I regret it. I was losing.",
			"My sister says she didn't sit on it. My sister is lying.", "It went through the wash. It's very clean now, and very dead."]},
	"laptop": {"name": "Laptop", "clue": "Sticky, smells of orange soda, and there is a bag of loose keys.", "parts": "none", "fair": [38, 58], "day": 2,
		"lines": ["My cat fought the keyboard. The cat won. There was also soda.", "I can only type words without vowels. My boss thinks it's a cry for help.",
			"I sneezed. That's all I'm prepared to say about it.", "My toddler wanted to see what the letters taste like."]},
	"pc": {"name": "Desktop PC", "clue": "Two different things sound wrong with it. Expect dust.", "parts": "maybe 1 memory", "fair": [60, 95], "day": 2,
		"lines": ["It makes a noise like a tiny helicopter, and then it goes dark.", "My uncle said to hit it. So I hit it. Now I'm here.",
			"It turned itself off in the middle of my essay. My essay was about patience.", "I cleaned it with a leaf blower. It may have made things worse."]},
	"tv": {"name": "Television", "clue": "Something inside is bulging, and the picture leans like it is tired.", "parts": "2 capacitors", "fair": [48, 75], "day": 2,
		"lines": ["Everyone on it is purple and sideways. I've started to prefer it, but my wife hasn't.", "It went pop during the final. The FINAL.",
			"Everyone on the news is very tall and very thin. I don't think that's right.", "It smells like toast when it's on. We don't own a toaster."]},
	"console": {"name": "Games console", "clue": "It rattles with loose gears, and it smells of breakfast.", "parts": "1 picture port", "fair": [50, 78], "day": 2,
		"lines": ["It ate my disc. Then it ate something of my little brother's. He won't say what.", "It grinds. It did not used to grind.",
			"The tray opens when I walk past. Only for me. I don't like it.", "It plays the menu music and nothing else. I know every note."]},
	"cassette": {"name": "Cassette player", "clue": "Tape is hanging out of it like spaghetti, and something inside has snapped.", "parts": "1 drive belt", "fair": [35, 55], "day": 3,
		"lines": ["It ate my mixtape. My wife made me that mixtape. She must never know.", "It chewed the tape, and now my jazz sounds like a duck.",
			"I recorded my grandpa's fishing stories on that. All nine hours. Please.", "I tried to wind it back with a pencil. Then it took the pencil."]},
	"pad": {"name": "Games controller", "clue": "Nobody is touching it, and it is walking left.", "parts": "1 controller stick", "fair": [30, 48], "day": 3,
		"lines": ["My character walks into the sea. Every time. I'm not even holding it.", "It drifts left. So does my whole team, right off the cliff.",
			"My brother says I'm bad at the game. I say it's the stick. Please let it be the stick.", "I spent an hour thinking the game was haunted."]},
	"printer": {"name": "Printer", "clue": "There is a crumpled page in its teeth, and it is low on ink.", "parts": "1 or 2 ink cartridges", "fair": [48, 72], "day": 3,
		"lines": ["It says PAPER JAM. I took the paper out. It says PAPER JAM.", "It prints one page, screams, and stops. We have both had enough.",
			"I only ever print in black. It says it cannot do that without pink.", "It ate my homework. I need that in writing, but, well, you see the problem."]},
	"cabinet": {"name": "Tabletop arcade game", "clue": "Half of it is dead, and something is stuck in the coin slot.", "parts": "none", "fair": [45, 70], "day": 4,
		"lines": ["It has my high score on it. It must live.", "The spaceship only flies left. So does my patience.",
			"I put a coin in and it laughed at me. I didn't know it could do that.", "My nephew fed it a coin. I don't think it was that kind of coin."]},
	"crt": {"name": "Box television", "clue": "It weighs as much as a small cow. The picture rolls, and the colors have fallen out with each other.", "parts": "none", "fair": [42, 66], "day": 4,
		"lines": ["The picture keeps rolling. I've been nodding along for a week, and my neck hurts.", "Every person on it has a red ghost and a blue ghost. I only paid for one person.",
			"My grandson says to throw it out. I say to throw him out.", "It took three of us to carry it in here. Please say you can fix it."]},
	"watch": {"name": "Smartwatch", "clue": "The screen is lifting off, and the battery under it has puffed up like a pillow.", "parts": "1 watch battery", "fair": [38, 58], "day": 4,
		"lines": ["It told me to stand up. Then it swelled up. I think it's angry.", "It says I took nine steps last month. That can't be right. It was at least twelve.",
			"It's getting fatter. I'm the one who's supposed to be exercising.", "It buzzes, it's warm, and it's growing. Is it... alive?"]},
	"headphones": {"name": "Headphones", "clue": "One ear is silent. The wire has snapped somewhere inside that long, long cable.", "parts": "none", "fair": [28, 44], "day": 2,
		"lines": ["Only the left one works. I've been hearing half of every song for a month.", "If I hold the cable up, lean left and don't breathe, they work.",
			"My chair ate the cable. The chair is fine.", "I can hear the drums but not the singer. Honestly, it's an improvement."]},
	"cartridge": {"name": "Game cartridge", "clue": "The contacts are black with dirt, and the battery that keeps the saves is flat.", "parts": "1 save battery", "fair": [26, 42], "day": 2,
		"lines": ["I've blown on it. My brother has blown on it. We are out of breath.", "It forgets my save every time. I've rescued the same princess forty times.",
			"I found it in the attic. It smells like 1994.", "It starts if you hit it, whisper to it, and hit it again."]},
	"record": {"name": "Record player", "clue": "The needle is bent flat, the arm wobbles, and it plays at the wrong speed.", "parts": "1 record needle", "fair": [45, 70], "day": 3, "old": true,
		"lines": ["We danced to this at our wedding. Now it sounds like the band is falling down the stairs.", "My grandson asked me where the screen was. I nearly fainted.",
			"I've had it for fifty years. It's never complained before. I have, but it hasn't.", "It plays everything too fast. At my age I'd like things to slow down."]},
	"vacuum": {"name": "Robot vacuum", "clue": "The brush is wrapped in enough hair for a second dog.", "parts": "1 vacuum brush", "fair": [38, 60], "day": 3,
		"lines": ["We have three dogs. It has given up.", "It drove into the bathroom, screamed, and stopped. I know how it feels.",
			"It ate something of mine. I'm not sure what. I'm missing a sock.", "We named him Dusty. Please save Dusty."]},
	"drive": {"name": "Old hard drive", "clue": "It ticks like a clock. There is a photo on it that they really want back.", "parts": "none", "fair": [48, 74], "day": 4,
		"lines": ["There's one photo on there I can't lose. The rest is tax forms.", "It's been in a drawer for ten years. It ticks. Drives shouldn't tick.",
			"I meant to make a copy. Everybody means to make a copy.", "My whole holiday is on there. I don't remember it, so I need the photos."]},
	"camera": {"name": "Digital camera", "clue": "Something rattles in the lens, and every photo is a blur.", "parts": "1 camera lens", "fair": [55, 82], "day": 5,
		"lines": ["Every photo I take looks like it was taken by a potato.", "I dropped it off a bridge. A small bridge. Onto a rock.",
			"I was photographing a seagull. The seagull objected.", "It's meant to be a picture of my mother. It looks like weather."]},
	"drone": {"name": "Camera drone", "clue": "One propeller has snapped, and somebody has put the others back wrong.", "parts": "1 propeller", "fair": [52, 80], "day": 5,
		"lines": ["It flew into a tree. Then I threw a shoe at it. Now I need a drone and a shoe.", "It takes off, bows politely, and lands on its face.",
			"I put the propellers back myself. I was very confident.", "It chased my neighbor. That part was fine. Then it crashed."]},
}

## Customers who want something better, not something fixed.
const UPGRADES := [
	{"device": "pc_up_gpu", "device_name": "PC graphics upgrade", "clue": "Works fine. They want gaming graphics in place of the basic card.", "parts": "1 gaming graphics", "fair": [135, 175],
		"lines": ["It runs my game at one frame a second. I've counted. Put something fast in it.", "My game looks like a slideshow of somebody else's holiday."]},
	{"device": "pc_up_ram", "device_name": "PC memory upgrade", "clue": "Works fine. The memory is ancient.", "parts": "1 memory", "fair": [40, 60],
		"lines": ["I have forty browser tabs open and I will not be closing any of them.", "It forgets what it's doing halfway through. So do I, but I expect better from a computer."]},
	{"device": "pc_up_ssd", "device_name": "PC drive upgrade", "clue": "Works fine. The drive is slower than a snail with luggage.", "parts": "1 solid-state drive", "fair": [50, 75],
		"lines": ["I turn it on, make lunch, eat lunch, and then it's ready. I'd like less lunch.", "I've read two novels waiting for this thing to start. Good ones, but still."]},
	{"device": "phone_battery", "device_name": "Phone battery upgrade", "clue": "Works fine until about noon. It needs a bigger battery.", "parts": "1 big phone battery", "fair": [42, 62],
		"lines": ["It dies whenever my mother calls. I'd like to fix that. Mostly.", "I've planned my whole life around where the plugs are. I'd like my life back."]},
	{"device": "phone_swap", "device_name": "New phone upgrade", "clue": "They want a brand new phone, with everything moved over from the old one.", "parts": "1 new phone", "fair": [185, 235],
		"lines": ["I want a new phone with everything from the old one. Especially the photos of my dog.", "This phone is older than my marriage, and it gets worse reception. New one, please."]},
]

const SHADY := {"name": "Games handheld", "clue": "Scratched on the back: \"Property of Fig Street School\".", "parts": "none", "fair": [40, 60],
	"lines": ["Found this in my own house, where I live. Fix it fast and I'll make it worth your while.", "It's my nephew's. He's forty. Don't read the back.", "No questions, no receipt, and you never saw this hat."]}

## Dark hat, dark coat, nothing to see here.
const SHADY_PAINT := {"c9543f": "4a4652", "963f2f": "35323c", "5b5a3e": "2c2a35", "c9b36a": "8a8578", "a8925e": "2f2c38", "7d6a40": "26232e",
	"97814f": "24212b", "6b3f22": "3a3036", "8a8a58": "2a2733", "676742": "1e1c26", "808051": "25222d", "4a3526": "1f1c22", "5a4030": "1f1c22", "433024": "1a181d"}

const THANKS := ["You're a wizard!", "Good as new. Better, even.", "I'm telling everyone about this place.", "I could hug you. I won't, but I could.", "It works! I had already said goodbye to it.",
	"You have no idea how happy this makes me.", "It was dead! You all saw it! It was dead!", "I promise to never do that to it again.", "I'd shake your hand, but I'm holding it. It works!"]
const WANTS := {"battery": [4, 6], "cable": [1, 14], "headphones": [1, 38], "mouse": [1, 24], "keyboard": [1, 42], "gamepad": [1, 48], "speakers": [1, 54], "monitor": [1, 160], "tv": [1, 410], "game_pc": [1, 760]}


## Written by hand. Mr. Smith and Priya belong together.
static func regulars() -> Array:
	return [
		{"id": "edna", "purpose": "repair", "name": "Edna", "model": "Customer_grandma", "size": 0.92,
			"line": "My remote has stopped working. My stories start at four, and I refuse to stand up to change the channel.",
			"device": "remote", "device_name": "TV remote", "clue": "It rattles when you shake it. Two AA batteries, and they have been in there since the last century.",
			"parts": "2 AA batteries", "fair": [15, 25], "budget": 30, "thanks": "It clicks! You have saved my afternoon."},
		{"id": "theo", "purpose": "buy", "name": "Theo", "model": "Customer_hoodie", "paint": {"4f8a5b": "c9503f", "3b6744": "963c2f", "3d6b46": "a5402f", "42734c": "a8443a", "e0a030": "3a3f58", "a87824": "2d3247"},
			"item": "cable", "count": 1, "limit": 14},
		{"id": "gus", "purpose": "repair", "name": "Gus", "model": "Customer_angler", "paint": {"c9543f": "d08a3a", "963f2f": "9c662a"}, "size": 1.06,
			"line": "This stereo only plays polka, and only after midnight. My cousin rewired it to help. Now it plays nothing, and I miss the polka.",
			"device": "stereo", "device_name": "Vintage stereo", "clue": "Somebody has been inside with more confidence than skill. There is a faint burnt smell too.",
			"parts": "maybe 1 glass fuse", "fair": [40, 65], "budget": 75, "thanks": "Listen to that! Polka, in broad daylight!"},
		{"id": "smith", "purpose": "repair", "name": "\"Mr. Smith\"", "model": "Customer_angler", "paint": SHADY_PAINT,
			"line": "Smashed my phone. My own phone, which is mine. Quick and quiet, and I'll pay double. Don't turn it on.",
			"device": "phone", "device_name": "Phone with a smashed screen", "clue": "A fox sticker with a name on it: \"Priya\". The lock screen shows somebody who is definitely not Mr. Smith.",
			"parts": "1 phone screen", "fair": [55, 85], "budget": 150, "sticker": true, "stolen": true, "thanks": "Pleasure. You never saw me."},
		{"id": "mei", "purpose": "buy", "name": "Mei", "model": "Customer_sundress", "paint": {"e4734f": "4fb3a5", "b65c3f": "3a8a7f", "452d1b": "1d1626", "5a3420": "221a2c"},
			"item": "battery", "count": 4, "limit": 6},
		{"id": "oscar", "purpose": "repair", "name": "Oscar", "model": "Customer_student", "paint": {"f1c7a5": "8a5a3c", "d9b394": "7a4e33", "2f6f73": "d9a02e", "f1ece0": "f7e3a8"}, "size": 0.72,
			"line": "Sir Beeps-a-Lot fell asleep and won't wake up. I left him in the bath, but only for a bit. I have my birthday money!",
			"device": "robot", "device_name": "Toy robot, slightly damp", "clue": "Four AA batteries, and something green is growing by one of the contacts.",
			"parts": "4 AA batteries", "fair": [20, 35], "budget": 40, "thanks": "SIR BEEPS-A-LOT! He says thank you. He says it in beeps."},
		{"id": "priya", "after": "smith", "purpose": "repair", "name": "Priya", "model": "Customer_denim", "paint": {"7a4c34": "b57a52", "673721": "9a6442", "764932": "a86f4a", "4f7cab": "d9739a", "3d6085": "b0567a", "3b628c": "b0567a", "456f9c": "c4658a"},
			"line": "Someone stole my phone, then dropped it outside your shop when you sent them packing! The screen is wrecked, but I have it back. Can you fix it?",
			"device": "phone", "device_name": "Phone with a fox sticker", "clue": "The fox sticker says \"Priya\", and so does she. This one is genuine.",
			"parts": "1 phone screen", "fair": [55, 85], "budget": 95, "sticker": true, "bonus": 15, "thanks": "It's perfect. Here is something extra for being honest."},
	]


## Day 1 starts with an easy job that the last few new games did not start with. Everyone else is mixed.
static func _first_day(rng: RandomNumberGenerator) -> Array:
	var before := Shop.last_openers()
	var kinds := EASY.filter(func(k: String) -> bool: return not k in before)
	var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
	Shop.remember_opener(kind)
	_note(kind)
	var opener := _repair(kind, rng)
	opener.erase("only")
	var story: Array = []
	var known: Array = []
	for g in regulars():
		if g.id in ["smith", "priya"]:
			story.append(g)
		elif g.get("device", "") != kind:
			known.append(g)
	if rng.randf() < 0.5:
		story.clear()
	_shuffle(known, rng)
	var rest: Array = story + known.slice(0, rng.randi_range(0, 2))
	for g in rest:
		if g.has("device"):
			_note(g.device)
	var repairs := rest.filter(func(g: Dictionary) -> bool: return g.purpose == "repair").size()
	for i in 4 - repairs:
		rest.append(_repair(_deal(_kinds(2), rng), rng))
	for i in 2 - (rest.size() - 4):
		rest.append(_shopper(rng))
	_shuffle(rest, rng)
	return [opener] + rest


static func for_day(day: int, rng: RandomNumberGenerator) -> Array:
	var list := []
	_creator = CustomerCreator.new(rng, Shop.recent_guests)
	if day == 1:
		list = _first_day(rng)
	else:
		var first: Array = []
		# On a day when new kinds of repair start, two of them are sure to come.
		if day > 2:
			first = REPAIRS.keys().filter(func(k: String) -> bool: return REPAIRS[k].day == day)
			_shuffle(first, rng)
			first = first.slice(0, 2)
		for i in mini(3 + day / 2, 6) + 2 * Shop.place:
			if i < first.size():
				_note(first[i])
			list.append(_repair(first[i] if i < first.size() else _deal(_kinds(day), rng), rng))
		if Shop.has("pc_builds"):
			list.append(_build(rng))
		var better := UPGRADES.filter(func(u: Dictionary) -> bool: return day > 2 or u.device != "phone_swap")  # a new phone costs too much early on
		_shuffle(better, rng)
		for i in 1 + (1 if day >= 4 else 0):
			list.append(_upgrade(better[i], rng))
		if rng.randf() < 0.5:
			list.append(_shady(rng))
		for i in 2 + (1 if Shop.has("monitors") else 0) + Shop.place:
			list.append(_shopper(rng))
		_shuffle(list, rng)
	for u in ["arcade_1", "arcade_2", "arcade_3", "arcade_4"]:
		if Shop.has(u):
			for i in 2:
				list.insert(rng.randi_range(0, list.size()), player(rng))
	for i in list.size():
		if not list[i].has("id"):
			list[i].id = "guest_%d" % i
	return list


## What people may bring in by this day.
static func _kinds(day: int) -> Array:
	return REPAIRS.keys().filter(func(k: String) -> bool: return REPAIRS[k].day <= day)


## Picks a kind of repair that has not come in lately.
static func _deal(kinds: Array, rng: RandomNumberGenerator) -> String:
	var lately := Shop.recent_kinds.slice(-clampi(kinds.size() - 2, 0, 5))
	var fresh := kinds.filter(func(k: String) -> bool: return not k in lately)
	var kind: String = fresh[rng.randi_range(0, fresh.size() - 1)]
	_note(kind)
	return kind


static func _note(kind: String) -> void:
	Shop.recent_kinds.append(kind)
	if Shop.recent_kinds.size() > 8:
		Shop.recent_kinds.pop_front()


## Somebody who drops in once everyone expected that day has been.
static func walk_in(day: int, rng: RandomNumberGenerator) -> Dictionary:
	if rng.randf() < 0.5:
		return _shopper(rng)
	return _repair(_deal(_kinds(day) if day > 1 else ["remote", "robot", "stereo", "handheld"], rng), rng)


## Somebody who only came for the arcade.
static func player(rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(rng, {"kid": rng.randf() < 0.5})
	g.purpose = "play"
	g.rounds = rng.randi_range(3, 6)
	return g


static func _person(rng: RandomNumberGenerator, wish := {}) -> Dictionary:
	if not _creator:
		_creator = CustomerCreator.new(rng, Shop.recent_guests)
	return _creator.person(wish)


## A line nobody has said lately, or the one said longest ago.
static func _fresh(lines: Array, rng: RandomNumberGenerator) -> String:
	var unused := lines.filter(func(l: String) -> bool: return not l in Shop.recent_lines)
	var line: String
	if unused.is_empty():
		line = lines[0]
		for l: String in lines:
			if Shop.recent_lines.find(l) < Shop.recent_lines.find(line):
				line = l
		Shop.recent_lines.erase(line)
	else:
		line = unused[rng.randi_range(0, unused.size() - 1)]
	Shop.recent_lines.append(line)
	return line


static func _repair(kind: String, rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(rng, {"old": true} if REPAIRS[kind].get("old", false) else {})
	var r: Dictionary = REPAIRS[kind]
	g.merge({"purpose": "repair", "device": kind, "device_name": r.name, "clue": r.clue, "parts": r.parts, "fair": r.fair,
		"line": _fresh(r.lines, rng), "budget": int(r.fair[1] * rng.randf_range(0.95, 1.35)),
		"thanks": _fresh(THANKS, rng)})
	var roll := rng.randf()
	if roll < ONLY_TODAY + ONLY_TOMORROW:
		g.only = "today" if roll < ONLY_TODAY else "tomorrow"
	return g


static func _upgrade(what: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(rng)
	g.merge(what)
	g.merge({"purpose": "repair", "line": _fresh(what.lines, rng), "budget": int(what.fair[1] * rng.randf_range(1.0, 1.3)), "thanks": _fresh(THANKS, rng)})
	return g


static func _build(rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(rng)
	var games := rng.randf() < 0.5
	g.merge({"purpose": "repair", "device": "pc_gaming" if games else "pc_basic", "device_name": "Custom gaming PC" if games else "Custom home PC",
		"line": _fresh(["Build me a gaming PC. I want to see every single leaf on every single tree.", "I want a PC so fast that losing is definitely my own fault."] if games else ["I need a new PC for spreadsheets. Beautiful, beautiful spreadsheets.", "Something simple, please. Email, recipes and pictures of owls."], rng),
		"clue": "An empty case. It needs a processor, memory, a drive, a power supply and %s graphics." % ("GAMING" if games else "basic"),
		"parts": "about $%d" % (210 if games else 155), "fair": [320, 400] if games else [235, 300], "budget": int((400 if games else 300) * rng.randf_range(1.0, 1.2)),
		"thanks": "It lights up! I love it more than most of my relatives."})
	return g


static func _shady(rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(rng, {"shady": true, "paint": SHADY_PAINT})
	g.name = "\"Mr. Jones\""
	g.merge({"purpose": "repair", "shady": true, "stolen": true,
		"line": _fresh(SHADY.lines, rng), "device": "handheld", "device_name": SHADY.name, "clue": SHADY.clue, "parts": SHADY.parts, "fair": SHADY.fair,
		"budget": rng.randi_range(110, 140), "thanks": "We never met."})
	return g


## Calls about a stolen device that was repaired here.
static func officer() -> Dictionary:
	return {"id": "officer", "purpose": "talk", "name": "Officer Lane", "model": "Worker_cashier_m", "officer": true,
		"paint": {"e9b92c": "2c4a80", "b8432f": "1f3560", "c0392b": "2c4a80", "363c55": "1c2740", "2b2624": "14192a"}}


static func _shopper(rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(rng)
	var items := WANTS.keys().filter(func(i: String) -> bool: return Shop.available(Shop.ITEMS[i]))
	var item: String = items[rng.randi_range(0, items.size() - 1)]
	g.merge({"purpose": "buy", "item": item, "count": WANTS[item][0], "limit": int(WANTS[item][1] * rng.randf_range(0.85, 1.2))})
	return g


static func _shuffle(a: Array, rng: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t
