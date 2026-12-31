"""The second batch of devices for the workbench: tabletop arcade game, box television and smartwatch. Run by devices.py."""
BOLT = ((.12, .5), (-.3, -.06), (-.04, -.06), (-.14, -.5), (.3, .1), (.05, .1))


def bolt_print(x, y, s, z, m): p = Print(); p.poly([(x + a * s, y + b * s) for a, b in BOLT], z, m); p.done()


# ------------------------------------------------------------------ tabletop arcade game. The board has a 4 by 3 grid of tiles, 0.062 apart
AR, AR2, AR3 = 'e0457b', 'a82c57', 'ff7da6'
with part('arc_body'):
    case(.42, .37, .075, .028, .0235, .0185, AR, AR2, AR3, '2b3a5e', [(x, y) for x in (-.182, .182) for y in (-.157, .157)])
    grid = (-.185, .10, -.075, .145); board(-.178, .178, -.153, .153, .0265, '1d3f73', 23, keep=[grid, (.08, .19, -.09, .15), (-.02, .19, -.155, -.08)], dens=.8, clear=True); st = M(SILVER, 'metal')
    loft(.264, .202, .008, [(0, .0265, M('141d33')), (0, .0285, M('141d33')), (.0018, .0292, M('26365c'))], (-.045, .035, 0), n=2); p = Print(); [p.rect(-.138 + c * .062, .097 - r * .062, .058, .058, .0296, M('1a2440')) for c in range(4) for r in range(3)]; p.done()
    with grp((-.176, .035, .0265)): slab(.02, .05, .012, .003, (0, 0, 0), M('f4f6fa'), .001, n=2); bolt_print(0, 0, .02, .0124, M('ff9a1f')); box((.012, .012, .005), (.012, 0, .005), M(GOLD, 'metal'), bev=0)
    for r in range(3):   # a gold track from each row to its lamp
        y = .097 - r * .062; p = Print(); p.line((.079, y), (.104, y), .009, .0275, M(GOLD, 'metal')); p.done(); cyl(.0155, .0035, (.121, y, .028), M('0f1626'), n=22, bev=.0006)
    # Coin slot: a steel chute with the coin box beside it
    loft(.1, .046, .005, [(0, .0265, M('7f8ba0', 'metal')), (0, .046, st), (.0015, .0475, st)], (.105, -.122, 0), n=2); box((.052, .0075, .001), (.105, -.122, .0476), M(INK), bev=0); label('1 COIN', .0095, (.105, -.137, .0478), M(NAVY)); [phillips(.105 + s * .043, -.106, .0475, .003) for s in (-1, 1)]
    f = -.185
    for x in (-.12, .12): gem(.09, .034, .002, (x, f + .0002, .038), M(AR2), cut=.004); [box((.07, .0008, .0022), (x, f - .0022, .029 + k * .006), M(INK), bev=0) for k in range(4)]
    face_text('FIG BLASTER', .0165, (0, f - .0006, .034), M(YEL))
SIDES = ((1, 0), (0, -1), (-1, 0), (0, 1))
for nm, use in (('line', (0, 2)), ('bend', (0, 1)), ('tee', (0, 1, 2)), ('cross', (0, 1, 2, 3))):
    for on in (0, 1):
        with part('arc_tile_%s%s' % (nm, '_on' if on else '')):
            a, b, t = M('31508f'), M('223a6b'), M('ffd45e', 'emit', 1.1) if on else M('dc8a4c'); loft(.056, .056, .006, [(.001, -.003, b), (0, -.002, b), (0, .003, a), (.002, .0052, M('3d61ab')), (.004, .0052, a)], n=2)
            for k in use: x, y = SIDES[k]; box((.028 if x else .0112, .028 if y else .0112, .002), (x * .0139, y * .0139, .006), t, bev=0)
            cyl(.0085, .0024, (0, 0, .0061), t, n=18, bev=0); cyl(.0036, .0008, (0, 0, .0074), M('fff6d8' if on else '8a4f26'), n=12, bev=0)
