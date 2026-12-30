# Fig Electronics Repair Shop

A first-person, low-poly electronics repair shop made in Godot 4.7. Customers bring in broken
devices, you agree a price, and each repair is a hands-on mini game at the workbench.

## Play

Open the folder in Godot 4.7 and press F5.

- WASD to walk, mouse to look, E or left click to use things, Esc to pause
- At the bench: left click to work, drag wires, right click or R to turn a part, Esc to step away

## Where things are

- `scripts/main.gd`: the day, the customers and their lines, the queue and payments
- `scripts/shop.gd`: money, stock, prices and rent
- `scripts/repair/`: the shared repair steps (`repair_device.gd`) and one file per device
- `scripts/world/`: the room, the customers and the low-poly shape builder
- `tests/play_day.tscn`: plays a whole day by itself and checks the results

To add a device, extend `RepairDevice`, build its model and fill in `find_problem()`.
`RepairJob.do_for_player()` finishes a repair without the mini game, ready for hired helpers and machines.
