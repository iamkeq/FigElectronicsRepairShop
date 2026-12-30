"""Gives every person an angular, planed face and chunkier low-poly clothes.
blender --background --factory-startup --python tools/blender/people.py -- <folder with original glbs> <output folder>"""
import bpy, bmesh, math, sys, os, glob
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import head
src, out = sys.argv[sys.argv.index('--') + 1:][:2]
only = sys.argv[sys.argv.index('--') + 3:]
KEEP = 0.68  # share of body triangles left after cutting it into bigger planes


def head_parts(me, hv):
    parts = {}
    for i, sl in enumerate(me.material_slots):
        ps = [me.data.vertices[v].co for p in me.data.polygons if p.material_index == i for v in p.vertices
              if any(q.group == hv and q.weight > .5 for q in me.data.vertices[v].groups)]
        if ps:
            parts[i] = (len(ps), Vector([min(p[k] for p in ps) for k in range(3)]), Vector([max(p[k] for p in ps) for k in range(3)]))
    return parts


for path in sorted(glob.glob(src + '/*.glb')):
    who = os.path.basename(path)[:-4]
    if only and who not in only: continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    for o in [o for o in bpy.data.objects if o.name.startswith('Icosphere')]: bpy.data.objects.remove(o)
    arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE'); me = next(o for o in bpy.data.objects if o.type == 'MESH')
    for pb in arm.pose.bones: pb.custom_shape = None
    hv = me.vertex_groups['head'].index
    parts = head_parts(me, hv)
    skin = next(i for i, p in parts.items() if p[0] == 354)
    lo, hi = parts[skin][1], parts[skin][2]
    small = {i: p for i, p in parts.items() if p[0] <= 24 and p[2].y < -.09 and p[2].z < lo.z + .2}
    H = hi.z - lo.z; rel = lambda p: ((p[1].z + p[2].z) / 2 - lo.z) / H
    eye = next(i for i, p in small.items() if me.material_slots[i].name.startswith('c1d1917'))
    ez = (parts[eye][1].z + parts[eye][2].z) / 2; ex = parts[eye][2].x - .0145 * hi.x / .118
    lip = min(small, key=lambda i: small[i][1].z); mz = (parts[lip][1].z + parts[lip][2].z) / 2
    brow = max((i for i in small if small[i][1].z > ez), key=lambda i: small[i][2].z, default=eye)
    nose = next((i for i, p in small.items() if p[2].x < .02 and p[1].z > mz and i != lip), None)
    shade = [i for i, p in parts.items() if p[0] == 72 and p[1].z < lo.z + .02 and p[2].z < ez]   # stubble shell
    bz = (parts[brow][1].z + parts[brow][2].z) / 2 if brow != eye else ez + .024
    nm = lambda i: me.material_slots[i].name
    print(who, 'skin', nm(skin), 'eye', round(ez, 3), 'mouth', nm(lip), round(mz, 3), 'brow', nm(brow), 'nose', nose, 'shade', [nm(i) for i in shade])
    # Take the old face off, keep hair, hats, beards and glasses.
    drop = {skin, eye, lip, brow, *shade} | ({nose} if nose is not None else set())
    bm = bmesh.new(); bm.from_mesh(me.data); dl = bm.verts.layers.deform.active
    fs = [f for f in bm.faces if f.material_index in drop and all(v[dl].get(hv, 0) > .5 for v in f.verts)]
    bmesh.ops.delete(bm, geom=fs, context='FACES')
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0003)
    bm.to_mesh(me.data); bm.free()
    # Bigger planes on the clothes.
    bpy.context.view_layer.objects.active = me; me.select_set(True)
    vg = me.vertex_groups.new(name='cut')
    # Stripes, ties, straps and buttons are thin pieces on top of the clothes: keep them whole.
    near = [[] for _ in me.data.vertices]
    for e in me.data.edges: a, b = e.vertices; near[a].append(b); near[b].append(a)
    thin, seen = set(), set()
    for v in range(len(near)):
        if v in seen: continue
        group, todo = {v}, [v]
        while todo:
            for q in near[todo.pop()]:
                if q not in group: group.add(q); todo.append(q)
        seen |= group
        if len(group) < 70: thin |= group
    whole = {hv, me.vertex_groups['hand.L'].index, me.vertex_groups['hand.R'].index, me.vertex_groups['foot.L'].index, me.vertex_groups['foot.R'].index}
    for v in me.data.vertices:
        if v.index not in thin and not any(q.group in whole and q.weight > .4 for q in v.groups): vg.add([v.index], 1, 'REPLACE')
    loose = {v.index for v in me.data.vertices if any(q.group == vg.index for q in v.groups)}
    share = sum(len(p.vertices) - 2 for p in me.data.polygons if loose.issuperset(p.vertices)) / sum(len(p.vertices) - 2 for p in me.data.polygons)
    d = me.modifiers.new('cut', 'DECIMATE'); d.ratio = 1 - (1 - KEEP) * share; d.vertex_group = 'cut'; d.use_symmetry = False
    bpy.ops.object.modifier_move_to_index(modifier='cut', index=0); bpy.ops.object.modifier_apply(modifier='cut')
    me.vertex_groups.remove(me.vertex_groups['cut'])
    # The new face.
    W = hi.x
    S, L, Br = me.material_slots[skin].material, me.material_slots[lip].material, me.material_slots[brow].material
    Sh = me.material_slots[shade[0]].material if shade else S
    new = head.build(head.shape(lo.z, hi.z, W, -lo.y, hi.y, ez, mz, bz, ex), S, Sh, L, Br, bool(shade))
    for o in new:
        bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
        vgx = o.vertex_groups.new(name='head'); vgx.add(range(len(o.data.vertices)), 1, 'REPLACE')
        o.matrix_world = me.matrix_world; o.select_set(True)
    bpy.context.view_layer.objects.active = me; bpy.ops.object.join(); me.data.shade_flat()
    for q in ('sharp_edge', 'custom_normal'):
        if q in me.data.attributes: me.data.attributes.remove(me.data.attributes[q])
    me.data.shade_flat()
    me.data.validate()
    print('   faces', len(me.data.polygons))
    # Two meshes on one skeleton: the customer creator takes the head off and puts a new one on.
    on_head = {v.index for v in me.data.vertices if any(q.group == hv and q.weight > .5 for q in v.groups)}
    for p in me.data.polygons: p.select = on_head.issuperset(p.vertices)
    bpy.ops.object.select_all(action='DESELECT'); me.select_set(True); bpy.context.view_layer.objects.active = me
    bpy.context.tool_settings.mesh_select_mode = (False, False, True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.separate(type='SELECTED'); bpy.ops.object.mode_set(mode='OBJECT')
    other = next(o for o in bpy.context.selected_objects if o != me)
    me.name = 'person_body'; other.name = 'person_head'
    for o in (me, other):   # drop the materials each half no longer uses
        bpy.context.view_layer.objects.active = o; bpy.ops.object.material_slot_remove_unused()
    os.makedirs(out, exist_ok=True)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, who + '.glb'), export_format='GLB', export_animation_mode='ACTIONS', export_yup=True)
