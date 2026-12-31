extends Node
## Autoload "Shop": money, stock, prices, upgrades, the day's figures and the saved game.

signal changed
signal upgraded(id: String)

## Everything the shop can hold. "sell" is the starting shelf price; 0 means repair part only.
## Repairs only ever use what is on the "parts" tab, and customers only ever buy what is on the "shelf" tab.
## "needs" hides an item until that upgrade is owned. "place" is the smallest shop an upgrade fits in.
const ITEMS := {
	"battery": {"name": "AA battery", "cost": 2, "sell": 4, "start": 8, "tab": "shelf"},
	"cable": {"name": "Charging cable", "cost": 4, "sell": 10, "start": 3, "tab": "shelf"},
	"headphones": {"name": "Headphones", "cost": 14, "sell": 30, "start": 2, "tab": "shelf"},
	"mouse": {"name": "Mouse", "cost": 8, "sell": 18, "start": 2, "tab": "shelf"},
	"keyboard": {"name": "Keyboard", "cost": 15, "sell": 32, "start": 1, "tab": "shelf"},
	"gamepad": {"name": "Controller", "cost": 18, "sell": 38, "start": 1, "tab": "shelf"},
	"speakers": {"name": "Speakers", "cost": 20, "sell": 42, "start": 1, "tab": "shelf"},
	"monitor": {"name": "Monitor", "cost": 70, "sell": 125, "start": 0, "tab": "shelf", "needs": "monitors"},
	"tv": {"name": "Big television", "cost": 190, "sell": 330, "start": 0, "tab": "shelf", "needs": "tvs"},
	"game_pc": {"name": "Gaming PC", "cost": 380, "sell": 620, "start": 0, "tab": "shelf", "needs": "game_pcs"},
	"cell": {"name": "Spare AA battery", "cost": 2, "sell": 0, "start": 8, "tab": "parts"},
	"fuse": {"name": "Glass fuse", "cost": 3, "sell": 0, "start": 1, "tab": "parts"},
	"phone_screen": {"name": "Phone screen", "cost": 28, "sell": 0, "start": 1, "tab": "parts"},
	"phone_battery": {"name": "Big phone battery", "cost": 18, "sell": 0, "start": 0, "tab": "parts"},
	"new_phone": {"name": "New phone", "cost": 130, "sell": 0, "start": 0, "tab": "parts"},
	"capacitor": {"name": "Capacitor", "cost": 3, "sell": 0, "start": 2, "tab": "parts"},
	"hdmi": {"name": "Picture port", "cost": 8, "sell": 0, "start": 1, "tab": "parts"},
	"belt": {"name": "Drive belt", "cost": 4, "sell": 0, "start": 1, "tab": "parts"},
	"stick": {"name": "Controller stick", "cost": 7, "sell": 0, "start": 1, "tab": "parts"},
	"ink": {"name": "Ink cartridge", "cost": 9, "sell": 0, "start": 1, "tab": "parts"},
	"watch_battery": {"name": "Watch battery", "cost": 6, "sell": 0, "start": 1, "tab": "parts"},
	"propeller": {"name": "Propeller", "cost": 5, "sell": 0, "start": 1, "tab": "parts"},
	"vac_brush": {"name": "Vacuum brush", "cost": 6, "sell": 0, "start": 1, "tab": "parts"},
	"needle": {"name": "Record needle", "cost": 8, "sell": 0, "start": 1, "tab": "parts"},
	"save_battery": {"name": "Save battery", "cost": 3, "sell": 0, "start": 1, "tab": "parts"},
	"lens": {"name": "Camera lens", "cost": 16, "sell": 0, "start": 1, "tab": "parts"},
	"cpu": {"name": "Processor", "cost": 45, "sell": 0, "start": 0, "tab": "parts"},
	"ram": {"name": "Memory", "cost": 15, "sell": 0, "start": 1, "tab": "parts"},
	"ssd": {"name": "Solid-state drive", "cost": 25, "sell": 0, "start": 0, "tab": "parts"},
	"psu": {"name": "Power supply", "cost": 30, "sell": 0, "start": 0, "tab": "parts"},
	"gpu": {"name": "Basic graphics", "cost": 40, "sell": 0, "start": 0, "tab": "parts"},
	"gpu_pro": {"name": "Gaming graphics", "cost": 95, "sell": 0, "start": 0, "tab": "parts"},
}

