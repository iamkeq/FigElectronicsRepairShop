"""Gives every person an angular, planed face and chunkier low-poly clothes.
blender --background --factory-startup --python tools/blender/people.py -- <folder with original glbs> <output folder>"""
import bpy, bmesh, math, sys, os, glob
from mathutils import Vector
src, out = sys.argv[sys.argv.index('--') + 1:][:2]
only = sys.argv[sys.argv.index('--') + 3:]
g = lambda d, s: math.exp(-(d / s) ** 2)
KEEP = 0.68  # share of body triangles left after cutting it into bigger planes


def head_parts(me, hv):
    parts = {}
    for i, sl in enumerate(me.material_slots):
        ps = [me.data.vertices[v].co for p in me.data.polygons if p.material_index == i for v in p.vertices
              if any(q.group == hv and q.weight > .5 for q in me.data.vertices[v].groups)]
        if ps:
            parts[i] = (len(ps), Vector([min(p[k] for p in ps) for k in range(3)]), Vector([max(p[k] for p in ps) for k in range(3)]))
    return parts


def material(name):
    m = bpy.data.materials.get(name)
    if not m:
        m = bpy.data.materials.new(name); m.use_nodes = True
        c = [int(name[1:][i:i + 2], 16) / 255 for i in (0, 2, 4)]
        b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
        b.inputs['Base Color'].default_value = (*[x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c], 1)
        b.inputs['Roughness'].default_value = .8
    return m


def piece(verts_fn, mats, sub, name, keep=None, pick=None):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    kill = []
    for v in bm.verts:
        q = verts_fn(v.co.copy())
        if q is None: kill.append(v)
        else: v.co = q
    bmesh.ops.delete(bm, geom=kill, context='VERTS'); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    for m in mats: me.materials.append(m)
    if keep:
        d = o.modifiers.new('d', 'DECIMATE'); d.ratio = keep; d.use_symmetry = True; d.symmetry_axis = 'X'
        ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); nm = bpy.data.meshes.new_from_object(ev); o.modifiers.clear(); o.data = nm
    if pick:
        for p in o.data.polygons: p.material_index = pick(p.center)
    return o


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
    # The new face, planed like carved wood.
    W, F, top = hi.x, -lo.y, hi.z; k = W / .118; cz = (hi.z + lo.z) / 2; hh = H / 2; back = hi.y
    S, L, Br = me.material_slots[skin].material, me.material_slots[lip].material, me.material_slots[brow].material
    Sh = me.material_slots[shade[0]].material if shade else S

    def face(v):
        z = cz + v.z * hh; x = v.x * W * (1 - (.30 * (-v.z) ** 1.5 if v.z < 0 else 0)); y = v.y * (back if v.y > 0 else F)
        if v.z < 0 and v.y > 0: y *= 1 + .3 * v.z
        if v.y < 0:
            ax = abs(x) / k; a = 0; dz = (z - ez) / k; dm = (z - mz) / k
            nt, nb = ez + .012 * k, mz + .036 * k
            sl = min(1, max(0, (nt - z) / (nt - nb))); fall = 1 if z > nb else max(0, 1 - (nb - z) / (.012 * k))
            a += .036 * g(ax, .0145) * sl * fall + .012 * g(ax - .018, .009) * g((z - nb) / k, .010)
            a += .010 * g((z - bz) / k, .012) * g(ax - .038, .032) - .018 * g(ax - ex / k, .024) * g(dz, .0165)
            a += .011 * g(ax - .062, .024) * g((z - (ez + mz) / 2) / k, .024) + .009 * g(dm, .013) * g(ax, .03)
            a += .014 * g((z - lo.z - .022 * k) / k, .017) * g(ax, .026)
            y -= a * k * min(1, -v.y * 1.6)
        return Vector((x, y, z))
    new = [piece(face, [S, Sh], 5, 'face', .062, (lambda c: 1 if shade and c.y < .01 and c.z < mz + .024 * k - abs(c.x) * -.35 else 0))]
    dep = lambda x, z: min(v.co.y for v in new[0].data.vertices if abs(v.co.x - x) < .016 * k and abs(v.co.z - z) < .016 * k)
    ball = lambda r, at, sc, m, sub=2, name='b': new.append(piece(lambda v: Vector((v.x * r * sc[0] + at[0], v.y * r * sc[1] + at[1], v.z * r * sc[2] + at[2])), [m], sub, name))
    my = dep(0, mz)
    for dz, w, h, m in ((.0048, 1.0, .20, L), (-.0052, .88, .25, L)):
        ball(.025 * k, (0, my + .0035 * k, mz + dz * k), (w, .34, h), m, 1)
    white, dark = material('cf4f1ec'), material('c1d1917')
    for s in (-1, 1):
        e = (s * ex, -F + .0265 * k, ez)
        ball(.0205 * k, e, (1, 1, .98), white, 2)
        ball(.0108 * k, (e[0] * .985, e[1] - .0162 * k, e[2] - .0005), (1, .45, 1.12), dark, 2)
        ball(.0026 * k, (e[0] * .985 - .004 * k, e[1] - .0212 * k, e[2] + .005 * k), (1, .5, 1), white, 1)
        lid = lambda up: (lambda v: None if (v.z < .38 if up else v.z > -.62) or v.y > .5 else Vector((v.x, v.y, v.z)) * .0232 * k + Vector(e))
        new.append(piece(lid(True), [S], 3, 'lid', .35)); new.append(piece(lid(False), [S], 3, 'lid', .35))
        # Brow: one bent wedge.
        pts = [(ex - .023 * k, -.001), (ex, .0045), (ex + .024 * k, -.004)]; vs = []
        for (px, up), t in zip(pts, (.0062, .0066, .003)):
            yy = dep(px, bz + up * k) - .0035 * k
            for q, r in ((0, t), (-.004, 0), (0, -t), (.012, 0)): vs.append((s * px, yy + q * k, bz + (up + r) * k))
        fs = [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in (0, 1) for j in range(4)] + [(0, 1, 2, 3), (8, 9, 10, 11)]
        bmx = bpy.data.meshes.new('brow'); bmx.from_pydata(vs, [], fs); bmx.materials.append(Br); bo = bpy.data.objects.new('brow', bmx); bpy.context.collection.objects.link(bo); new.append(bo)
        ball(.03 * k, (s * W * .985, .012, ez - .016 * k), (.36, .62, 1.1), S, 2)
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
    os.makedirs(out, exist_ok=True)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, who + '.glb'), export_format='GLB', export_animation_mode='ACTIONS', export_yup=True)
