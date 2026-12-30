class_name Guests
## Decides who visits on each day. Day 1 is written by hand; later days are mixed from the lists here.

const PEOPLE := [
	["Bruno", "e8b796", "4fb3a5", "8a4a2a", "short"], ["Amara", "7a4a32", "f2c14e", "1d1626", "bun"],
	["Kenji", "f2cda6", "3f6fb0", "1d1626", "short"], ["Lola", "f0c3a0", "e2574c", "c9502e", "long"],
	["Dmitri", "f0cdb5", "5b6a86", "d9c08a", "cap"], ["Nadia", "b57a52", "8f62b5", "2a1c2e", "long"],
	["Pete", "e8b796", "d08a3a", "9b8f8a", "short"], ["Yuki", "f2cda6", "e87fa8", "3a2438", "long"],
	["Carlos", "a86f4c", "4d9a5b", "2a1c2e", "cap"], ["Ingrid", "f5d3bd", "3a7f9c", "e6cf8f", "bun"],
	["Tariq", "8a5a3c", "c9503f", "1d1626", "short"], ["Wren", "e5bfa5", "7ab87a", "8f62b5", "short"],
]

## Each device: name, clue, parts text, fair price, first day it can turn up, and what people say.
const REPAIRS := {
	"remote": {"name": "TV remote", "clue": "Two AA batteries, both long dead.", "parts": "2 AA batteries", "fair": [15, 25], "day": 2,
		"lines": ["The TV has been stuck on the fishing channel for nine days. I know so much about trout now.", "I sat on it, and now the TV only listens to the dog."]},
	"robot": {"name": "Toy robot", "clue": "Four AA batteries, and something green by one of the contacts.", "parts": "4 AA batteries", "fair": [22, 38], "day": 2,
		"lines": ["He used to dance. Now he just stares at me from the shelf.", "My daughter says he's sleeping. It has been a month."]},
	"stereo": {"name": "Vintage stereo", "clue": "The wires are in a tangle, and there is a faint burnt smell.", "parts": "maybe 1 glass fuse", "fair": [42, 68], "day": 2,
		"lines": ["My roommate 'improved' the wiring. My roommate is a poet.", "It hums. Not music. It just hums, like it knows something."]},
	"phone": {"name": "Phone with a cracked screen", "clue": "Cracked right across, and it rattles a little.", "parts": "1 phone screen", "fair": [55, 85], "day": 2,
		"lines": ["I dropped it while filming a video on how not to drop your phone.", "It was fine until the goose. Please don't ask about the goose."]},
	"handheld": {"name": "Games handheld", "clue": "Something inside is cracked. You will need the soldering iron.", "parts": "none", "fair": [40, 60], "day": 2,
		"lines": ["I was one level from the end when it died. One level!", "I threw it. I regret it. I was losing."]},
	"laptop": {"name": "Laptop", "clue": "Sticky, smells of orange soda, and there is a bag of loose keys.", "parts": "none", "fair": [38, 58], "day": 2,
		"lines": ["My cat fought the keyboard. The cat won. There was also soda.", "I can only type words without vowels. My boss thinks it's a cry for help."]},
	"pc": {"name": "Desktop PC", "clue": "Two different things sound wrong with it. Expect dust.", "parts": "maybe 1 memory", "fair": [60, 95], "day": 2,
		"lines": ["It makes a noise like a tiny helicopter, and then it goes dark.", "My uncle said to hit it. So I hit it. Now I'm here."]},
	"tv": {"name": "Television", "clue": "Something inside is bulging, and the picture leans like it is tired.", "parts": "2 capacitors", "fair": [48, 75], "day": 2,
		"lines": ["Everyone on it is purple and sideways. I've started to prefer it, but my wife hasn't.", "It went pop during the final. The FINAL."]},
	"console": {"name": "Games console", "clue": "It rattles with loose gears, and it smells of breakfast.", "parts": "1 picture port", "fair": [50, 78], "day": 2,
		"lines": ["It ate my disc. Then it ate something of my little brother's. He won't say what.", "It grinds. It did not used to grind."]},
}

## Customers who want something better, not something fixed.
const UPGRADES := [
	{"device": "pc_up_gpu", "device_name": "PC graphics upgrade", "clue": "Works fine. They want gaming graphics in place of the basic card.", "parts": "1 gaming graphics", "fair": [135, 175],
		"line": "It runs my game at one frame a second. I've counted. Put something fast in it."},
	{"device": "pc_up_ram", "device_name": "PC memory upgrade", "clue": "Works fine. The memory is ancient.", "parts": "1 memory", "fair": [40, 60],
		"line": "I have forty browser tabs open and I will not be closing any of them."},
	{"device": "pc_up_ssd", "device_name": "PC drive upgrade", "clue": "Works fine. The drive is slower than a snail with luggage.", "parts": "1 solid-state drive", "fair": [50, 75],
		"line": "I turn it on, make lunch, eat lunch, and then it's ready. I'd like less lunch."},
	{"device": "phone_battery", "device_name": "Phone battery upgrade", "clue": "Works fine until about noon. It needs a bigger battery.", "parts": "1 big phone battery", "fair": [42, 62],
		"line": "It dies whenever my mother calls. I'd like to fix that. Mostly."},
	{"device": "phone_swap", "device_name": "New phone upgrade", "clue": "They want a brand new phone, with everything moved over from the old one. Half the price is paid up front.", "parts": "1 new phone", "fair": [185, 235], "deposit": true,
		"line": "I want a new phone with everything from the old one. Especially the photos of my dog."},
]

