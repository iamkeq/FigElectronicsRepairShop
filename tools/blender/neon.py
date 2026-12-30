"""The shop's neon sign: glowing tubes on a dark board, with a fig whose two leaves overlap on one side of the stem.
Run after kit.py and forms.py."""


def neon_colors(): return [M(c, 'emit', e) for c, e in (('ff5fa8', 2.6), ('58dcff', 2.4), ('6dff9a', 2.0), ('b57bff', 2.6), ('ffd45a', 2.4), ('3b7cec', 2.0))]


def tube(pts, r, m, n=6): return pipe([Vector((x, y, z)) for x, y, z in pts], r, m, n)


def neon_text(t, size, x, z, m, r):
    o = text(t, size, (x, -.05, z), m, rot=(90, 0, 0), ex=0); o.data.fill_mode = 'NONE'; o.data.bevel_depth = r; o.data.bevel_resolution = 0; o.data.resolution_u = 3; o.data.space_character = 1.08; return o


def curve(pts, closed=False, k=6):
    """A smooth line through the points."""
    n = len(pts); out = []; at = lambda i: Vector(pts[i % n] if closed else pts[max(0, min(n - 1, i))])
    for i in range(n if closed else n - 1):
        a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
        for j in range(k): t = j / k; out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [at(0) if closed else at(n - 1)]


def within(p, poly):
    r = False
    for a, b in zip(poly, poly[1:] + poly[:1]):
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]: r = not r
    return r


def glow(pts, r, m, y=-.05, behind=()):
    """A neon tube that stops where a shape in front of it begins."""
    run = []
    for p in list(pts) + [None]:
        if p is not None and not any(within(p, q) for q in behind): run.append(p); continue
        if len(run) > 2: tube([(q[0], y, q[1]) for q in run], r, m, 6)
        run = []


# Fig leaf with its stalk at the origin, growing up: three big rounded lobes and two small ones.
SIDE = [(.0, .0), (.13, -.07), (.3, -.05), (.37, .07), (.3, .17), (.2, .2), (.33, .27), (.47, .4), (.45, .56), (.32, .6), (.2, .53), (.14, .47), (.17, .64), (.14, .84), (.0, 1.0)]
VEINS = [[(0, -.0), (0, .8)], [(0, .14), (.3, .46)], [(0, .14), (-.3, .46)]]


def neon_fig(gr, pu):
    """A plump fig with both leaves on the right of its stem, the front one overlapping the other."""
    def place(pts, s, turn, at):
        c, d = cos(radians(turn)), sin(radians(turn)); return [Vector((at[0] + (x * c + z * d) * s, at[1] + (z * c - x * d) * s)) for x, z in pts]
    outline = curve(SIDE + [(-x, z) for x, z in SIDE[-2:0:-1]], True, 4); c = -.9
    leaves = [(.35, 104, (c + .125, .07)), (.325, 48, (c + .1, .13))]; front, back = [place(outline, *q) for q in leaves]
    half = [(.028, .06), (.06, -.02), (.135, -.1), (.182, -.205), (.155, -.305), (.075, -.355)]
    body = [Vector((x + c, z)) for x, z in curve([(-x, z) for x, z in half] + [(0, -.365)] + half[::-1])]
    glow(front, .0085, gr, -.064); glow(back, .0085, gr, -.046, (front,)); glow(body, .012, pu, -.05, (front,))
    for q, y, hide in ((leaves[0], -.058, ()), (leaves[1], -.044, (front,))):
        for v in VEINS: glow(curve(place(v, *q), k=16), .0052, gr, y, hide)
        glow(curve([(c + .012, .1), q[2]], k=8), .0075, gr, y, hide)
    glow(curve([(c, .05), (c + .002, .14), (c - .04, .25)]), .013, gr)
    for x in (-.07, .0, .07): glow(curve([(c + x * .6, -.07 - abs(x) * .3), (c + x * 1.15, -.19), (c + x * .9, -.295)]), .006, pu, -.05, (front,))


def neon_sign():
    """The shop sign, 2.4 wide and 1 high with its middle at the origin, facing -y."""
    pk, cy, gr, pu, ye, bl = neon_colors()
    gem(2.4, 1.0, .035, (0, 0, 0), M('141b2d'), cut=.09, rim=M('33405c', 'metal'))
    neon_text('FIG TREE', .4, .34, .16, pk, .011); neon_text('ELECTRONICS REPAIR', .152, .32, -.25, cy, .0062)
    tube([(-.36, -.05, -.08), (1.05, -.05, -.08)], .008, ye)
    neon_fig(gr, pu)
    rim = [(-1.12, -.36), (-1.06, -.42), (1.06, -.42), (1.12, -.36), (1.12, .36), (1.06, .42), (-1.06, .42), (-1.12, .36)]; tube([(x, -.045, z) for x, z in rim + rim[:1]], .008, bl)
    for x in (-1.0, 0, 1.0): [cyl(.014, .03, (x, -.03, z), steel(), rot=(90, 0, 0), n=8) for z in (-.42, .42)]


def neon_board():
    """The long name board over the window, 2.9 wide and .36 high."""
    pk, cy, gr, pu, ye, bl = neon_colors()
    gem(2.9, .36, .03, (0, 0, 0), M('141b2d'), cut=.05, rim=M('33405c', 'metal'))
    with grp((-.87, -.018, 0), (0, 0, 0), .34): neon_fig(gr, pu)
    neon_text('FIG TREE', .21, -.5, 0, pk, .006); neon_text('ELECTRONICS REPAIR', .15, .66, 0, cy, .005)
    rim = [(-1.41, -.12), (-1.38, -.15), (1.38, -.15), (1.41, -.12), (1.41, .12), (1.38, .15), (-1.38, .15), (-1.41, .12)]; tube([(x, -.036, z) for x, z in rim + rim[:1]], .0055, bl)
