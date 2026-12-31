class_name CustomerCreator extends RefCounted
## Makes up a different person for every visit. The player never sees this; Guests asks it for people.
## A look is plain data: which model wears the clothes, which parts go on the head and chest, and the colours.
## The parts come from Blender: tools/blender/people_parts.py. The same dice and the same history always give the same people.

const REMEMBER := 60  ## how many past visitors to stay different from, about four days' worth

## Clothes, by the colour names in each model. The first colour of a list is the main one; the rest are its shadows.
## "k" is how big the head is on that model.
const OUTFITS := {
	"Customer_angler": {"kind": "m", "k": 1.0, "skin": ["d99c74"], "over": ["a8925e", "7d6a40", "97814f"], "top": ["c9543f", "963f2f"], "bottom": ["5b5a3e"], "shoe": ["5a4030", "433024", "2d2018"]},
	"Customer_dad": {"kind": "m", "k": 1.0, "skin": ["f1c7a5"], "top": ["e79aa8", "c96f80"], "bottom": ["b49a6c", "907b56"], "shoe": ["6f8fae"], "kid": true, "print": true},
	"Customer_denim": {"kind": "f", "k": 0.955, "skin": ["7a4c34"], "over": ["4f7cab", "3b628c", "456f9c", "3d6085"], "top": ["e8b02e", "ae8422"], "bottom": ["ece6da"], "shoe": ["8a4a2c", "673721", "452516"], "kid": true},
	"Customer_grandma": {"kind": "f", "k": 0.93, "skin": ["f1c7a5"], "over": ["9a7fb8", "6e5b84", "78638f"], "top": ["efe4d2", "b3ab9d"], "bottom": ["4f5b78", "3f4860"], "shoe": ["5a3a34", "2d1d1a"], "elder": true},
	"Customer_grandpa": {"kind": "m", "k": 0.97, "skin": ["e3ad86"], "over": ["7a3d3a", "572b29", "5f2f2d"], "top": ["dfe6ea", "a7acaf"], "bottom": ["6e6552"], "shoe": ["4a3022", "251811"], "elder": true},
	"Customer_hoodie": {"kind": "m", "k": 1.0, "skin": ["a8704a"], "top": ["4f8a5b", "42734c", "3b6744", "3d6b46"], "bottom": ["2c2f3a"], "shoe": ["c43c3c"], "kid": true, "hood": true},
	"Customer_office": {"kind": "m", "k": 1.0, "skin": ["6b4430"], "top": ["dfe8f0", "a7aeb4"], "accent": ["2f6f73"], "bottom": ["39404f"], "shoe": ["2b2220", "151110"], "bag": ["8a5a36", "6e482b", "603e25"]},
	"Customer_runner": {"kind": "f", "k": 0.955, "skin": ["c68a62"], "top": ["e8517a"], "bottom": ["2b3040"], "shoe": ["3fb8af"], "kid": true, "print": true},
	"Customer_student": {"kind": "f", "k": 0.955, "skin": ["f1c7a5"], "top": ["f1ece0", "bbb8ae"], "accent": ["2f6f73"], "bottom": ["3d4d72", "7488b4"], "shoe": ["d9663a", "a94f2d"], "bag": ["974728"], "kid": true},
	"Customer_sundress": {"kind": "f", "k": 0.955, "skin": ["e3ad86"], "top": ["e4734f", "b65c3f"], "accent": ["f3e3c4"], "shoe": ["8a5a36", "452d1b"], "kid": true},
	"Worker_cashier_m": {"kind": "m", "k": 1.0, "skin": ["8d5a3b"], "top": ["e9b92c", "f4f1ea", "1d1917"], "accent": ["b8432f"], "bottom": ["363c55"], "shoe": ["2b2624", "151312"], "kid": true, "plain": true, "print": true},
	"Worker_handyman_m": {"kind": "m", "k": 1.0, "skin": ["c68a62"], "over": ["3b5b8c", "2e466d"], "top": ["b0383a", "842a2b"], "shoe": ["7a5230", "5b3d24", "3d2918"]},
	"Worker_keeper_f": {"kind": "f", "k": 0.955, "skin": ["8d5a3b"], "over": ["2f6b52", "23503d", "f08a24", "d06a14", "1d1917"], "top": ["2f7f9f", "235f77"], "bottom": ["39405a"], "shoe": ["2d5377", "1b3147", "16293b"], "plain": true},
	"Worker_stocker_m": {"kind": "m", "k": 1.0, "skin": ["e3ad86"], "top": ["5d97c9", "457196", "48759c"], "bottom": ["474a50"], "shoe": ["6b5038", "503c2a", "35281c"]},
}