for on in (0, 1):
    with part('arc_lamp_on' if on else 'arc_lamp'): carve(pad(.024, .024, .013, 2.1), .5, [M('5bf08a', 'emit', 1.3) if on else M('4c5a78', 'gloss')], res=7, seed=1, rough=0)
with part('arc_coin'):   # stuck on edge in the slot
    cyl(.0225, .0042, (0, 0, .006), M(GOLD, 'metal'), rot=(78, 0, 0), n=26, bev=.0008); cyl(.0165, .0048, (0, 0, .006), M('c08f2e', 'metal'), rot=(78, 0, 0), n=22, bev=0)
with part('arc_lid'):
    a, b, c = M(AR), M(AR2), M(AR3); loft(.425, .375, .03, [(.0035, -.011, b), (0, -.0085, a), (0, .0055, a), (.002, .0092, c), (.006, .011, a)], n=4)
    loft(.35, .052, .008, [(0, .0106, M(NAVY)), (0, .014, M(NAVY)), (.002, .0152, M(YEL)), (.0035, .0152, M('ffe08a'))], (0, .146, 0), n=2); label('FIG BLASTER', .032, (0, .146, .0156), M('c2264f'))
    loft(.25, .166, .012, [(0, .0106, M('252e42')), (0, .0135, M('252e42')), (.004, .0145, M('252e42')), (.0065, .0118, M('0e1420', 'gloss'))], (0, .03, 0), n=3); p = Print(); z = .0121; E_ = lambda h: M(h, 'emit', .85)
    rng = random.Random(3); [p.rect(rng.uniform(-.105, .105), rng.uniform(-.03, .095), .0018, .0018, z, E_('8fa6ff')) for _ in range(26)]
    inv = ('0010100', '0111110', '1101011', '1111111', '1011101', '0100010')
    for q, (cx, cy, h) in enumerate(((-.07, .075, '5bf08a'), (-.025, .075, '5bf08a'), (.02, .075, '5bf08a'), (.065, .075, '5bf08a'), (-.047, .047, 'ff7da6'), (-.002, .047, 'ff7da6'), (.043, .047, 'ff7da6'))): [p.rect(cx + (i - 3) * .0033, cy - (j - 2.5) * .0033, .0033, .0033, z, E_(h)) for j, row in enumerate(inv) for i, v in enumerate(row) if v == '1']
    p.poly([(-.013, -.035), (.013, -.035), (.013, -.028), (.003, -.026), (0, -.017), (-.003, -.026), (-.013, -.028)], z, E_('ffd45e')); p.rect(0, -.004, .002, .009, z, E_('ffffff')); p.done()
    cyl(.028, .0025, (-.115, -.115, .012), M(INK), n=26, bev=0); cyl(.006, .022, (-.115, -.115, .022), M(SILVER, 'metal'), n=12, bev=0); ball(.0165, (-.115, -.115, .039), M('ffc22b', 'gloss'))
    for x, y, h in ((.03, -.112, '4a97f5'), (.075, -.1, 'ffc22b'), (.12, -.112, '4fd07c')): cyl(.0185, .003, (x, y, .0122), M(INK), n=24, bev=0); cyl(.0155, .009, (x, y, .0165), M(h, 'gloss'), n=22, bev=.002)
    [seat(x, y, .0113, b) for x in (-.19, .19) for y in (-.163, .163)]

