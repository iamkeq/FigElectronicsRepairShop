"""The bins on the workroom shelves, one color for each row. Run by store.py."""
for i_, c_ in enumerate((BLUE, '5ad08a', ACC, 'ff5a4d')):
    with part('stock_bin_%d' % i_):   # open front, facing -y, with a white label
        m = M(c_); w, d = .44, .34; box((w, d, .012), (0, 0, .008), m, bev=.003); box((w, .012, .19), (0, d / 2 - .006, .097), m, bev=.003); box((w, .014, .1), (0, -d / 2 + .007, .052), m, bev=.003)
        for s in (-1, 1): me = bpy.data.meshes.new('s'); x = s * (w / 2 - .006); p = [(-d / 2, 0), (d / 2, 0), (d / 2, .195), (-.02, .195), (-d / 2, .102)]; vs = [(x + q * .006, y, z) for q in (-1, 1) for y, z in p]; me.from_pydata(vs, [], [(4, 3, 2, 1, 0), (5, 6, 7, 8, 9)] + [(k, (k + 1) % 5, 5 + (k + 1) % 5, 5 + k) for k in range(5)]); fin(me, (0, 0, 0), (0, 0, 0), m)
        gem(w - .02, .094, .004, (0, -d / 2, .052), M(WHITE), cut=.004); box((w + .012, .02, .014), (0, d / 2 - .01, .198), M(DEEP), bev=.003)
