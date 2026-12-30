"""Display cabinets and chairs in three versions each, planed like the people.
The shop uses B (forms.py). C is kept here for a later shop upgrade.
Pictures: blender --background --factory-startup --python tools/blender/furniture.py -- <folder> [draft] [cabinet|chair]"""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 'kit.py')).read())
exec(open(os.path.join(HERE, 'forms.py')).read())
P.update(wall='dfe5ec', floor='dde2e9', trim='c9d1dc')
def fill(w, boards, d, tagy, n, seed=0, sc=1.0):
    """Goods on the shelves; the same in every version so only the furniture differs."""
    c = [BLUE, YEL, 'ff5a4d', '5ad08a', 'a07aff']
    for k, z in enumerate(boards):
        for i in range(n):
            x = -w / 2 + w * (i + .5) / n; j = (i + k * 2 + seed) % 4; cc = c[(i * 2 + k + seed) % 5]
            if j == 0:
                stack([(0, .13, .11, .02, M(WHITE)), (.018, .12, .1, .02, M(WHITE))], (x, 0, z)); headphones((x, 0, z + .015), (0, 0, 14), cc, 1.3 * sc); stack([(.018, .05, .04, .01, M(WHITE)), (.06, .026, .022, .006, M(WHITE)), (.205, .024, .02, .006, M(WHITE)), (.225, .06, .035, .012, M(WHITE)), (.234, .05, .03, .01, M(WHITE))], (x, .0, z))
            elif j == 1: speaker((x - .06, .02, z), NAVY, .95 * sc); speaker((x + .06, .02, z), NAVY, .95 * sc)
            elif j == 2:
                stack([(0, .2, .14, .02, M(WHITE)), (.035, .18, .11, .02, M(WHITE))], (x, 0, z)); controller((x, -.02, z + .04), (38, 0, 0), cc)
            elif j == 3:
                stack([(0, .2, .12, .02, M(WHITE)), (.025, .19, .1, .02, M(WHITE))], (x, 0, z)); handheld((x, .01, z + .085), (66, 0, 0))