## Skin, lips, freckles.
const SKINS := [["f6d3b8", "c4756a", "d9a17c"], ["efc3a0", "bd6d60", "cf9468"], ["e3ad86", "b0604f", "bd8157"], ["d39a70", "a45a48", "a9734a"], ["c08457", "95503f", "95602f"],
	["a8704a", "8a4a3c", "7e4e2e"], ["8d5a3b", "7a4038", "68402a"], ["744831", "693833", "553221"], ["684330", "66363a", "4b2f20"], ["563729", "5b3033", "3f271c"]]
const EYES := ["4a2f1e", "5e3d22", "35241a", "7a5a2c", "5f7a3c", "3f7a5a", "4a7fa8", "6b8596", "6a4a2a"]
const HAIR := ["1c1716", "2a1f1b", "3b271b", "5c3a22", "7a4424", "8f3f22", "b85a26", "9a7443", "d0a55c", "e2cf9f"]
const HAIR_ODDS := [5, 5, 5, 4, 3, 2, 2, 2, 2, 1]
const GREY := ["8e8d8f", "b4b3b5", "d2d2d4", "6e6b6c"]
const DYED := ["2f8f95", "d0648c", "6f4aa0", "3a66b0", "4f9a4a", "c03a3a"]

## Top, jacket and one accent, picked to look good together.
const PALETTES := [["f2ede2", "2f6f73", "e0a030"], ["e8b23a", "3f5f8a", "c9503f"], ["c9503f", "2f3b55", "f2e3c4"], ["dfe8f0", "7a3d3a", "2f4f7f"], ["4fa39a", "e6d6b4", "e4734f"],
	["f0b8a8", "5a6f8f", "8a3f4f"], ["7f9f6a", "8a6a42", "f0e2b0"], ["8553bd", "39405a", "f0c040"], ["e4734f", "3f7f8f", "fbe8c8"], ["3f6fb0", "d9c39a", "f2ede2"],
	["f3d9e0", "9a4f78", "4f7f7a"], ["2f8f7a", "f0e4cc", "d9663a"], ["d9dde2", "4a4f5c", "c43c3c"], ["b0567a", "e8dcc8", "3f4f7f"], ["f4e08a", "5f8f6a", "3f5f8a"],
	["35618f", "b5562f", "f0d9a8"], ["a7c4d9", "3a4660", "d98f3a"], ["d98a3a", "4f5a3e", "f3ead6"], ["6f3f5f", "c9b38a", "e6a0a8"], ["efe6d8", "8a4a2c", "5f8f8a"],
	["5f7fd0", "f0d0b8", "f2f0ea"], ["a43f3f", "d8cdb8", "2f3f5f"], ["bfe0cf", "5f4f7f", "d96a6a"], ["40454f", "a8925e", "e05a4a"], ["e58fa0", "f3e9d8", "3f7f8f"], ["8fb0a0", "7f4f3f", "f2d06a"]]