# ------------------------------------------------------------------ box television, lying on its back. The tube's picture is drawn in the game
CR, CR2, CR3 = 'a9703f', '7a4c26', 'cf9760'
def tube(w, d, base, h, m, loc, n=10, k=8):   # gently domed glass
    lv = [(w / 2 * (1 - q / k), d / 2 * (1 - q / k)) for q in range(k)]; pts = [ring_pts(max(2 * a, .001), max(2 * b, .001), min(a, b) * .32, n) for a, b in lv]; me = bpy.data.meshes.new('t'); bm = bmesh.new(); rings = []
    for q, r in enumerate(pts): rings.append([bm.verts.new((x, y, base + h * (1 - (max(abs(x) / (w / 2), abs(y) / (d / 2))) ** 2))) for x, y in r])
    for a, b in zip(rings, rings[1:]): [bm.faces.new((a[j], a[(j + 1) % len(a)], b[(j + 1) % len(a)], b[j])) for j in range(len(a))]
    bm.faces.new(rings[-1]); bm.to_mesh(me); bm.free(); return fin(me, loc, (0, 0, 0), m, smooth=True)
with part('crt_body'):
    case(.44, .34, .085, .024, .0235, .017, CR, CR2, CR3, '3a3230', [(x, y) for x in (-.195, .195) for y in (-.145, .145)]); st, cp = M(SILVER, 'metal'), M('c9702f', 'gloss')
    # The tube: steel band, copper coils in the corners, glass on top
    loft(.306, .244, .03, [(0, .0235, M('4b5468', 'metal')), (0, .052, M('8d97a8', 'metal')), (.004, .055, st), (.009, .055, st), (.0095, .053, M('11161f'))], (-.048, .008, 0), n=5)
    for a in (-1, 1):
        for b in (-1, 1): box((.026, .026, .01), (-.048 + a * .143, .008 + b * .112, .05), st, bev=.002); phillips(-.048 + a * .145, .008 + b * .114, .0552, .0042)
    for s in (-1, 1): [box((.2, .0032, .004), (-.048, .008 + s * (.1145 + k * .0036), .057 + .0006 * k), M('b5602a' if k % 2 else 'd57c3a', 'gloss'), bev=.001) for k in range(2)]
    board(.118, .2, -.132, .14, .0265, '2c6b52', 6, keep=[(.118, .2, -.09, .125)], dens=.8, clear=True)
    for r in range(3):
        y = .088 - r * .072; cyl(.0345, .0016, (.16, y, .0275), M('17392c'), n=28, bev=0); p = Print(); [p.line((.16 + sin(a) * .0285, y + cos(a) * .0285), (.16 + sin(a) * .0335, y + cos(a) * .0335), .0014, .0286, M('dbe8f8')) for a in [k * pi / 5 for k in range(10)]]; p.done()
    f = -.17; face_text('FIG-O-VISION', .015, (-.12, f - .0006, .04), M('ffe0a8')); [box((.0024, .0012, .028), (.05 + k * .0085, f - .0002, .042), M('4a2c14'), bev=0) for k in range(16)]
with part('crt_glass'): tube(.284, .222, 0, .009, M('0c1018', 'gloss'), (0, 0, 0))
for nm, c, c2 in (('hold', 'f4f6fa', 'b4bdcb'), ('red', 'f0483f', 'a92c25'), ('blue', '3f8ff0', '2358a8')):   # each points away from the player
    with part('crt_knob_' + nm): cyl(.0262, .022, (0, 0, -.002), M(c), r2=.0235, n=24, bev=.0014); [box((.0026, .003, .019), (cos(a) * .0248, sin(a) * .0248, -.003), M(c2), rot=(0, 0, math.degrees(a)), bev=0) for a in [2 * pi * k / 18 for k in range(18)]]; box((.0046, .02, .0022), (0, .0105, .0098), M(NAVY), bev=.0005); cyl(.0085, .0014, (0, 0, .0094), M(c2), n=18, bev=0)
with part('crt_magnet'):   # a horseshoe magnet somebody left on the set
    r, s_ = M('e8302b', 'gloss'), M('dfe5ec', 'metal'); pts = [Vector((cos(a) * .015, sin(a) * .015 + .006, 0)) for a in [radians(-8 + 196 * k / 14) for k in range(15)]]; pipe([Vector((.015, -.008, 0))] + pts[1:-1] + [Vector((-.015, -.008, 0))], .0062, r, 8); [cyl(.0063, .009, (s * .015, -.0125, 0), s_, rot=(90, 0, 0), n=8, bev=0) for s in (-1, 1)]