# ------------------------------------------------------------------ cabinets, front along -y, back flat at y = .25
def cabinet_A(w, h, boards, title, n):
    """Chunky: everything a little oversized, wider at the foot, planed like carved wood."""
    B0 = .25; low = title is None; bh = boards[0] - .05; fr = M(NAVY); t = h - (.33 if not low else .1)
    stack([(0, w + .02, .52, .05, M(NAVY)), (.07, w + .02, .52, .05, M(NAVY)), (.1, w + .1, .57, .07, M(BLUE)), (.17, w + .08, .56, .07, M(BLUE)), (bh - .05, w + .03, .53, .055, M(YEL)), (bh - .02, w + .09, .565, .06, M(YEL)), (bh + .02, w + .09, .565, .06, M(WHITE)), (bh + .05, w + .02, .52, .05, M(WHITE))], back=B0)
    k = 3 if w > 1.4 else 2
    for i in range(k):   # planed drawer fronts with carved pulls
        x = (i - (k - 1) / 2) * (w - .06) / k; dw = (w - .06) / k - .05
        with grp((x, -.292, (bh + .12) / 2 + .005), (-5, 0, 0)):
            gem(dw, bh - .23, .028, (0, 0, 0), M(LITE), cut=min(.045, (bh - .23) * .25), rim=M(DEEP))
            carve(pad(.17, .05, .045, 4, lambda a, b, c, p: (p[0], p[1], p[2] * (1.1 - .35 * abs(a)) - .008 * a * a)), .1, [M(YEL)], loc=(0, -.045, .0), seed=i)
    for x in (-1, 1):    # tapered posts with cut corners
        for y, s in ((-.205, 1), (.205, .8)):
            a = .05 * s; stack([(bh + .04, a * 1.75, a * 1.75, a * .5, fr), (bh + .1, a * 1.2, a * 1.2, a * .4, fr), ((bh + t) / 2, a, a, a * .33, fr), (t - .06, a * 1.2, a * 1.2, a * .4, fr), (t + .01, a * 1.7, a * 1.7, a * .5, fr)], (x * (w / 2 - .03), y, 0))
        box((.01, .36, t - bh - .06), (x * (w / 2 - .03), 0, (t + bh) / 2), M(WHITE, 'glass'), bev=0)
    for i in range(int(round((t - bh) / .17))):   # planked back
        ph = (t - bh) / round((t - bh) / .17); gem(w - .05, ph - .004, .016, (0, .24, bh + ph * (i + .5)), M(WHITE if i % 2 else 'eaeff6'), cut=.006)
    for z in boards[1:]:
        stack([(z - .045, w - .07, .37, .03, M(WHITE)), (z - .03, w - .05, .41, .03, M(WHITE)), (z - .008, w - .05, .41, .03, M(WHITE)), (z, w - .06, .4, .03, M(WHITE))], (0, .03, 0)); gem(w - .12, .036, .014, (0, -.176, z - .02), M(BLUE), cut=.01)
        for x in (-1, 1): carve(pad(.05, .2, .1, 4, lambda a, b, c, p: (p[0], p[1], p[2] * (.55 - .45 * b) - .02 * b)), .12, [fr], loc=(x * (w / 2 - .075), .13, z - .09), seed=3)
    for z in boards: light(w - .2, (0, -.12, (boards + [t])[boards.index(z) + 1] - (.056 if z != boards[-1] else .02)))
    if low:
        stack([(t - .01, w + .02, .52, .05, M(BLUE)), (t + .03, w + .1, .57, .07, M(BLUE)), (t + .055, w + .1, .57, .07, M(WHITE)), (t + .1, w + .1, .57, .07, M(WHITE)), (t + .115, w + .06, .55, .06, M(WHITE))], back=B0)
    else:   # swept crown with a carved name board
        stack([(t, w + .0, .51, .05, M(YEL)), (t + .035, w + .07, .55, .06, M(YEL)), (t + .05, w + .04, .53, .06, M(BLUE)), (t + .13, w + .1, .57, .08, M(BLUE)), (h - .05, w + .17, .62, .1, M(DEEP)), (h, w + .1, .58, .09, M(DEEP)), (h + .02, w - .06, .48, .08, M(DEEP))], back=B0)
        with grp((0, -.35, (t + h) / 2 + .02), (12, 0, 0)):
            gem(w * .8, .21, .04, (0, .0, 0), M(WHITE), cut=.05, rim=M(YEL)); text(title, .125, (.05, -.041, .0), M('174fb4'), rot=(90, 0, 0), ex=.008); bolt(.17, (-w * .8 / 2 + .2, -.04, 0), M(YEL), .02)