const BOTTOMS := ["2c2f3a", "39404f", "3d4d72", "4a6488", "5b5a3e", "6e6552", "b49a6c", "8a4f3a", "6a6f78", "2f4a44", "d9d0bf", "5a4660"]
const SHOES := ["5a4030", "8a4a2c", "2b2220", "c43c3c", "3fb8af", "e8e4da", "39547f", "d98a3a", "6f6a78", "4f7f4a"]
const FRAMES := ["2a2a2e", "7a4a2c", "8a8f98", "c09a4a", "8a2f3f", "2f4f7f", "3f6f5f"]
const METAL := ["d9b04a", "cfd4da"]

const HEADS := ["plain", "square", "round", "heart", "broad", "beak", "soft", "aged"]
const KID_HEADS := ["plain", "round", "soft", "heart"]
const HAIR_ANY := ["buzz", "crop", "side_part", "quiff", "undercut", "pixie", "bob", "long_straight", "long_wavy", "ponytail", "top_knot", "low_bun", "afro", "short_curls", "long_curls", "locs", "cornrows", "mohawk", "shaggy"]
const HAIR_M := ["flat_top", "receding", "horseshoe", "bald", "crop", "side_part", "quiff", "short_curls"]
const HAIR_F := ["bob_fringe", "puffs", "braids", "bob", "long_wavy", "ponytail", "long_curls"]
const HATS := ["hat_beanie", "hat_pompom", "hat_cap", "hat_cap_back", "hat_bucket", "hat_sun", "hat_fedora", "hat_beret", "hat_headwrap"]
const BANDS := ["band_head", "band_hair", "phones_head"]
const GLASSES := ["round", "square", "big", "cat", "slim", "sun", "aviator"]
const BEARDS := ["stubble", "beard_short", "beard_full", "beard_long", "goatee", "chinstrap", "moustache", "moustache_big"]
const PRINTS := ["star", "heart", "dot", "hills"]  ## not "bolt": that is the shop's own logo
## Too big, or in the way, to share a head with a hair band or a hood.
const BIG_HAIR := ["afro", "top_knot", "mohawk", "puffs", "flat_top", "long_curls", "quiff"]
const LONG_HAIR := ["long_straight", "long_wavy", "long_curls", "locs", "braids", "ponytail"]

const NAMES := {
	"m": ["Bruno", "Kenji", "Dmitri", "Pete", "Carlos", "Tariq", "Mateo", "Owen", "Kwame", "Lars", "Rafael", "Hugo", "Idris", "Milo", "Viktor", "Arjun", "Felix", "Tomas", "Jamal", "Niko", "Emeka", "Stan", "Walter", "Hiro", "Luca", "Omar", "Desmond", "Patrick", "Ravi", "Anders", "Diego", "Bilal", "Gareth", "Minh", "Otis", "Pavel", "Samir", "Trevor", "Yusuf", "Zane", "Cedric", "Ivo", "Leroy", "Marek", "Nestor", "Rowan"],
	"f": ["Amara", "Lola", "Nadia", "Yuki", "Ingrid", "Bea", "Chidi", "Dalia", "Esme", "Farah", "Greta", "Hana", "Imani", "Joan", "Keiko", "Leila", "Maren", "Noor", "Odette", "Paloma", "Rosa", "Sunita", "Tess", "Uma", "Vera", "Willa", "Ximena", "Yara", "Zora", "Agnes", "Bronwyn", "Carmen", "Dorothy", "Elena", "Fiona", "Gwen", "Helga", "Isla", "Juno", "Kamala", "Lucia", "Mabel", "Nkechi", "Olga", "Pilar", "Saoirse"],
	"any": ["Wren", "Alex", "Robin", "Sasha", "Kit", "Jules", "Remy", "Ash", "Charlie", "Frankie", "Marlo", "Nico", "Quinn", "Riley", "Sage", "Toni", "Val", "Blake", "Devon", "Indy", "Jo", "Kai", "Lou", "Max"],
}

static var _library := {}
static var _paints := {}

var history: Array  ## one line per past visitor, newest last; Shop keeps it in the saved game
var _rng: RandomNumberGenerator
var _bags := {}