const UPGRADES := {
	"driver": {"name": "Magnetic screwdriver", "cost": 90, "text": "One click undoes every screw."},
	"meter": {"name": "Test meter", "cost": 120, "text": "The first failed test on each job is free."},
	"lamp": {"name": "Magnifier lamp", "cost": 110, "text": "Press F at the bench to see where to look."},
	"swivel": {"name": "Swivel mat", "cost": 70, "text": "Turn a repair with A and D, and zoom with the mouse wheel."},
	"express": {"name": "Express courier", "cost": 130, "text": "Orders arrive in a second instead of ten."},
	"seats": {"name": "Comfy seats", "cost": 100, "text": "A long wait no longer shrinks tips.", "bought": "Comfy seats are yours."},
	"parts_wall": {"name": "Parts wall", "cost": 160, "text": "Reorders repair parts when they run low."},
	"lockers": {"name": "Pickup lockers", "cost": 220, "text": "Owners collect overnight repairs and pay by themselves.", "bought": "Pickup lockers are yours."},
	"arcade_1": {"name": "Arcade: Fig Fighters", "cost": 180, "text": "Customers pay to play, even while they wait."},
	"arcade_2": {"name": "Arcade: Moon Muncher", "cost": 260, "text": "A second cabinet, and more visitors.", "needs": "arcade_1"},
	"monitors": {"name": "Monitor display", "cost": 140, "text": "Sell monitors, your priciest shelf item."},
	"pc_builds": {"name": "PC building sign", "cost": 200, "text": "Customers order custom PCs."},
	"helper": {"name": "Hire Sam", "cost": 150, "text": "Hand Sam a repair. Wages are $35 a day.", "bought": "Sam works here now."},
	"screen_press": {"name": "Screen press machine", "cost": 380, "text": "Swaps phone screens by itself."},
	"arcade_3": {"name": "Arcade: Turbo", "cost": 420, "text": "A racing game for the new wing.", "place": 1},
	"arcade_4": {"name": "Arcade: Bricks", "cost": 480, "text": "One more game, and more visitors.", "place": 1},
	"tvs": {"name": "Television display", "cost": 450, "text": "Sell big televisions.", "place": 1},
	"game_pcs": {"name": "Gaming PC display", "cost": 900, "text": "Sell finished gaming PCs.", "place": 2},
	"helper_2": {"name": "Hire Ray", "cost": 600, "text": "A second pair of hands, quick and careful. Wages are $60 a day.", "bought": "Ray works here now.", "place": 2},
}

## What the parts wall keeps in the drawers until the player says otherwise. Only cheap parts, so it never empties the till.
const KEEP := {"cell": 4, "fuse": 1, "capacitor": 2, "hdmi": 1, "belt": 1, "stick": 1, "ink": 2, "watch_battery": 1, "propeller": 1, "vac_brush": 1, "needle": 1, "save_battery": 1}

const START_CASH := 120
const WAGE := 35
const WAGE_2 := 60
const STATS := ["repairs", "tips", "sales", "arcade", "vending", "orders", "upgrades", "fines", "rewards", "moving"]

var save_path := "user://save.json"
var running := false  ## false until the player picks Continue or New game
var day := 1
var cash := 0
var stock := {}
var prices := {}
var owned: Array = []
var place := 0  ## which of Places.ALL the shop is in
var moving_to := -1  ## the bigger shop that has been paid for; the movers come once the day is done
var keep := {}  ## the fewest of each part the parts wall lets you have
var stats := {}
var jobs_done := 0
var lost := 0  ## customers who gave up waiting today
var overnight: Array = []  ## devices left in the shop, as RepairJob.pack() makes them
var counting = null  ## a Dictionary that notes parts used while the player works at the bench
var notes: Array[String] = []
var case := {}  ## a stolen device you repaired: {"looked": bool}. An officer calls about it, tomorrow if not today
var excused := false  ## the police have let the player off once
var recent_guests: Array = []  ## what the last few days' customers looked like, so new ones look different
var recent_kinds: Array = []  ## the last few kinds of repair, oldest first, so they keep changing
var recent_lines: Array = []  ## what customers have said, oldest first, so nobody repeats it soon


func _ready() -> void:
	new_game()


func new_game() -> void:
	day = 1
	cash = START_CASH
	owned.clear()
	place = 0
	moving_to = -1
	recent_guests = []
	recent_lines = []
	recent_kinds = []
	overnight = []
	case = {}
	excused = false
	keep = KEEP.duplicate()
	for id in ITEMS:
		stock[id] = ITEMS[id].start
		prices[id] = ITEMS[id].sell
	start_day()


func start_day() -> void:
	notes.clear()
	jobs_done = 0
	lost = 0
	for s in STATS:
		stats[s] = 0
	changed.emit()


func has(upgrade: String) -> bool:
	return upgrade in owned