def cabinet_C(w, h, boards, title, n):
    """Cut-gem: slanted corners, angled planes and light strips."""
    B0 = .25; low = title is None; bh = boards[0] - .03; t = h - (.31 if not low else .08); fr = M(NAVY); gl = M(WHITE, 'glass'); c = .15
    stack([(0, w - .1, .44, c * .8, M(NAVY)), (.06, w - .1, .44, c * .8, M(NAVY)), (.075, w - .02, .49, c, M(DEEP)), (.075 + (bh - .1) * .42, w + .08, .56, c * 1.15, M(BLUE)), (bh - .035, w, .5, c, M(YEL)), (bh - .015, w + .02, .51, c, fr), (bh, w + .02, .51, c, fr)], back=B0)
    zc = .075 + (bh - .1) * .42   # a slashed light in the front of the base
    for s in (-1, 1):
        for j in range(3):
            q = s * (w * .1 + j * .075); me = bpy.data.meshes.new('v'); zz0, zz1 = zc + .02, bh - .05; y = lambda z: -.31 + .06 * (z - zc) / (bh - .035 - zc) - .003
            me.from_pydata([(q, y(zz0), zz0), (q + s * .035, y(zz0), zz0), (q + s * (.035 + (zz1 - zz0) * .6), y(zz1), zz1), (q + s * (zz1 - zz0) * .6, y(zz1), zz1)], [], [(0, 1, 2, 3) if s > 0 else (3, 2, 1, 0)]); fin(me, (0, 0, 0), (0, 0, 0), M([YEL, WHITE, LITE][j], 'emit' if j == 0 else 'plastic', 1.2))
    f = w / 2; y0 = B0 - .5
    cor = [(-f + c, y0), (f - c, y0), (f, y0 + c), (f, B0 - .02), (-f, B0 - .02), (-f, y0 + c)]
    for i, (x, y) in enumerate(cor): beam((x * .985, y + (.012 if y < 0 else 0), bh - .01), (x * .985, y + (.012 if y < 0 else 0), t + .01), .02, .02, fr, n=5)
    for i, j in ((0, 1), (1, 2), (2, 3), (4, 5), (5, 0)):
        a, b = Vector((*cor[i], 0)), Vector((*cor[j], 0)); a *= .985; b *= .985; me = bpy.data.meshes.new('g'); me.from_pydata([(a.x, a.y, bh), (b.x, b.y, bh), (b.x, b.y, t), (a.x, a.y, t)], [], [(0, 1, 2, 3)]); fin(me, (0, 0, 0), (0, 0, 0), gl)
    for s in (-1, 1):   # light running up the slanted corner
        a = Vector((s * (f - c * .5), y0 + c * .5 - .006, 0)) * 1.0; box((.018, .012, t - bh - .08), (a.x * .985, a.y, (t + bh) / 2), M('8fd0ff', 'emit', 1.8), bev=0, rot=(0, 0, s * 45)); box((.04, .016, t - bh), (a.x * .985, a.y + .012, (t + bh) / 2), fr, bev=.004, rot=(0, 0, s * 45))
    box((w - .03, .02, t - bh), (0, .236, (t + bh) / 2), M('e6ecf5'), bev=0)
    hx = .115; rows = int((t - bh) / (hx * .87)) ; cols = int((w - .08) / hx)
    for r in range(rows):   # planed hexagon tiles on the back wall
        for q in range(cols - (r % 2)):
            x = (q - (cols - 1 - (r % 2)) / 2) * hx; z = bh + (t - bh) * (r + .5) / rows; cyl(hx * .56, .02, (x, .222, z), M([WHITE, 'eef3fa', 'dce6f3', 'f7f9fc'][(q * 7 + r * 3) % 4]), rot=(90, 0, 0), n=6, r2=hx * .42, bev=0) if (q + r * 2) % 7 else cyl(hx * .56, .02, (x, .222, z), M('cfe0f8'), rot=(90, 0, 0), n=6, r2=hx * .42, bev=0)
    for z in boards[1:]:
        stack([(z - .03, w - .1, .4, c * .85, M(NAVY)), (z - .012, w - .06, .43, c * .9, M(NAVY)), (z - .01, w - .06, .43, c * .9, M(WHITE)), (z, w - .06, .43, c * .9, M(WHITE))], back=.22); box((w - 2 * c - .02, .008, .008), (0, -.207, z - .02), M(YEL, 'emit', 1.2), bev=0)
    for z in boards: light(w - .4, (0, -.1, (boards + [t])[boards.index(z) + 1] - (.036 if z != boards[-1] else .012)))
    if low: stack([(t, w + .02, .51, c, fr), (t + .02, w + .06, .535, c, M(WHITE)), (t + .055, w + .06, .535, c, M(WHITE)), (t + .08, w - .02, .49, c * .9, M(WHITE))], back=B0)
    else:   # faceted wedge header
        stack([(t, w + .02, .51, c, M(YEL)), (t + .025, w + .03, .515, c, M(BLUE)), (t + .2, w + .14, .62, c * 1.2, M(DEEP)), (h, w - .12, .44, c * .9, M(DEEP))], back=B0)
        with grp((0, -.325, t + .112), (31, 0, 0)): text(title, .13, (0, 0, 0), M('ffffff', 'emit', 1.1), rot=(90, 0, 0), ex=.012)
        for s in (-1, 1):
            with grp((s * (w * .5 - .24), -.325, t + .112), (31, 0, 0)): bolt(.15, (0, 0, 0), M(YEL), .018)


