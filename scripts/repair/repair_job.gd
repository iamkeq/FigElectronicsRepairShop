class_name RepairJob extends RefCounted
## One accepted repair. The player finishes it at the bench through the device's mini game;
## anyone else (a hired helper, a machine) can finish it with do_for_player().

signal completed

var customer: Customer
var title := ""
var kind := ""
var quote := 0
var deposit := 0  ## already paid up front, for PC builds
var device: RepairDevice
var done := false
var quality := 0.0  ## 0 to 1, lowered by failed tests
var done_by := ""


func complete(result: float, who: String) -> void:
	if done:
		return
	done = true
	quality = clampf(result, 0.0, 1.0)
	done_by = who
	completed.emit()


## Finish without the mini game. Uses the same parts from stock; false if the shop lacks them.
func do_for_player(who: String, result: float) -> bool:
	if done:
		return false
	var parts := device.parts_needed()
	for id in parts:
		if Shop.stock[id] < parts[id]:
			return false
	for id in parts:
		Shop.take(id, parts[id])
	device.set_repaired()
	complete(result, who)
	return true