func available(entry: Dictionary) -> bool:
	return (not entry.has("needs") or has(entry.needs)) and place >= entry.get("place", 0)


func rent() -> int:
	return 60 + 10 * mini(day - 1, 9) + Places.here().rent


func wages() -> int:
	return (WAGE if has("helper") else 0) + (WAGE_2 if has("helper_2") else 0)


## Money in, filed under one of the STATS.
func earn(amount: int, kind: String) -> void:
	cash += amount
	stats[kind] += amount
	changed.emit()


## Money out by choice; refused when the till is short.
func spend(amount: int, kind: String) -> bool:
	if cash < amount:
		return false
	charge(amount, kind)
	return true


## Money out that cannot be refused, such as a fine.
func charge(amount: int, kind: String) -> void:
	cash -= amount
	stats[kind] += amount
	changed.emit()


func take(id: String, count := 1) -> bool:
	if stock[id] < count:
		return false
	stock[id] -= count
	if counting != null:
		counting[id] = counting.get(id, 0) + count
	changed.emit()
	return true


func give(id: String, count := 1) -> void:
	stock[id] += count
	if counting != null:
		counting[id] = counting.get(id, 0) - count
	changed.emit()


func set_price(id: String, price: int) -> void:
	prices[id] = clampi(price, 1, 999)
	changed.emit()


func set_keep(id: String, count: int) -> void:
	keep[id] = clampi(count, 0, 9)
	changed.emit()


func buy_upgrade(id: String) -> bool:
	if has(id) or not available(UPGRADES[id]) or not spend(UPGRADES[id].cost, "upgrades"):
		return false
	owned.append(id)
	upgraded.emit(id)
	changed.emit()
	return true


## Pays for a bigger shop. Everything is moved there overnight.
func buy_place(id: int) -> bool:
	if id <= place or moving_to >= 0 or not spend(Places.ALL[id].price, "moving"):
		return false
	moving_to = id
	changed.emit()
	return true


func net() -> int:
	return stats.repairs + stats.tips + stats.sales + stats.arcade + stats.vending + stats.rewards - stats.orders - stats.upgrades \
		- stats.fines - stats.moving - rent() - wages()


## Pays the bills, moves on to the next morning and saves. Called when the day is closed.
func finish_day() -> void:
	cash -= rent() + wages()
	var old := place
	if moving_to > place:
		place = moving_to
	day += 1
	save_game()
	day -= 1
	place = old  # still here until the summary is closed
	changed.emit()


func next_day() -> void:
	day += 1
	place = maxi(place, moving_to)
	moving_to = -1
	start_day()


## How the last few new games began, kept beside the save, so the next one begins differently.
func last_openers() -> Array:
	var kept = JSON.parse_string(FileAccess.get_file_as_string(_openers_path())) if FileAccess.file_exists(_openers_path()) else []
	return kept if kept is Array else []


func remember_opener(kind: String) -> void:
	var kept := last_openers() + [kind]
	var f := FileAccess.open(_openers_path(), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(kept.slice(-3)))


func _openers_path() -> String:
	return save_path.get_basename() + "_starts.json"


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func save_game() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"day": day, "cash": cash, "stock": stock, "prices": prices, "owned": owned, "place": place, "case": case, "excused": excused, "keep": keep, "recent_guests": recent_guests, "recent_lines": recent_lines, "recent_kinds": recent_kinds, "overnight": var_to_str(overnight)}))


func load_game() -> bool:
	if not has_save():
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not data is Dictionary or not data.has("day"):
		return false
	new_game()
	day = int(data.day)
	cash = int(data.cash)
	case = data.get("case", {})
	excused = data.get("excused", false)
	place = clampi(int(data.get("place", 0)), 0, Places.ALL.size() - 1)
	for id in ITEMS:
		stock[id] = int(data.stock.get(id, ITEMS[id].start))
		prices[id] = int(data.prices.get(id, ITEMS[id].sell))
	recent_guests = Array(data.get("recent_guests", []))
	recent_lines = Array(data.get("recent_lines", []))
	recent_kinds = Array(data.get("recent_kinds", []))
	var wanted: Dictionary = data.get("keep", {})
	if wanted.has("battery"):  # saves from when repairs used the batteries on sale
		wanted.cell = wanted.battery
	for id in wanted:
		if keep.has(id):
			keep[id] = int(wanted[id])
	var kept = str_to_var(data.get("overnight", "[]"))
	overnight = kept if kept is Array else []
	owned = data.owned.filter(func(u: String) -> bool: return UPGRADES.has(u))
	changed.emit()
	return true