# ------------------------------------------------------------------ chairs, facing -y
def chair_A():
    """Chunky one-piece bucket on carved legs."""
    def shell(x, y, z):   # sheet wrapped from the front edge of the seat up the back
        s = (y + 1) / 2; W = .25 * (1 - .10 * bell(s - .5, .12) - .08 * max(0, s - .8) / .2) * (1 - .16 * max(0, .1 - s) / .1)
        ax = abs(x)
        if s < .5: py = -.23 + s / .5 * .40; pz = .455 - .035 * bell(s - .28, .2) - .035 * (1 - s / .14) ** 2 * (s < .14)
        else: q = (s - .5) / .5; py = .17 + .035 * sin(q * pi / 2) + q * .08; pz = .455 + q * .43
        bend = bell(s - .5, .1); py -= .02 * bend; pz += .025 * bend
        curl = .055 * ax ** 3 * (1.2 if s < .5 else 1); nx = (0, 0, 1) if s < .45 else (0, -1, .1)
        crown = -.05 * ax ** 2.5 * max(0, (s - .85) / .15)
        t = .024 * (1 - .35 * ax ** 4); o = curl + z * t
        return (x * W, py + nx[1] * o, pz + nx[2] * o + crown)
    carve(shell, .1, [M(BLUE), M(DEEP)], lambda c, n: 1 if n.y > .3 or n.z < -.4 else 0, res=15, rough=.004)
    # Yellow piping in one run: up one side, over the top and down the other.
    side = [Vector(shell(1, -1 + 2 * k / 9, .2)) + Vector((.004, 0, .004)) for k in range(1, 10)]
    top = [Vector(shell(1 - 2 * k / 5, 1, .2)) + Vector((0, 0, .004)) for k in range(1, 5)]
    pipe(side + top + [Vector((-q.x, q.y, q.z)) for q in side[::-1]], .0125, M(YEL))
    carve(pad(.36, .33, .07, 3.4, lambda x, y, z, p: (p[0] * (1 - .06 * y), p[1], p[2] - .018 * bell(x, .6) * bell(y, .6) * (z > 0))), .1, [M(LITE)], loc=(0, -.035, .458), res=11, rough=.003, seed=1)
    carve(pad(.33, .065, .25, 3.4, lambda x, y, z, p: (p[0] * (1 + .06 * z), p[1] + .012 * bell(x, .5) * (y < 0), p[2])), .1, [M(LITE)], loc=(0, .183, .69), rot=(-11, 0, 0), res=11, rough=.003, seed=2)
    stack([(.375, .3, .26, .05, M(NAVY)), (.405, .36, .32, .06, M(NAVY)), (.425, .34, .3, .05, M(NAVY))], (0, -.02, 0))
    for sx in (-1, 1):
        for y0, y1 in ((-.12, -.2), (.09, .18)):
            beam((sx * .2, y1, .0), (sx * .13, y0, .39), .019, .034, M(NAVY), n=6); beam((sx * .2, y1, .0), (sx * .1935, y1 + (y0 - y1) * .09, .036), .024, .026, M(YEL), n=6)