func _init(rng: RandomNumberGenerator, past: Array = []) -> void:
	_rng = rng
	history = past
	library()  # load the parts before the day starts, not when somebody walks in


## Somebody new: {"name", "size", "look"}. Wishes: "kid" for a child, "old" for somebody with gray hair, "shady" with "paint" for a dark hat and coat.
func person(wish := {}) -> Dictionary:
	var best := {}
	var least := INF
	for i in 40:
		var p := _dream_up(wish)
		var worst := 0.0
		for old: String in history:
			worst = maxf(worst, likeness(p.look.traits, old, wish.has("shady")))
		if worst < least:
			least = worst
			best = p
		if worst < 0.5:
			break
	best.name = _name(OUTFITS[best.look.model].kind)
	history.append(best.look.traits + "|" + best.name)
	while history.size() > REMEMBER:
		history.pop_front()
	return best


## How alike two people look, from 0 to 1. Clothes and hair count most, because they are what you notice first.
static func likeness(a: String, b: String, same_clothes := false) -> float:
	var x := a.split("|")
	var y := b.split("|")
	var weights := [0.0 if same_clothes else 2.0, 0.0 if same_clothes else 2.0, 2.0, 1.0, 1.5, 1.0, 1.0, 1.0, 0.5]
	var total := 0.0
	var same := 0.0
	for i in weights.size():
		total += weights[i]
		if x[i] == y[i]:
			same += weights[i] * (0.5 if x[i] == "none" else 1.0)
	return same / total


