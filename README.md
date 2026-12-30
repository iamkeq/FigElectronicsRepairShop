# Fig Electronics Repair Shop

A first-person, low-poly electronics repair shop made in Godot 4.7. Customers bring in broken
devices, you agree a price, and each repair is a hands-on mini game at the workbench.

## Play

Open the folder in Godot 4.7 and press F5.

- WASD to walk, mouse to look, E or left click to use things, Esc to pause
- At the bench: left click to work, drag wires, right click or R to turn a part, Esc to step away

The game saves at the end of each day. Buy stock, parts and shop upgrades at the computer.

## Where things are

- `scripts/main.gd`: the day, the queue, jobs, arcade play, Sam and the screen press
- `scripts/guests.gd`: who visits, what they say and what they pay
- `scripts/shop.gd`: money, stock, upgrades, prices, rent and the save file
- `scripts/repair/`: the shared repair steps (`repair_device.gd`) and one file per device
- `scripts/world/`: the room, the customers and the low-poly shape builder
- `tests/`: automated play-throughs (`play_day`, `devices` and `week`), using their own save files

To add a device, extend `RepairDevice`, build its model, fill in `find_problem()`, then list it in
`Guests.REPAIRS` and `_make_device()` in `main.gd`.
