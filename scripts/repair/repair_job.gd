class_name RepairJob extends RefCounted
## One accepted repair. The player finishes it at the bench through the device's mini game;
## anyone else (a hired helper, a machine) can finish it with do_for_player().

signal completed

var customer: Customer  ## gone while the device stays overnight
var info := {}  ## who it belongs to, kept for when they come back
var title := ""
var kind := ""
var quote := 0
var base := 0  ## the price without the extra for doing it the same day
var today := false  ## promised for the day it came in
var due_at := 0  ## the minute of the day it was promised for
var warned := false  ## the player has been told that time is nearly up
var missed := false  ## promised for that day and not done in time, so there is no tip
var due := false  ## left on an earlier day, so its owner is back for it today
var used := {}  ## parts fitted so far, handed back if it has to be started again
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
	var counting = Shop.counting
	Shop.counting = null
	for id in parts:
		Shop.take(id, parts[id])
	Shop.counting = counting
	device.set_repaired()
	complete(result, who)
	return true


## Everything needed to carry on with this job another day.
func pack() -> Dictionary:
	return {"info": info, "kind": kind, "title": title, "quote": quote, "base": base, "missed": missed, "done": done, "quality": quality, "done_by": done_by}


static func unpack(d: Dictionary) -> RepairJob:
	var j := RepairJob.new()
	for k in d:
		j.set(k, d[k])
	j.due = true
	return j