func _dream_up(wish: Dictionary) -> Dictionary:
	var kid: bool = wish.get("kid", false)
	var shady: bool = wish.get("shady", false)
	var model: String = "Customer_angler" if shady else _deal("outfits", OUTFITS.keys().filter(func(m: String) -> bool: return OUTFITS[m].get("kid", false)) if kid else OUTFITS.keys(), kid)
	var o: Dictionary = OUTFITS[model]
	var old: bool = wish.get("old", false)
	var elder: bool = old or (not kid and (o.get("elder", false) or _rng.randf() < 0.1))
	var tone := _rng.randi_range(0, SKINS.size() - 1)
	var skin: Array = SKINS[tone]
	var head: String = _pick(KID_HEADS) if kid else ("aged" if old or (elder and _rng.randf() < 0.65) else _pick(HEADS.slice(0, 7)))
	var hair_colour: String = _pick(GREY) if old or (elder and _rng.randf() < 0.85) else (_pick(DYED) if not shady and _rng.randf() < 0.07 else HAIR[_rng.rand_weighted(HAIR_ODDS if tone < 5 else HAIR_ODDS.slice(0, 5))])
	var palette: Array = _deal("palettes", PALETTES)

	# Clothes.
	var paint := {}
	_tint(paint, o.skin, skin[0])
	if shady:
		paint.merge(wish.paint)
	else:
		_tint(paint, o.get("over", []), palette[1])
		_tint(paint, o.top, palette[0])
		_tint(paint, o.get("accent", []), palette[2])
		_tint(paint, o.get("bottom", []), _apart(BOTTOMS, palette[1] if o.has("over") else palette[0]))
		_tint(paint, o.shoe, _pick(SHOES))
		_tint(paint, o.get("bag", []), _pick(["8a5a36", "3f4f6f", "5f3a3a", "4f6a4a"]))
		if o.get("plain", false):  # no name badge or shop logo: those colours follow the cloth they sit on
			var cloth: Array = o.over if o.has("over") else o.top
			for id: String in cloth.filter(func(c: String) -> bool: return c in ["f4f1ea", "1d1917", "f08a24", "d06a14"]):
				paint[id] = paint[cloth[0]]

	# Hair, and what goes on top of it.
	var styles: Array = HAIR_ANY + (HAIR_F if o.kind == "f" else HAIR_M.filter(func(h: String) -> bool: return not kid or not h in ["receding", "horseshoe", "bald"]))
	if o.get("hood", false):
		styles = styles.filter(func(h: String) -> bool: return not h in LONG_HAIR)
	var hair: String = _deal("hair_" + o.kind + str(kid) + str(o.get("hood", false)), styles)
	var hat := "none"
	if shady:
		hat = "hat_bucket"
	elif _rng.randf() < 0.32:
		hat = _deal("hats", HATS)
	elif _rng.randf() < 0.16 and not hair in BIG_HAIR and not hair in ["bald", "horseshoe"]:
		hat = _pick(BANDS)
	var on_head: Array[String] = []
	var beard := "none"
	if o.kind == "m" and not kid and _rng.randf() < 0.55:
		beard = _pick(BEARDS)
	on_head.append("head_" + head + ("_stubble" if beard == "stubble" else ""))
	if not beard in ["none", "stubble"]:
		on_head.append(beard + "_" + head)
	if hair != "bald":
		on_head.append("hair_" + hair + ("_hat" if hat.begins_with("hat_") else ""))
	if hat != "none":
		on_head.append(hat)
	if _rng.randf() < 0.14:
		on_head.append("freckles_" + head)
	var glasses := "none"
	if _rng.randf() < (0.55 if elder else 0.3):
		glasses = _pick(GLASSES if not kid else GLASSES.slice(0, 5))
		on_head.append("glasses_" + glasses)
	if not kid and hat != "phones_head" and _rng.randf() < (0.4 if o.kind == "f" else 0.08):
		on_head.append(_pick(["earrings", "hoops"]))

	# Something extra to wear.
	var on_chest: Array[String] = []
	var short: String = model.trim_prefix("Customer_").trim_prefix("Worker_")
	var extra := "none"
	if not shady:
		var choices: Array[String] = []
		if not beard in ["beard_long", "beard_full"] and not o.get("hood", false):
			choices.append("scarf")
		if hat != "phones_head" and not beard in ["beard_long", "beard_full"] and not hair in LONG_HAIR and not o.get("hood", false):
			choices.append("phones")
		if not o.has("bag") and short != "keeper_f" and not hair in LONG_HAIR and not o.get("hood", false):
			choices.append("backpack")
		if o.get("print", false):
			choices.append_array(["print", "print", "print"])
		if not choices.is_empty() and _rng.randf() < (0.75 if o.get("print", false) else 0.35):
			extra = _pick(choices)
			on_chest.append(("print_" + _pick(PRINTS) if extra == "print" else extra) + "_" + short)

	var hat_colour: String = "3a3842" if shady else _apart([palette[2], palette[1], "39547f", "a8925e", "8a3f3a", "4f7f6a", "d9a441", "6f6a78", "d8cdb8"], hair_colour, 0.25)
	if hat == "hat_sun":
		hat_colour = _pick(["ead39a", "dcc48a", "f0e6cc"])
	var extra_colour: String = _apart([palette[2], palette[1], "c43c3c", "3f5f8a", "e0b040"], palette[1] if o.has("over") else palette[0])
	var parts := {"d9a27c": skin[0], "b98863": _mix(skin[0], hair_colour, 0.28), "b8605c": skin[1], "b97a55": skin[2], "6b4a2f": _pick(EYES if tone < 5 else EYES.slice(0, 4)),
		"4a3222": hair_colour, "3b281b": _shade(hair_colour, 0.88), "c94f3f": hat_colour, "9a3c30": _shade(hat_colour, 0.76),
		"f0ece2": _apart([palette[2], "f0ece2"], hat_colour if hat != "none" else palette[0]), "2a2a2e": _pick(FRAMES), "3f7f8f": extra_colour, "2f6270": _shade(extra_colour, 0.76)}
	if shady:
		parts["f0ece2"] = "24232a"
	var look := {"model": model, "paint": paint, "k": o.k, "head": on_head, "chest": on_chest, "parts": parts,
		"build": snappedf(_rng.randf_range(0.96, 1.06) if kid else _rng.randf_range(0.94, 1.12), 0.01),
		"traits": "|".join([model, palette[0], hair, hair_colour, hat, skin[0], head, beard, glasses])}
	return {"size": snappedf(_rng.randf_range(0.72, 0.83) if kid else _rng.randf_range(0.92, 0.98) if elder else _rng.randf_range(0.93, 1.06), 0.01), "look": look}


