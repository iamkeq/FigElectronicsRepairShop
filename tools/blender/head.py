"""Angular low-poly faces, shared by people.py (the 15 models) and people_parts.py (the customer creator's parts)."""
import bpy, bmesh, math
from mathutils import Vector
g = lambda d, s: math.exp(-(d / s) ** 2)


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


def shape(lo, top, W, F, back, ez, mz, bz, ex, **own):
    """Sizes of one face. Extra keywords change its character; the defaults are the 15 models' own face."""
    s = dict(lo=lo, top=top, W=W, F=F, back=back, ez=ez, mz=mz, bz=bz, ex=ex, k=W / .118, jaw=.30, full=0, nose=.036, nose_w=.0145, tip=.012, tip_w=.009, nose_len=.036,
             cheek=.011, chin=.014, chin_w=.026, ridge=.010, eye=1.0, lip=1.0, brow=1.0, tilt=0, lines=0, iris=None)
    assert not set(own) - set(s), own
    return {**s, **own}


def surface(s):
    """Maps a unit sphere onto the face, planed like carved wood."""
    W, F, k, back = s['W'], s['F'], s['k'], s['back']
    cz, hh = (s['top'] + s['lo']) / 2, (s['top'] - s['lo']) / 2

    def face(v):
        z = cz + v.z * hh; x = v.x * W * (1 - (s['jaw'] * (-v.z) ** 1.5 if v.z < 0 else 0)) * (1 + s['full'] * g(v.z + .45, .35)); y = v.y * (back if v.y > 0 else F)
        if v.z < 0 and v.y > 0: y *= 1 + .3 * v.z
        if v.y < 0:
            ax = abs(x) / k; a = 0; dz = (z - s['ez']) / k; dm = (z - s['mz']) / k
            nt, nb = s['ez'] + .012 * k, s['mz'] + s['nose_len'] * k
            sl = min(1, max(0, (nt - z) / (nt - nb))); fall = 1 if z > nb else max(0, 1 - (nb - z) / (.012 * k))
            a += s['nose'] * g(ax, s['nose_w']) * sl * fall + s['tip'] * g(ax - .018 * s['nose_w'] / .0145, s['tip_w']) * g((z - nb) / k, .010)
            a += s['ridge'] * g((z - s['bz']) / k, .012) * g(ax - .038, .032) - .018 * g(ax - s['ex'] / k, .024) * g(dz, .0165)
            a += s['cheek'] * g(ax - .062, .024) * g((z - (s['ez'] + s['mz']) / 2) / k, .024) + .009 * g(dm, .013) * g(ax, .03)
            a += s['chin'] * g((z - s['lo'] - .022 * k) / k, .017) * g(ax, s['chin_w'])
            if s['lines']: a -= s['lines'] * (g(ax - .034 - .25 * max(0, (nb - z) / k), .006) * g((z - nb + .008 * k) / k, .014) + .7 * g((z - s['ez'] + .022 * k) / k, .005) * g(ax - .045, .018))
            y -= a * k * min(1, -v.y * 1.6)
        return Vector((x, y, z))
    return face


def build(s, S, Sh, L, Br, stubble, detail=5, keep=.062):
    """All the pieces of one head: skin, lips, eyes, lids, brows and ears."""
    W, F, k, ez, mz, bz, ex, lo = (s[n] for n in ('W', 'F', 'k', 'ez', 'mz', 'bz', 'ex', 'lo'))
    new = [piece(surface(s), [S, Sh], detail, 'face', keep, (lambda c: 1 if stubble and c.y < .01 and c.z < mz + .024 * k - abs(c.x) * -.35 else 0))]
    dep = lambda x, z: min(v.co.y for v in new[0].data.vertices if abs(v.co.x - x) < .016 * k and abs(v.co.z - z) < .016 * k)
    ball = lambda r, at, sc, m, sub=2, name='b': new.append(piece(lambda v: Vector((v.x * r * sc[0] + at[0], v.y * r * sc[1] + at[1], v.z * r * sc[2] + at[2])), [m], sub, name))
    my = dep(0, mz)
    for dz, w, h, m in ((.0048, 1.0, .20, L), (-.0052, .88, .25, L)):
        ball(.025 * k, (0, my + .0035 * k, mz + dz * k * s['lip']), (w, .34, h * s['lip']), m, 1)
    white, dark = material('cf4f1ec'), material('c1d1917'); e0 = s['eye']
    for q in (-1, 1):
        e = (q * ex, -F + .0265 * k, ez)
        ball(.0205 * k * e0, e, (1, 1, .98), white, 2)
        if s['iris']: ball(.0118 * k * e0, (e[0] * .985, e[1] - .0150 * k * e0, e[2] - .0005), (1, .45, 1.1), material(s['iris']), 2)
        ball((.0068 if s['iris'] else .0108) * k * e0, (e[0] * .985, e[1] - (.0182 if s['iris'] else .0162) * k * e0, e[2] - .0005), (1, .45, 1.12), dark, 2)
        ball(.0026 * k, (e[0] * .985 - .004 * k, e[1] - .0212 * k * e0, e[2] + .005 * k), (1, .5, 1), white, 1)
        lid = lambda up: (lambda v: None if (v.z < .38 if up else v.z > -.62) or v.y > .5 else Vector((v.x, v.y, v.z)) * .0232 * k * e0 + Vector(e))
        new.append(piece(lid(True), [S], 3, 'lid', .35)); new.append(piece(lid(False), [S], 3, 'lid', .35))
        # Brow: one bent wedge.
        pts = [(ex - .023 * k, -.001 - s['tilt']), (ex, .0045), (ex + .024 * k, -.004 + s['tilt'])]; vs = []
        for (px, up), t in zip(pts, (.0062, .0066, .003)):
            t *= s['brow']; yy = dep(px, bz + up * k) - .0035 * k
            for d, r in ((0, t), (-.004, 0), (0, -t), (.012, 0)): vs.append((q * px, yy + d * k, bz + (up + r) * k))
        fs = [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in (0, 1) for j in range(4)] + [(0, 1, 2, 3), (8, 9, 10, 11)]
        me = bpy.data.meshes.new('brow'); me.from_pydata(vs, [], fs); me.materials.append(Br); o = bpy.data.objects.new('brow', me); bpy.context.collection.objects.link(o); new.append(o)
        ball(.03 * k, (q * W * .985, .012, ez - .016 * k), (.36, .62, 1.1), S, 2)
    return new
