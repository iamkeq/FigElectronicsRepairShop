# Fig Tree Electronics Repair

A first-person, low-poly electronics repair shop made in Godot 4.7. Customers bring in broken
devices, you agree a price, and each repair is a hands-on mini game at the workbench.

## Play

Open the folder in Godot 4.7 and press F5.

- WASD to walk, mouse to look, E or left click to use things, Esc to pause
- At the bench: left click to work, drag wires, right click or R to turn a part, Esc to step away

The game saves at the end of each day. Buy stock, parts and shop upgrades at the computer.
Repairs can be done at the front bench or in the workroom behind it. New customers ring the bell on the counter.
Repair parts are your own supply, kept on the workroom shelves and never mixed with what is for sale.

## Artwork

Everything is original low-poly work made with Blender scripts, so the game runs straight from a fresh copy.
The finished models are in `assets/`. To change them, edit a script and run it again:

    blender --background --factory-startup --python tools/blender/store.py -- assets/store

- `tools/blender/store.py`: the store, the goods on the shelves and the shop upgrades
- `tools/blender/kit.py`, `forms.py`, `goods.py`: basic shapes, the steel-and-blue store furniture, and the electronics on display
- `tools/blender/furniture.py`: three cabinet and chair styles side by side; the angular style C is kept for a later shop upgrade
- `tools/blender/people.py`: the angular faces and clothes (its input is the earlier, smoother `assets/people` from the git history)
- `tools/blender/street.py`, `neon.py`, `treats.py`, `upgrades.py`: the street outside, the neon sign, the coffee and snacks, and the shop upgrades
- `tools/blender/backroom.py` and `bins.py`: the workroom behind the shop, and the bins its repair parts are kept in
- `tools/blender/devices.py` and `devices_more.py`: every device opened on the workbench, its parts, and the screws and trays (saved as `devices.glb`)
- `tools/blender/signs.py`: the five sign designs the neon one was picked from
- `tools/style_examples.py`: the three art styles compared at the start
- `tools/blender/head.py`: the face both people scripts share
- `tools/blender/people_parts.py`: heads, hair, hats, glasses, beards and extras (run with `-- assets/people assets/people`), which `scripts/world/customer_creator.gd` mixes into a new customer for every visit

## Where things are

- `scripts/main.gd`: the day, the queue, jobs, arcade play, Sam and the screen press
- `scripts/guests.gd`: who visits, what they say and what they pay
- `scripts/shop.gd`: money, stock, upgrades, prices, rent and the save file
- `scripts/repair/`: the shared repair steps (`repair_device.gd`) and one file per device
- `scripts/repair/detail.gd`: small marks drawn while the game runs, such as the winding arrow on the cassette player
- `scripts/world/`: the customers, the low-poly shape builder, the store (`modern_room.gd`)
  and the plain one it is based on (`shop_room.gd`)
- `tests/`: automated play-throughs (`play_day`, `devices`, `back_room` and `week`) and a check of the generated customers (`looks`), using their own save files

To add a device, extend `RepairDevice`, build its model, fill in `find_problem()`, then list it in
`Guests.REPAIRS` and `_make_device()` in `main.gd`.