func _name(kind: String) -> String:
	var used := history.map(func(h: String) -> String: return h.get_slice("|", 9))
	var pool: Array = (NAMES[kind] + NAMES.any).filter(func(n: String) -> bool: return not n in used)
	return _pick(pool)


## Works through a shuffled list before anything in it can come up again.
func _deal(bag: String, from: Array, kid := false) -> Variant:
	var id := bag + str(kid)
	if _bags.get(id, []).is_empty():
		var all := from.duplicate()
		for i in range(all.size() - 1, 0, -1):
			var j := _rng.randi_range(0, i)
			var t = all[i]
			all[i] = all[j]
			all[j] = t
		_bags[id] = all
	return _bags[id].pop_back()


func _pick(from: Array) -> Variant:
	return from[_rng.randi_range(0, from.size() - 1)]


## A colour from the list that stands out against another one.
func _apart(from: Array, other: String, by := 0.42) -> String:
	var a := Color(other)
	var good := from.filter(func(c: String) -> bool:
		var b := Color(c)
		return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > by)
	return _pick(good if not good.is_empty() else from)


static func _tint(paint: Dictionary, ids: Array, colour: String) -> void:
	for id: String in ids:
		paint[id] = _shade(colour, clampf(Color(id).get_luminance() / Color(ids[0]).get_luminance(), 0.45, 1.15))


static func _shade(colour: String, by: float) -> String:
	var c := Color(colour) * by
	return Color(minf(c.r, 1.0), minf(c.g, 1.0), minf(c.b, 1.0)).to_html(false)


static func _mix(a: String, b: String, by: float) -> String:
	return Color(a).lerp(Color(b), by).to_html(false)


## --- Building the person ---

## All the meshes in parts.glb by name.
static func library() -> Dictionary:
	if _library.is_empty():
		var all: Node3D = load("res://assets/people/parts.glb").instantiate()
		for m: MeshInstance3D in all.find_children("*", "MeshInstance3D", true, false):
			_library[String(m.name)] = m.mesh
		all.free()
	return _library


## Swaps the model's own head for the one in the look and adds the rest.
static func dress(model: Node3D, look: Dictionary) -> void:
	model.find_child("person_head", true, false).free()
	model.scale *= Vector3(look.build, 1.0, look.build)
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	for bone in ["head", "chest"]:
		if look[bone].is_empty():
			continue
		var hook := BoneAttachment3D.new()
		hook.bone_name = bone
		skeleton.add_child(hook)
		for id: String in look[bone]:
			var mi := MeshInstance3D.new()
			mi.mesh = library()[id]
			if bone == "head":
				# A wide body keeps an ordinary head.
				var w: float = look.k * lerpf(1.0, 1.0 / look.build, 0.75)
				mi.scale = Vector3(w, look.k, w)
			hook.add_child(mi)
			repaint(mi, look.parts)
	repaint(model.find_child("person_body", true, false), look.paint)


## Every material is named after its colour, so a shirt or a hat can be found and changed.
static func repaint(mi: MeshInstance3D, paint: Dictionary) -> void:
	for i in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(i) as BaseMaterial3D
		var id := m.resource_name.trim_prefix("c")
		var colour: String = paint.get(id, id)
		if not _paints.has(colour):
			var copy := m.duplicate() as BaseMaterial3D
			copy.albedo_color = Color(colour)
			copy.roughness = 0.8
			copy.rim_enabled = true
			copy.rim = 0.25
			copy.rim_tint = 0.6
			_paints[colour] = copy
		mi.set_surface_override_material(i, _paints[colour])
