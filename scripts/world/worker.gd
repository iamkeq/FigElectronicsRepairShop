class_name Worker extends Node3D
## A hired helper or a machine: takes one job at a time and finishes it without the mini game.

signal finished(worker: Worker, job: RepairJob)

var who := ""
var kinds: Array = []  ## device kinds it can do; empty means all of them
var seconds := 40.0
var quality := 0.8
var job: RepairJob
var left := 0.0
var turn := 0.0  ## which way the device faces while it is there
var bench_spot := Vector3.ZERO  ## where the device sits while it is being worked on


func can_do(j: RepairJob) -> bool:
	return job == null and (kinds.is_empty() or j.kind in kinds)


## Names a part the shop is out of, or "" when everything is there.
func missing_part(j: RepairJob) -> String:
	var need := j.device.parts_needed()
	for id in need:
		if Shop.stock[id] < need[id]:
			return Shop.ITEMS[id].name
	return ""


func start(j: RepairJob) -> void:
	job = j
	left = seconds


func _process(delta: float) -> void:
	if job == null:
		return
	left -= delta
	if left <= 0.0:
		var j := job
		job = null
		finished.emit(self, j)