const SHADY := {"name": "Games handheld", "clue": "Scratched on the back: \"Property of Fig Street School\".", "parts": "none", "fair": [40, 60],
	"line": "Found this in my own house, where I live. Fix it fast and I'll make it worth your while."}

const THANKS := ["You're a wizard!", "Good as new. Better, even.", "I'm telling everyone about this place.", "I could hug you. I won't, but I could.", "It works! I had already said goodbye to it."]
const WANTS := {"battery": [4, 6], "cable": [1, 14], "headphones": [1, 38], "mouse": [1, 24], "keyboard": [1, 42], "gamepad": [1, 48], "speakers": [1, 54], "monitor": [1, 160]}


static func first_day() -> Array:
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


static func for_day(day: int, rng: RandomNumberGenerator) -> Array:
	var list := []
	if day == 1:
		list = first_day()
	else:
		var faces := range(PEOPLE.size())
		_shuffle(faces, rng)
		var kinds := REPAIRS.keys()
		_shuffle(kinds, rng)
		# New things first on day 2, so the player meets them straight away.
		if day == 2:
			kinds = ["laptop", "pc", "console", "tv"]
		for i in mini(3 + day / 2, 6):
			list.append(_repair(kinds[i % kinds.size()], faces.pop_back(), rng))
		if Shop.has("pc_builds"):
			list.insert(1, _build(faces.pop_back(), rng))
		for i in 1 + (1 if day >= 4 else 0):
			list.insert(rng.randi_range(0, 2), _upgrade(UPGRADES[(day - 2 + i * 3 + rng.randi_range(0, 1)) % UPGRADES.size()], faces.pop_back(), rng))
		if day % 2 == 1:
			list.insert(rng.randi_range(1, list.size()), _shady(rng))
		for i in 2 + (1 if Shop.has("monitors") else 0):
			list.insert(rng.randi_range(0, list.size()), _shopper(faces.pop_back() if faces.size() > 0 else 0, rng))
	for u in ["arcade_1", "arcade_2"]:
		if Shop.has(u):
			for i in 2:
				list.insert(rng.randi_range(0, list.size()), player(rng))
	for i in list.size():
		if not list[i].has("id"):
			list[i].id = "guest_%d" % i
	return list


## Somebody who only came for the arcade.
static func player(rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(rng.randi_range(0, PEOPLE.size() - 1))
	g.purpose = "play"
	g.rounds = rng.randi_range(3, 6)
	g.size = rng.randf_range(0.72, 1.0)
	return g


static func _person(i: int) -> Dictionary:
	var p: Array = PEOPLE[i]
	return {"name": p[0], "skin": Color(p[1]), "top": Color(p[2]), "hair": Color(p[3]), "style": p[4]}


static func _repair(kind: String, who: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(who)
	var r: Dictionary = REPAIRS[kind]
	g.merge({"purpose": "repair", "device": kind, "device_name": r.name, "clue": r.clue, "parts": r.parts, "fair": r.fair,
		"line": r.lines[rng.randi_range(0, r.lines.size() - 1)], "budget": int(r.fair[1] * rng.randf_range(0.95, 1.35)),
		"thanks": THANKS[rng.randi_range(0, THANKS.size() - 1)]})
	return g


static func _upgrade(what: Dictionary, who: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(who)
	g.merge(what)
	g.merge({"purpose": "repair", "budget": int(what.fair[1] * rng.randf_range(1.0, 1.3)), "thanks": THANKS[rng.randi_range(0, THANKS.size() - 1)]})
	return g


static func _build(who: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(who)
	var games := rng.randf() < 0.5
	g.merge({"purpose": "repair", "device": "pc_gaming" if games else "pc_basic", "device_name": "Custom gaming PC" if games else "Custom home PC",
		"line": "Build me a gaming PC. I want to see every single leaf on every single tree." if games else "I need a new PC for spreadsheets. Beautiful, beautiful spreadsheets.",
		"clue": "An empty case. It needs a processor, memory, a drive, a power supply and %s graphics. Half the price is paid up front." % ("GAMING" if games else "basic"),
		"parts": "about $%d" % (210 if games else 155), "fair": [320, 400] if games else [235, 300], "budget": int((400 if games else 300) * rng.randf_range(1.0, 1.2)),
		"deposit": true, "thanks": "It lights up! I love it more than most of my relatives."})
	return g


static func _shady(rng: RandomNumberGenerator) -> Dictionary:
	return {"purpose": "repair", "shady": true, "name": "\"Mr. Jones\"", "skin": Color("e5bfa5"), "top": Color("4a3f3a"), "hair": Color("332a26"), "style": "hat", "legs": Color("26222f"),
		"line": SHADY.line, "device": "handheld", "device_name": SHADY.name, "clue": SHADY.clue, "parts": SHADY.parts, "fair": SHADY.fair,
		"budget": rng.randi_range(110, 140), "thanks": "We never met."}


static func _shopper(who: int, rng: RandomNumberGenerator) -> Dictionary:
	var g := _person(who)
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
