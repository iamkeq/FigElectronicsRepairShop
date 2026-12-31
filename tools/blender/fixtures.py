"""What fills the extra room in the bigger shops. Run by places.py, which sets place and X1.
Where these stand is also in scripts/world/places.gd, so people walk round them."""
def island(x, y, title, n):   # two glass cases back to back, with a sign hanging above
    with grp((x, y, 0), (0, 0, 0)):
        for s in (-1, 1):
            with grp((s * .25, 0, 0), (0, 0, 90 * s)):
                cabinet_B(2.0, .98, [.36, .68], None)
                for k, z in enumerate((.36, .68)): [goods(-.8 + i * .32, .02, z, i * 5 + n + k * 3 + (s > 0) * 2, .9, True) for i in range(6)]
        for i in range(4): goods(-.24 if i % 2 else .24, -.75 + i * .5, 1.04, i * 3 + n, 1.05)
        for s in (-1, 1): beam((0, s * .6, 2.62), (0, s * .6, 3.0), .008, .008, steel(), 6)
        gem(1.5, .34, .03, (.03, 0, 2.45), M(BLUE), rot=(0, 0, 90), cut=.05, rim=steel()); gem(1.5, .34, .03, (-.03, 0, 2.45), M(BLUE), rot=(0, 0, -90), cut=.05, rim=steel())
        [text(title, .19, (s * .063, 0, 2.46), lit(1.0), rot=(90, 0, 90 * s), ex=.004) for s in (-1, 1)]


def rug(x, y, w, d, c): stack([(0, w, d, .2, M(c)), (.008, w, d, .2, M(c)), (.0085, w - .16, d - .16, .14, M(WHITE)), (.01, w - .16, d - .16, .14, M(WHITE)), (.0105, w - .22, d - .22, .12, M(c)), (.012, w - .22, d - .22, .12, M(c))], (x, y, .002))


def poster(x, y, r, w, h, c, big, small):
    with grp((x, y, 1.72), (0, 0, r)):
        gem(w, h, .02, (0, 0, 0), M(c), cut=.03, rim=steel()); text(big, w * .17, (0, -.023, h * .12), M(WHITE), rot=(90, 0, 0), ex=.002); text(small, w * .062, (0, -.023, -h * .16), M(ACC), rot=(90, 0, 0), ex=.002); bolt(w * .16, (0, -.022, -h * .33), M(ACC), .004)


def tall_plant(x, y, seed):
    with grp((x, y, 0)):
        stack([(0, .34, .34, .09, M(BLUE)), (.5, .46, .46, .13, M(BLUE)), (.51, .48, .48, .135, M(WHITE)), (.55, .48, .48, .135, M(WHITE)), (.551, .4, .4, .11, M('4a3428'))])
        for i in range(11):
            a = i * 2.4 + seed; h = 1.0 + .55 * ((i * 5) % 7) / 7; o = .34 - .02 * i; tip = Vector((cos(a) * o, sin(a) * o, h)); pipe([Vector((0, 0, .5)), Vector((cos(a) * o * .3, sin(a) * o * .3, h * .8)), tip], .009, M('3f8a4c'), 5)
            d = Vector((cos(a), sin(a), 0)); side = Vector((-sin(a), cos(a), 0)); c = [tip, tip + d * .14 + side * .08 + Vector((0, 0, .05)), tip + d * .34 - Vector((0, 0, .06)), tip + d * .14 - side * .08 + Vector((0, 0, .05))]; m = M(['4fae5b', '3f9a50', '6cc26a'][i % 3]); quad(c, m); quad(c, m, True)