with part('crt_lid'):
    a, b, c = M(CR), M(CR2), M(CR3); loft(.445, .345, .028, [(.0035, -.011, b), (0, -.0085, a), (0, .0055, a), (.002, .0092, c), (.006, .011, a)], n=4); p = Print(); rng = random.Random(9)
    [p.line((-.21, y), (.21, y + rng.uniform(-.004, .004)), rng.uniform(.0008, .002), .0112, M('96602f')) for y in [-.155 + k * .0135 for k in range(24)]]; p.done()
    loft(.312, .25, .034, [(0, .0106, M('e9e2d2')), (0, .015, M('e9e2d2')), (.004, .0172, M('fff8e8')), (.011, .0165, M('e9e2d2')), (.0165, .0125, M('2b2620'))], (-.048, .008, 0), n=5); tube(.281, .219, .0118, .011, M('27333a', 'gloss'), (-.048, .008, 0)); p = Print(); p.poly([(-.155, .085), (-.13, .09), (-.15, .02), (-.158, .02)], .0205, M('5d717a')); p.done()
    for r, h in enumerate(('f4e9d0', 'f4e9d0')): cyl(.027, .003, (.16, .1 - r * .07, .012), M(CR2), n=26, bev=0); cyl(.0215, .013, (.16, .1 - r * .07, .018), M(h), r2=.019, n=22, bev=.002); box((.004, .017, .002), (.16, .108 - r * .07, .0255), M('5a3a1c'), bev=0)
    [box((.056, .0034, .0012), (.16, -.024 - k * .0085, .0114), M('4a2c14'), bev=0) for k in range(9)]; label('FIG', .017, (.16, -.125, .0113), M('ffe0a8')); [seat(x, y, .0113, b) for x in (-.2, .2) for y in (-.152, .152)]

# ------------------------------------------------------------------ smartwatch, big enough to work on, with a heat station beside it
WA, WA2, WA3 = 'c3cbd8', '7f8ba0', 'eef2f7'
with part('watch_body'):
    a, b, c = M(WA, 'metal'), M(WA2, 'metal'), M(WA3, 'metal'); t, td, tl = M(TINT), M(TINT_DARK), M(TINT_LITE)
    for s in (-1, 1):   # the strap, two halves
        L = .112 if s > 0 else .124; y = s * (.084 + L / 2 - .004); loft(.098, L, .018, [(.004, .002, td), (0, .005, td), (0, .013, t), (.003, .0165, tl), (.0075, .0165, t)], (0, y, 0), n=4); box((.104, .012, .014), (0, s * .089, .016), b, bev=.003)
        if s < 0: [cyl(.0042, .0008, (0, -.115 - k * .0165, .0166), M(INK), n=14, bev=0) for k in range(5)]
        else: box((.112, .006, .008), (0, .172, .019), a, bev=.002); box((.112, .006, .008), (0, .19, .019), a, bev=.002); [box((.006, .022, .008), (q * .053, .181, .019), a, bev=.002) for q in (-1, 1)]; box((.005, .026, .003), (0, .178, .0235), c, bev=0)
    loft(.15, .176, .042, [(.012, .001, b), (.003, .007, b), (0, .014, a), (0, .03, a), (.0025, .0365, c), (.0052, .038, c), (.0062, .0365, b), (.0085, .0355, b), (.0088, .023, M('2b3447')), (.009, .0205, M('1b2334'))], n=6)
    cyl(.0125, .012, (.079, .032, .021), a, rot=(0, 90, 0), n=20, bev=.0014); [box((.0125, .0014, .0022), (.0795, .032 + cos(q) * .0122, .021 + sin(q) * .0122), b, rot=(math.degrees(q), 0, 0), bev=0) for q in [2 * pi * k / 16 for k in range(16)]]; box((.004, .036, .0085), (.0755, -.026, .021), a, bev=.0014)
    board(-.058, .058, .032, .07, .0232, '1a6b66', 3, keep=[(-.04, .03, .03, .062)], dens=1.2, chips=False, r=.012, t=.002); loft(.032, .024, .002, [(0, .0232, M(CHIP)), (0, .028, M(CHIP)), (.0025, .028, M(CHIP)), (.003, .0265, M(INK))], (-.02, .051, 0), n=1); label('FIG W1', .0056, (-.02, .051, .0268), M('cfd7e6'))
    cyl(.0115, .004, (.036, .051, .0245), M('8d97a8', 'metal'), n=20, bev=.0008); cyl(.0055, .003, (.036, .055, .0265), M(GOLD, 'metal'), n=12, bev=0); slab(.094, .02, .004, .004, (0, -.062, .021), M('343d52'), .001, M('424c64'), 2); cyl(.0055, .0012, (0, -.062, .0254), M('4fd07c', 'emit', .7), n=16, bev=0)