def chair_C():
    """Racer: winged back, side bolsters, stitched stripe, slanted pedestal."""
    carve(pad(.36, .46, .1, 4.5, lambda x, y, z, p: (p[0], p[1], p[2] - .02 * bell(x, .55) * bell(y, .6) * (z > 0) - .025 * max(0, -y - .4))), .09, [M(NAVY), M(YEL)], lambda c, n: 0, loc=(0, -.04, .43), res=14, rough=.0025)
    for s in (-1, 1):
        carve(pad(.11, .47, .16, 3.6, lambda x, y, z, p: (p[0] + s * .02 * z, p[1], p[2] * (1 - .25 * max(0, -y)))), .1, [M(BLUE), M(DEEP)], lambda c, n: 1 if n.z < -.1 else 0, loc=(s * .215, -.035, .455), res=10, sym=False, rough=.0025, seed=s + 2)
        def wing(x, y, z, p):
            q = z; out = .035 * bell(q - .35, .3) - .05 * max(0, q - .55) - .02 * bell(q + .55, .2)
            return (p[0] + s * out, p[1] - .05 * bell(q - .3, .45) * (1 if x * s > 0 else .3) - .025, p[2])
        carve(pad(.12, .12, .72, 3.8, wing), .2, [M(BLUE), M(DEEP)], lambda c, n: 1 if n.y > .3 else 0, loc=(s * .175, .2, .82), rot=(-10, 0, 0), res=12, sym=False, rough=.0025, seed=s + 5)
    carve(pad(.29, .1, .8, 5, lambda x, y, z, p: (p[0] * (1 - .28 * max(0, z - .45)), p[1] - .02 * bell(z + .5, .25) * (y < 0) + .014 * bell(x, .35) * (y < 0), p[2])), .09, [M(NAVY), M(YEL), M(DEEP)], lambda c, n: 2 if n.y > .3 else 0, loc=(0, .205, .85), rot=(-10, 0, 0), res=17, rough=.0018)
    with grp((0, .205, .85), (-10, 0, 0)):
        for q in (-.06, .06):
            for k in range(3):
                z0, z1 = -.17 + k * .15, -.17 + (k + 1) * .15 - .014; zz = (z0 + z1) / 2
                front = lambda z: -.05 * (1 - .41 ** 5 - abs(z / .4) ** 5) ** .2 - .02 * bell(z / .4 + .5, .25) + .0035
                gem(.028, z1 - z0, .012, (q, (front(z0) + front(z1)) / 2 + .001, zz), M(YEL), rot=(math.degrees(math.atan2(front(z1) - front(z0), z1 - z0)) * -1, 0, 0), cut=.007)
    carve(pad(.2, .075, .11, 3.2), .16, [M(YEL)], loc=(0, .208, 1.1), rot=(-10, 0, 0), res=9, rough=.003)
    with grp((0, .19, 1.1), (-10, 0, 0)): bolt(.07, (0, -.037 + .012, 0), M(NAVY), .008)
    carve(pad(.24, .07, .12, 3.4), .16, [M(BLUE)], loc=(0, .125, .575), rot=(-10, 0, 0), res=9, rough=.003, seed=3)
    stack([(0, .5, .46, .13, M(NAVY)), (.03, .5, .46, .13, M(NAVY)), (.045, .4, .36, .1, M(BLUE)), (.1, .2, .19, .05, M(NAVY)), (.3, .17, .16, .045, M(NAVY)), (.38, .34, .36, .07, M(NAVY)), (.4, .34, .36, .07, M(NAVY))], (0, -.02, 0))


# ------------------------------------------------------------------ pictures
def person(who, x, y, turn, frame=20):
    before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, '../../assets/people', who + '.glb')); new = [o for o in bpy.data.objects if o not in before]
    for o in new:
        if o.name.startswith('Icosphere'): o.hide_render = True
        if o.parent is None and not o.name.startswith('Icosphere'): o.location = (x, y, 0); o.rotation_mode = 'XYZ'; o.rotation_euler = (0, 0, radians(turn))
    for o in new:
        if o.type == 'ARMATURE':
            o.animation_data_create(); act = next((a for a in bpy.data.actions if a.name.startswith('Idle')), None)
            for tr in list(o.animation_data.nla_tracks): o.animation_data.nla_tracks.remove(tr)
            o.animation_data.action = act
            if act and getattr(act, 'slots', None): o.animation_data.action_slot = act.slots[0]


def room(x):
    for i in range(7):
        for j in range(6): box((.794, .794, .012), (x - 2.4 + i * .8, -3.4 + j * .8, -.006), M('floor', 'floor'), bev=.0015)
    box((5.6, .1, 3.2), (x, .32, 1.6), M('wall', 'wall'), bev=0); box((5.6, .03, .12), (x, .262, .06), M('8f9bab'), bev=.004)
    for q in (-1.9, -.4, 1.1, 2.4): box((.006, .004, 3), (x + q, .269, 1.6), M('d3dae3'), bev=0)


def lamp(loc, rot, sx, sy, power, c=(1, 1, 1)):
    l = bpy.data.lights.new('l', 'AREA'); l.shape = 'RECTANGLE'; l.size = sx; l.size_y = sy; l.energy = power; l.color = c
    o = bpy.data.objects.new('l', l); col.objects.link(o); o.location = loc; o.rotation_euler = [radians(a) for a in rot]; o.visible_camera = False


