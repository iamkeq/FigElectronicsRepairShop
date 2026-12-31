class_name Places
## The buildings the shop can be in, smallest first. To add one, model its building and street in
## tools/blender/places.py and add an entry here. The counter, the benches and the door are in the same
## spot everywhere. A bigger building goes on to the right, with a wing beside the workroom.
## "wall" is the x of the right-hand wall. "jobs" is how many repairs fit on the racks.

const ALL := [
	{"name": "Fig Street", "size": "Small", "price": 0, "rent": 0, "wall": 4.0, "jobs": 6, "guests": 0,
		"text": "Where it all began."},
	{"name": "The Harbor", "size": "Medium", "price": 4000, "rent": 60, "wall": 8.0, "jobs": 9, "guests": 3,
		"model": "res://assets/store/place_1.glb", "islands": [5.3], "plants": [4.36, 7.64],
		"text": "Half as wide again, by the water. Room for 9 repairs, 3 more customers a day, two more arcade games and big televisions to sell."},
	{"name": "Fig Square", "size": "Large", "price": 10000, "rent": 150, "wall": 12.0, "jobs": 12, "guests": 6,
		"model": "res://assets/store/place_2.glb", "islands": [5.3, 8.8], "plants": [4.36, 7.45, 11.64],
		"text": "Twice as wide, on the busiest square downtown. Room for 12 repairs, 6 more customers a day, a second helper and gaming PCs to sell."},
]
const LANE := 2.0  ## the clear way between the counter side and the far shelves


static func here() -> Dictionary:
	return ALL[clampi(Shop.place, 0, ALL.size() - 1)]


static func bigger() -> bool:
	return Shop.place > 0


## How much further right the sales racks stand than in the first shop.
static func shift() -> Vector3:
	return Vector3(here().wall - 4.0, 0, 0)


## The turns to take on the way, so nobody walks through a display case or a wall.
static func way(from: Vector3, to: Vector3) -> Array[Vector3]:
	var path: Array[Vector3] = []
	if not bigger() and from.x > 1.5 and from.z < 1.0 and to.x < 1.5:  # round the end of the counter
		path.append(Vector3(1.9, 0, 1.35))
	if bigger():
		var aisle: float = here().wall - 1.55
		var a := _part(from)
		var b := _part(to)
		if a != b:
			var stops: Array[Vector3] = [Vector3(2.6, 0, LANE), Vector3(aisle, 0, LANE), Vector3(aisle, 0, -2.5), Vector3(aisle, 0, -3.9)]
			var range_ := range(a * 2, b * 2) if a < b else range(a * 2 - 1, b * 2 - 1, -1)
			for i in range_:
				path.append(stops[i])
			var corner := Vector3(6.6, 0, -3.9)  # round the beanbags of the gaming corner
			if aisle > 9.0 and b == 2 and to.x < 7.5:
				path.append(corner)
			elif aisle > 9.0 and a == 2 and from.x < 7.5:
				path.push_front(corner)
	path.append(to)
	return path


## 0 is the counter side, 1 the sales floor, 2 the wing beside the workroom.
static func _part(p: Vector3) -> int:
	return 0 if p.x < 3.3 else (2 if p.z < -3.2 else 1)