def glue_ring(m, r=.0016): pts = ring_pts(.1345, .1605, .0355, 6); pipe([Vector((x, y, 0)) for x, y in pts + pts[:2]], r, m, 6)
with part('watch_glue'): glue_ring(M('e9d9a8', 'gloss'), .0019)
with part('watch_glue_soft'): glue_ring(M('ff9a3d', 'emit', .7), .0023)
with part('watch_slot'): loft(.1, .078, .006, [(0, -.004, M('3a4358')), (0, .0006, M('3a4358')), (.0022, .001, M('10141d')), (.003, .0002, M('171d2b'))], n=2); [box((.006, .008, .001), (s * .018, .032, .0008), M(GOLD, 'metal'), bev=0) for s in (-1, 1)]
with part('watch_battery'):
    loft(.092, .07, .006, [(.0006, -.0045, M('2f9a58')), (0, -.0035, M('2f9a58')), (0, .0022, M('4fd07c')), (.0022, .0045, M('4fd07c'))], n=2); box((.09, .009, .0006), (0, .0295, .0046), M('2b3447'), bev=0); label('+', .011, (-.036, .0295, .0051), M('ffd45e')); label('-', .012, (.036, .0295, .0051), M('ffd45e')); label('FIG 300', .0165, (0, .003, .0047), M('123d24')); p = Print(); p.rect(0, -.018, .034, .0105, .0047, M('123d24')); p.rect(0, -.018, .0312, .0077, .0048, M('4fd07c')); [p.rect(-.0105 + k * .007, -.018, .0054, .0055, .0049, M('123d24')) for k in range(4)]; p.done()
with part('watch_battery_bad'):   # blown up like a pillow
    carve(pad(.094, .072, .026, 2.7), .5, [M('9aa5b8', 'gloss')], loc=(0, 0, -.005), res=12, seed=4, rough=.0012); p = Print(); [p.line(a, b, .0013, .0216, M('6b7690')) for a, b in (((-.02, .012), (-.004, .004)), ((.006, .01), (.02, .001)), ((-.012, -.012), (.004, -.007)))]; p.done(); box((.05, .006, .003), (0, .034, -.001), M('2b3447'), bev=0)