with part('fixtures'):
    for k, x in enumerate((5.3,) if place == 1 else (5.3, 8.8)): island(x, .3, ('PHONES + GAMES', 'MUSIC + CAMERAS')[k], k * 4 + place)
    # A second place for jobs to wait, right of the front rack
    for z in (1.5, 2.02)[:place]:
        stack([(z - .05, 1.72, .4, .012, steel()), (z - .03, 1.72, .4, .012, M(BLUE)), (z, 1.72, .4, .012, M(BLUE)), (z + .001, 1.68, .37, .01, M(WHITE)), (z + .004, 1.68, .37, .01, M(WHITE))], (2.74, 3.09, 0)); [bracket(2.74 + q, z - .05, 3.29, 2.95, steel(), .14, .012) for q in (-.7, 0, .7)]
    if place == 1:
        gem(1.0, .16, .012, (2.74, 3.3, 2.43), M(BLUE), cut=.01, rim=steel()); text('MORE REPAIRS', .085, (2.74, 3.286, 2.41), M(WHITE), rot=(90, 0, 0), ex=.003)
    else:   # no wall left above the top shelf, so the sign goes on its front edge
        gem(1.0, .11, .012, (2.74, 2.885, 2.0), M(BLUE), cut=.01, rim=steel()); text('MORE REPAIRS', .065, (2.74, 2.871, 1.985), M(WHITE), rot=(90, 0, 0), ex=.003)
    # The lounge at the back of the new wing
    rug(5.9, 5.75, 2.7, 1.7, BLUE)
    for x in ((4.36, X1 - .36) if place == 1 else (4.36, 7.45, X1 - .36)): tall_plant(x, 6.62, x)
    poster(4.0 + .02, 6.35, 90, .5, .7, 'ff5a4d', 'PLAY', 'while you wait'); poster(X1 - .02, 6.3, -90, .6, .8, '2f8f7a', 'TRADE IN', 'old for new')
    if place == 2:   # try-it-out gaming corner
        rug(8.9, 5.0, 2.5, 1.8, 'ff5a4d')
        with grp((8.9, 6.7, 0)): cabinet_B(2.2, .62, [.3], None); tv((0, .1, 1.32), (0, 0, 0), 1.7, 2); console((-.5, -.05, .68), WHITE, BLUE); controller((.35, -.1, .70), (0, 0, 20), 'ff5a4d'); controller((.65, -.08, .70), (0, 0, -15), ACC)
        for s, c in ((-1, '8a63e8'), (1, 'ffc22b')): carve(pad(.9, .9, .62, 2.3, lambda a, b, d, p: (p[0], p[1] - (.1 if d > .2 else 0), p[2] * (1 if b < 0 else .72))), .12, [M(c, 'fabric')], loc=(8.9 + s * .7, 5.0, .3), rot=(0, 0, 180 + s * 14), res=8, seed=s + 2)
with part('back_fixtures'):
    for z in (1.5, 2.02)[:place]:
        stack([(z - .05, 1.72, .4, .012, steel()), (z - .03, 1.72, .4, .012, M(BLUE)), (z, 1.72, .4, .012, M(BLUE)), (z + .001, 1.68, .37, .01, M(WHITE)), (z + .004, 1.68, .37, .01, M(WHITE))], (1.84, 6.79, 0)); [bracket(1.84 + q, z - .05, 6.99, 6.65, steel(), .14, .012) for q in (-.7, 0, .7)]
    with grp((1.84, 6.68, 0)):   # table under it
        fr = steel(); [box((.05, .05, .86), (s * .8, y, .43), fr, bev=.008) for s in (-1, 1) for y in (-.22, .22)]; stack([(.86, 1.76, .58, .02, M(ACC)), (.875, 1.76, .58, .02, M(WHITE)), (.91, 1.76, .58, .02, M(WHITE))]); box((1.6, .4, .03), (0, 0, .25), fr, bev=.005); carton((-.4, 0, .265), .5, .34, .26, 'c99b66', 'a87a48'); carton((.3, 0, .265), .42, .32, .3, 'd8ad78', 'a87a48'); [stack([(0, .2, .15, .015, M(c)), (.09, .24, .18, .018, M(c))], (.1 + k * .28, .06, .91)) for k, c in enumerate((BLUE, 'ff5a4d', ACC))]
