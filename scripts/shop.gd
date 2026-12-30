extends Node
## Autoload "Shop": money, stock, prices and the day's figures.

signal changed

const RENT := 60

## Everything the shop can hold. "sell" is the starting shelf price; 0 means repair part only.
const ITEMS := {
	"battery": {"name": "AA battery", "cost": 2, "sell": 4, "start": 8},
	"cable": {"name": "Charging cable", "cost": 4, "sell": 10, "start": 3},
	"headphones": {"name": "Headphones", "cost": 14, "sell": 30, "start": 2},
	"fuse": {"name": "Glass fuse", "cost": 3, "sell": 0, "start": 1},
	"phone_screen": {"name": "Phone screen", "cost": 28, "sell": 0, "start": 1},
}

var cash := 0
var stock := {}
var prices := {}
var stats := {}
var notes: Array[String] = []


func _ready() -> void:
	reset()


func reset() -> void:
	cash = 120
	stock.clear()
	prices.clear()
	notes.clear()
	for id in ITEMS:
		stock[id] = ITEMS[id].start
		prices[id] = ITEMS[id].sell
	stats = {"repairs": 0, "tips": 0, "sales": 0, "orders": 0, "fines": 0, "jobs": 0}
	changed.emit()


## Money in or out, filed under one of the stats keys.
func earn(amount: int, kind: String) -> void:
	cash += amount
	stats[kind] += amount
	changed.emit()


func spend(amount: int, kind: String) -> bool:
	if cash < amount:
		return false
	cash -= amount
	stats[kind] += amount
	changed.emit()
	return true


func take(id: String, count := 1) -> bool:
	if stock[id] < count:
		return false
	stock[id] -= count
	changed.emit()
	return true


func give(id: String, count := 1) -> void:
	stock[id] += count
	changed.emit()


func set_price(id: String, price: int) -> void:
	prices[id] = clampi(price, 1, 999)
	changed.emit()


func net() -> int:
	return stats.repairs + stats.tips + stats.sales - stats.orders - stats.fines - RENT