if __name__ == '__main__' and '--' in sys.argv:
    args = sys.argv[sys.argv.index('--') + 1:]; OUT = args[0]; draft = 'draft' in args; shots = []
    for i, (v, cab, chair) in enumerate((('A', cabinet_A, chair_A), ('B', cabinet_B, chair_B), ('C', cabinet_C, chair_C))):
        x = i * 14.0
        if 'chair' not in args:
            room(x)
            with grp((x - .45, 0, 0)): cab(1.6, 2.2, [.52, .95, 1.4], 'GAMING', 4)
            with grp((x - .45, 0, 0)): fill(1.45, [.52, .95, 1.4], .4, -.2, 4); [tag(-.55 + a * .37, -.215 if v != 'C' else -.225, z - .02, p) for z in (.95, 1.4) for a, p in enumerate(('$49', '$35', '$59', '$99'))]
            with grp((x + 1.15, -.25, 0)): cab(1.1, 1.08, [.4], None, 3); fill(1.0, [.42], .4, -.2, 3, 1)
            person(('Customer_denim', 'Customer_student', 'Worker_cashier_m')[i], x + 2.13, -.42, -12)
            lamp((x - .6, -2.2, 3.1), (38, 0, 0), 1.6, .8, 75, (1, .97, .92)); lamp((x + 2.6, -1.8, 2.6), (30, 50, 0), .8, .8, 34)
            shots += [('cabinet_%s' % v, (x + .5, -4.75, 1.6), (x + .5, 0, 1.03), 39, (1500, 1150)), ('cabinet_%s_close' % v, (x + .45, -1.75, 1.35), (x - .38, 0, .78), 34, (1500, 1000))]
        if 'cabinet' not in args:
            y = 9.0
            with grp((0, y, 0)):
                room(x)
                if v == 'B':
                    with grp((x - .1, -.95, 0), (0, 0, -22)): chair_B(2)
                else:
                    for q, r in ((-.52, -8), (.36, -30)):
                        with grp((x + q, -.95, 0), (0, 0, r)): chair()
            person(('Customer_hoodie', 'Customer_runner', 'Customer_dad')[i], x + 1.12, y - .75, -20)
            lamp((x - .6, y - 2.4, 3.0), (38, 0, 0), 1.3, .7, 60, (1, .97, .92)); lamp((x + 2.4, y - 2.0, 2.3), (30, 52, 0), .7, .7, 26)
            shots += [('chair_%s' % v, (x + .28, y - 4.2, 1.45), (x + .26, y - .9, .86), 44, (1500, 1150)), ('chair_%s_close' % v, (x - 1.25, y - 2.35, 1.2), (x - .22, y - .95, .56), 42, (1500, 1000))]
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.72, .8, .95, 1); bg.inputs[1].default_value = .38
    sc.render.engine = 'CYCLES'; pr = bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type = 'OPTIX'; pr.get_devices()
    for d in pr.devices: d.use = d.type == 'OPTIX'
    sc.cycles.device = 'GPU'; sc.cycles.samples = 24 if draft else 96; sc.cycles.use_denoising = True; sc.cycles.denoiser = 'OPTIX'; sc.cycles.max_bounces = 6; sc.cycles.transparent_max_bounces = 24; sc.cycles.sample_clamp_indirect = 1.5; sc.render.use_persistent_data = True
    sc.view_settings.view_transform = 'Standard'; sc.view_settings.exposure = .08
    cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); col.objects.link(co); sc.camera = co; cam.clip_start = .02
    for n, p, t, lens, (rx, ry) in shots:
        co.location = p; co.rotation_euler = (Vector(t) - Vector(p)).to_track_quat('-Z', 'Y').to_euler(); cam.lens = lens
        k = .5 if draft else 1; sc.render.resolution_x, sc.render.resolution_y = int(rx * k), int(ry * k); sc.render.filepath = os.path.join(OUT, n + '.png'); bpy.ops.render.render(write_still=True)