with part('watch_screen'):
    loft(.1345, .1605, .036, [(.0025, -.0035, M(INK)), (0, -.002, M(INK)), (0, .0014, M('10141d')), (.0022, .0034, M('1b2334', 'gloss')), (.006, .0038, M('0b0f18', 'gloss'))], n=6); z = .0042; E_ = lambda h, e=.8: M(h, 'emit', e)
    for r, h, a in ((.047, 'ff5a7a', 250), (.0385, '5bf08a', 190), (.03, '4ad0ff', 120)): torus(r, .0026, (0, -.004, z), M('26304a')); torus(r, .0029, (0, -.004, z + .0004), E_(h), arc=a, rot=(0, 0, 90))
    label('4:51', .0185, (0, -.0045, z + .0016), E_(WHITE)); p = Print(); [p.line(a, b, .0011, z + .0034, M('dfeaf5')) for a, b in (((.03, .062), (.02, .044)), ((.02, .044), (.026, .03)), ((.02, .044), (.004, .038)), ((.026, .03), (.044, .022)))]; p.done()
with part('heat_station'):   # hot air station: a dial with a safe zone. The needle is separate
    w = M('e9edf3'); loft(.2, .15, .014, [(.003, 0, M('aab4c4')), (0, .004, w), (0, .0235, w), (.0025, .026, M(WHITE))], n=3); cyl(.058, .0016, (0, .004, .0262), M('8b97b0', 'metal'), n=40, bev=.0004); cyl(.0555, .0008, (0, .004, .0271), M(NAVY), n=40, bev=0); p = Print(); z = .0277
    for lo, hi, h in ((0, .5, '4a97f5'), (.5, .78, '5bf08a'), (.78, 1, 'ff5a4d')):   # 0 is far left, 1 far right, along the top
        n = max(3, int((hi - lo) * 24))
        for k in range(n): a0, a1 = [radians(210 - 240 * (lo + (hi - lo) * q / n)) for q in (k, k + 1)]; p.poly([(cos(a0) * .041, .004 + sin(a0) * .041), (cos(a1) * .041, .004 + sin(a1) * .041), (cos(a1) * .052, .004 + sin(a1) * .052), (cos(a0) * .052, .004 + sin(a0) * .052)][::-1], z, M(h, 'emit', .6))
    p.done(); label('SAFE', .0098, (.021, .0265, z), M('5bf08a', 'emit', .6)); label('HEAT', .0125, (0, -.034, z), M(WHITE)); [cyl(.0028, .001, (s * .088, -.062, .0264), M(c_, 'emit', 1.0), n=10, bev=0) for s, c_ in ((-1, '5bf08a'), (1, 'ffc22b'))]
with part('heat_needle'): p = Print(); p.poly([(.0, -.0028), (.046, 0), (.0, .0028)], .0012, M(WHITE)); p.done(); cyl(.0068, .003, (0, 0, .0006), M('ff5a4d'), n=16, bev=.0006)
with part('heat_gun'):   # nozzle towards -x, handle towards the player
    y_, y2, k = M(YEL), M('cf9417'), M('2b3447'); cyl(.0235, .075, (.018, 0, .024), y_, rot=(0, 90, 0), n=22, bev=.003); cyl(.0245, .007, (.036, 0, .024), k, rot=(0, 90, 0), n=22, bev=0); [box((.0016, .03, .0026), (.0562, 0, .015 + j * .006), k, bev=0) for j in range(4)]; cyl(.0135, .042, (-.038, 0, .024), M(SILVER, 'metal'), rot=(0, 90, 0), n=18, bev=.001); [torus(.0138, .0011, (-.03 - j * .007, 0, .024), M('8d97a8', 'metal'), rot=(0, 90, 0)) for j in range(4)]; cyl(.0095, .001, (-.0592, 0, .024), M(INK), rot=(0, 90, 0), n=14, bev=0)
    with grp((.028, -.05, .021), (0, 0, -8)): box((.029, .078, .028), (0, 0, 0), y_, bev=.006); box((.0305, .04, .012), (0, -.012, 0), k, bev=.003); box((.012, .02, .012), (-.018, .02, 0), M('e8483f'), bev=.003)
with part('heat_glow'): torus(.022, .0022, (0, 0, .004), M('ff9a3d', 'emit', 1.3)); torus(.012, .0016, (0, 0, .012), M('ffd45e', 'emit', 1.3))
