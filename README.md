# Fig Electronics Repair Shop

A first-person, low-poly electronics repair shop made in Godot 4.7. Customers bring in broken
devices, you agree a price, and each repair is a hands-on mini game at the workbench.

## Play

Open the folder in Godot 4.7 and press F5.

- WASD to walk, mouse to look, E or left click to use things, Esc to pause
- At the bench: left click to work, drag wires, right click or R to turn a part, Esc to step away

The game saves at the end of each day. Buy stock, parts and shop upgrades at the computer.

## Artwork

The wallpaper, woodwork and furniture are drawn and carved in code (`painted.gdshader`, `carve.gd`).
The electronics and the street are models from Synty's POLYGON Shops and City packs. Those are licensed, so
they are not in this repository. If you own the packs in Godot format, copy in the ones the game uses:

    python tools/copy_synty.py "path/to/your/assets/Synty"

Then open the project once so Godot imports them. Without the packs the game still runs, with a
simpler shop built from plain shapes. The people in `assets/people/` are the project's own models.

## Where things are

- `scripts/main.gd`: the day, the queue, jobs, arcade play, Sam and the screen press
- `scripts/guests.gd`: who visits, what they say and what they pay
- `scripts/shop.gd`: money, stock, upgrades, prices, rent and the save file
- `scripts/repair/`: the shared repair steps (`repair_device.gd`) and one file per device
- `scripts/repair/detail.gd`: circuit boards, vents, seams and other small dressing for devices
- `scripts/world/`: the customers, the low-poly shape builder, the furnished shop (`synty_room.gd`)
  and the plain one it is based on (`shop_room.gd`)
- `tests/`: automated play-throughs (`play_day`, `devices` and `week`), using their own save files

To add a device, extend `RepairDevice`, build its model, fill in `find_problem()`, then list it in
`Guests.REPAIRS` and `_make_device()` in `main.gd`.
