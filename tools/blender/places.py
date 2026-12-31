"""Builds the bigger shops: place_1.glb by the harbor and place_2.glb downtown. Each has its own building and street.
Everything that stands in them comes from store.glb and props.glb, except what fills the extra room (fixtures.py).
blender --background --factory-startup --python tools/blender/places.py -- <output folder>"""
import os
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'base.py'), encoding='utf8').read())
exec(open(os.path.join(HERE, 'street.py'), encoding='utf8').read().split('# === the street')[0])   # cars, trees and shops, without the street itself
X0, FY, BY, WING, WY, BX1, ALL = -4.0, -3.7, 3.3, True, 7.0, 3.88, False
os.makedirs(OUT, exist_ok=True)
for place, X1, view in ((1, 8.0, 'harbor.py'), (2, 12.0, 'downtown.py')):
    exec(open(os.path.join(HERE, 'backroom.py'), encoding='utf8').read())
    exec(open(os.path.join(HERE, 'building.py'), encoding='utf8').read())
    exec(open(os.path.join(HERE, 'fixtures.py'), encoding='utf8').read())
    with part('street', (0, 0, -.14)): exec(open(os.path.join(HERE, view), encoding='utf8').read())
    pack(tops, 'place_%d.glb' % place)
    for o in list(col.objects): bpy.data.objects.remove(o)
    tops.clear()
