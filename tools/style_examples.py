import bpy, bmesh, math, random, sys, os
from math import pi, sin, cos, radians
from mathutils import Vector, Matrix, Euler
ST=sys.argv[sys.argv.index('--')+1]; OUT=sys.argv[sys.argv.index('--')+2]
OPT=sys.argv[sys.argv.index('--')+3:]            # shots, 'draft'
random.seed(4)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene; col=sc.collection
A,B,C=ST=='A',ST=='B',ST=='C'
P={'A':dict(main='1f63d8',main2='174a9f',acc='ffc22b',wall='eef1f5',floor='eceff3',trim='c9d1dc',dark='2a3142',mat='24324f',body='3c465c'),
   'B':dict(main='2fb5b0',main2='23908f',acc='ff8a6b',wall='fff3e6',floor='f7f2ec',trim='e4dbd2',dark='4a4668',mat='7468c4',body='7f86b8'),
   'C':dict(main='1a2330',main2='123f8c',acc='2f8bff',wall='e8eaec',floor='e4e6e8',trim='b9bec4',dark='15171b',mat='23272d',body='2a2d33')}[ST]
def lin(h):
    if not isinstance(h,str): return h
    c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c]
_m={}
WHO=os.environ.get('WHO','Customer_hoodie')
def M(h,kind='plastic',e=1.0):
    h=P.get(h,h); k=(h,kind,e)
    if k in _m: return _m[k]
    m=bpy.data.materials.new(str(k)); m.use_nodes=True; nt=m.node_tree
    b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'); c=lin(h)
    s=lambda n,v: b.inputs[n].__setattr__('default_value',v)
    s('Base Color',(*c,1))
    if kind=='emit':
        s('Base Color',(0,0,0,1)); s('Emission Color',(*c,1)); s('Emission Strength',e); s('Roughness',.25 if C else .5)
    elif kind=='glass':
        s('Base Color',(.25,.4,.45,1)); s('Alpha',.07); s('Roughness',.03); s('Coat Weight',.6 if not A else .2)
        m.surface_render_method='BLENDED' if hasattr(m,'surface_render_method') else None
    else:
        r=dict(plastic=(.62,.36,.42),gloss=(.35,.16,.12),metal=(.45,.3,.27),fabric=(.95,.75,.92),skin=(.8,.5,.48),rubber=(.85,.6,.7),floor=(.32,.2,.055),wall=(.85,.7,.75))[kind]['ABC'.index(ST)]
        s('Roughness',r)
        if kind=='metal': s('Metallic',.35 if A else .25 if B else 1.0)
        if B: s('Coat Weight',.25 if kind in('plastic','gloss','metal') else 0); s('Coat Roughness',.2)
        if kind=='skin' or (B and kind in('plastic','fabric')):
            s('Subsurface Weight',.18 if kind=='skin' else .06); s('Subsurface Radius',(.03,.012,.008)); s('Subsurface Scale',.6)
        if B and kind=='fabric': s('Sheen Weight',.4)
        if C and kind in('plastic','metal','fabric','rubber','skin','wall'):
            n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=dict(fabric=420,skin=160,wall=60).get(kind,900)
            tc=nt.nodes.new('ShaderNodeTexCoord'); nt.links.new(tc.outputs['Object'],n.inputs['Vector'])
            bp=nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=dict(fabric=.5,skin=.12,wall=.05,rubber=.25).get(kind,.05); bp.inputs['Distance'].default_value=.002
            nt.links.new(n.outputs[0],bp.inputs['Height']); nt.links.new(bp.outputs['Normal'],b.inputs['Normal'])
            if kind=='fabric': s('Sheen Weight',.3)
    _m[k]=m; return m
G=[None]
class grp:
    def __init__(s,loc=(0,0,0),rot=(0,0,0),scale=1):
        s.e=bpy.data.objects.new('g',None); col.objects.link(s.e); s.e.parent=G[-1]; s.e.location=loc; s.e.rotation_euler=[radians(a) for a in rot]; s.e.scale=(scale,)*3
    def __enter__(s): G.append(s.e); return s.e
    def __exit__(s,*a): G.pop()
def fin(me,loc,rot,mat,bev=0,smooth=None,seg=None,angle=40):
    o=bpy.data.objects.new('o',me); col.objects.link(o); o.parent=G[-1]; o.location=loc; o.rotation_euler=[radians(a) for a in rot]
    if mat: me.materials.append(mat)
    sm=(not A) if smooth is None else smooth
    if bev>0:
        m=o.modifiers.new('b','BEVEL'); m.width=bev; m.segments=seg or (1 if A else 5 if B else 3); m.limit_method='ANGLE'; m.angle_limit=radians(angle); m.harden_normals=C
    if sm: me.shade_smooth()
    else: me.shade_flat()
    return o
def box(s,loc=(0,0,0),mat=None,bev=None,rot=(0,0,0)):
    me=bpy.data.meshes.new('b'); bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
    for v in bm.verts: v.co=Vector((v.co.x*s[0],v.co.y*s[1],v.co.z*s[2]))
    bm.to_mesh(me); bm.free()
    mn=min(s); d=mn*(.12 if A else .36 if B else .08)
    d=min(d,.02 if A else .05 if B else .006) if bev is None else bev
    return fin(me,loc,rot,mat,min(d,mn*.49))
def rbox(w,d,h,r,loc,mat,rot=(0,0,0),bev=None):
    """Rounded-corner slab lying flat, base centre at loc."""
    n=2 if A else 10; pts=[]
    if B: r*=1.35
    r=min(r,w/2*.99,d/2*.99)
    for cx,cy,a0 in((w/2-r,d/2-r,0),(-w/2+r,d/2-r,90),(-w/2+r,-d/2+r,180),(w/2-r,-d/2+r,270)):
        for i in range(n+1):
            a=radians(a0+90*i/n); pts.append((cx+r*cos(a),cy+r*sin(a)))
    me=bpy.data.meshes.new('r'); bm=bmesh.new()
    f=bm.faces.new([bm.verts.new((x,y,0)) for x,y in pts]); ex=bmesh.ops.extrude_face_region(bm,geom=[f])
    for v in ex['geom']:
        if isinstance(v,bmesh.types.BMVert): v.co.z=h
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(me); bm.free()
    return fin(me,loc,rot,mat,h*(.2 if A else .42 if B else .16) if bev is None else bev,angle=50)
def cyl(r,h,loc=(0,0,0),mat=None,rot=(0,0,0),r2=None,bev=None,n=None):
    me=bpy.data.meshes.new('c'); bm=bmesh.new(); bmesh.ops.create_cone(bm,cap_ends=True,segments=n or (12 if A else 40),radius1=r,radius2=r if r2 is None else r2,depth=h); bm.to_mesh(me); bm.free()
    return fin(me,loc,rot,mat,min(r,h)*(.12 if A else .35 if B else .1) if bev is None else bev,angle=50)
def ball(r,loc,mat,scale=(1,1,1),rot=(0,0,0),sub=None):
    me=bpy.data.meshes.new('s'); bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub or (2 if A else 5),radius=r)
    for v in bm.verts: v.co=Vector([v.co[i]*scale[i] for i in range(3)])
    bm.to_mesh(me); bm.free(); return fin(me,loc,rot,mat)
def torus(R,r,loc,mat,rot=(0,0,0),arc=360):
    n=14 if A else 56; k=6 if A else 18; me=bpy.data.meshes.new('t'); vs=[];fs=[]; full=arc==360
    N=n if full else n+1
    for i in range(N):
        a=radians(arc*i/n)
        for j in range(k):
            b=2*pi*j/k; vs.append(((R+r*cos(b))*cos(a),(R+r*cos(b))*sin(a),r*sin(b)))
    for i in range(n):
        for j in range(k):
            i2=(i+1)%N; j2=(j+1)%k; fs.append((i*k+j,i2*k+j,i2*k+j2,i*k+j2))
    me.from_pydata(vs,[],fs); return fin(me,loc,rot,mat)
def wire(pts,r,mat):
    cu=bpy.data.curves.new('w','CURVE'); cu.dimensions='3D'; cu.bevel_depth=r; cu.bevel_resolution=0 if A else 4; cu.resolution_u=3 if A else 12
    sp=cu.splines.new('BEZIER'); sp.bezier_points.add(len(pts)-1)
    for p,q in zip(sp.bezier_points,pts): p.co=q; p.handle_left_type=p.handle_right_type='AUTO'
    o=bpy.data.objects.new('w',cu); col.objects.link(o); o.parent=G[-1]; cu.materials.append(mat); return o
FONT=bpy.data.fonts.load('C:/Windows/Fonts/%s'%('segoeuib.ttf' if not A else 'arialbd.ttf'))
def text(t,size,loc,mat,rot=(0,0,0),ex=0.0005,al='CENTER'):
    cu=bpy.data.curves.new('t','FONT'); cu.body=t; cu.size=size; cu.font=FONT; cu.align_x=al; cu.align_y='CENTER'; cu.extrude=ex
    o=bpy.data.objects.new('t',cu); col.objects.link(o); o.parent=G[-1]; o.location=loc; o.rotation_euler=[radians(a) for a in rot]; cu.materials.append(mat); return o
def tri(pts,z,mat):
    me=bpy.data.meshes.new('p'); me.from_pydata([(x,y,z) for x,y in pts],[],[tuple(range(len(pts)))]); return fin(me,(0,0,0),(0,0,0),mat,smooth=False)
def picture(w,h,kind=0,e=1.6):
    """A lit screen image lying in local xy, built from flat shapes."""
    pal=[('2b2f8f','ff8f5a','ffd76a','6b3fa0','3b2470'),('0f6fc4','8fdcff','ffffff','2fb36a','1c7f52'),('14203c','35c7ff','ff4f8b','7a5cff','2b3f78')][kind%3]
    q=lambda x0,y0,x1,y1:[(x0*w,y0*h),(x1*w,y0*h),(x1*w,y1*h),(x0*w,y1*h)]
    z=.0004
    tri(q(-.5,-.5,.5,.5),0,M(pal[0],'emit',e))
    if kind%3==2:
        tri(q(-.5,-.5,-.34,.5),z,M(pal[4],'emit',e))
        for i in range(4): tri(q(-.47,.3-i*.16,-.37,.39-i*.16),z*2,M(pal[1+i%3],'emit',e))
        for i in range(9): hh=.12+.38*abs(sin(i*1.7+1)); tri(q(-.27+i*.08,-.36,-.215+i*.08,-.36+hh),z,M(pal[1+i%3],'emit',e))
        tri(q(-.27,.26,.42,.4),z,M(pal[4],'emit',e))
    else:
        tri(q(-.5,-.2,.5,.12),z,M(pal[1],'emit',e*.8))
        r=.17*h; tri([(.18*w+r*cos(a*pi/12),.12*h+r*sin(a*pi/12)) for a in range(24)],z*2,M(pal[2],'emit',e*1.3))
        tri([(-.5*w,-.25*h),(-.22*w,.2*h),(-.02*w,-.12*h),(.16*w,.02*h),(.5*w,-.22*h),(.5*w,-.5*h),(-.5*w,-.5*h)],z*3,M(pal[3],'emit',e*.8))
        tri([(-.5*w,-.5*h),(-.5*w,-.32*h),(-.1*w,-.22*h),(.2*w,-.33*h),(.5*w,-.18*h),(.5*w,-.5*h)],z*4,M(pal[4],'emit',e*.8))
# ---------------------------------------------------------------- devices
def chips(n,x0,y0,x1,y1,z,cols=('1b1d22','30343c','8d949e')):
    for i in range(n if not B else n//2):
        w=random.uniform(.004,.011)*(1.4 if B else 1); d=random.uniform(.004,.009)*(1.4 if B else 1)
        box((w,d,.003),(random.uniform(x0,x1),random.uniform(y0,y1),z),M(random.choice(cols)))
def screw(x,y,z,r=.0028):
    cyl(r,.0016,(x,y,z),M('c9ced6','metal')); 
    for a in (0,90): box((r*1.5,r*.34,.0006),(x,y,z+.0009),M('3a3f48'),bev=0,rot=(0,0,a+20))
def phone_open(loc,rot):
    with grp(loc,rot,1.45):
        rbox(.076,.158,.0085,.012,(0,0,0),M('main2' if not C else '3b4a63','metal'))
        rbox(.070,.152,.001,.010,(0,0,.0082),M('23262d' if not B else '4a4668'))
        rbox(.036,.082,.0035,.003,(.012,-.018,.009),M('30343d' if not B else '5f5a8c'),bev=.0008)
        rbox(.030,.034,.0004,.002,(.012,-.028,.0126),M('acc'),bev=0)
        text('3.8V  15Wh',.0052,(.012,-.022,.0132),M('1b1d22')); text('Li-ion',.0072,(.012,-.032,.0132),M('1b1d22'))
        rbox(.022,.112,.0016,.002,(-.021,.002,.009),M('1f7a4d' if not B else '35b57c'),bev=.0003)
        rbox(.062,.03,.0016,.002,(0,.053,.009),M('1f7a4d' if not B else '35b57c'),bev=.0003)
        chips(26 if C else 12,-.028,-.045,-.014,.04,.0118)
        chips(12 if C else 5,.0,.044,.026,.062,.0118)
        rbox(.013,.014,.002,.001,(-.021,.018,.0106),M('c9ced6','metal')); rbox(.013,.02,.002,.001,(-.021,-.012,.0106),M('c9ced6','metal'))
        for x,y in((-.022,.058),(-.022,.042)):
            cyl(.0075,.005,(x,y,.012),M('15171b')); cyl(.0048,.0056,(x,y,.0125),M('2b57a8','gloss')); ball(.0016,(x-.001,y+.001,.0152),M('ffffff','emit',1))
        rbox(.05,.012,.003,.002,(0,-.068,.009),M('8d949e','metal')); 
        for i in range(6): cyl(.0012,.0034,(-.016+i*.0065,-.068,.0106),M('15171b'),n=8)
        box((.014,.007,.0014),(.0,.026,.0128),M('e0a63c','metal')); wire([(-.012,.026,.0125),(.0,.027,.014),(.013,.024,.0125)],.0009,M('acc'))
        for x,y in((-.031,.071),(.031,.071),(-.031,-.071),(.031,-.071),(.031,.036),(-.031,-.052)): screw(x,y,.0098)
def phone_screen(loc,rot):
    with grp(loc,rot,1.45):
        rbox(.074,.156,.0024,.011,(0,0,0),M('15171b','gloss')); 
        with grp((0,0,.0026)):
            rbox(.069,.150,.0002,.009,(0,0,0),M('1c2333','gloss'),bev=0)
            for i in range(4):
                for j in range(3): rbox(.012,.012,.0002,.003,(-.022+i*.0147,.035-j*.02,.0003),M(['ff6b5a','35c7ff','ffc22b','5ad08a','a07aff'][(i+j*2)%5],'emit',.75),bev=0)
            c=Vector((.014,-.032)); wh=M('eef6ff','emit',.9)
            for i in range(11):
                a=i*2*pi/11+random.uniform(-.2,.2); p=c.copy(); L=random.uniform(.02,.05)
                for s in range(3):
                    q=p+Vector((cos(a),sin(a)))*L/3; q.x=max(-.034,min(.034,q.x)); q.y=max(-.074,min(.074,q.y)); d=(q-p)
                    if d.length>1e-4: box((d.length,.0007*(1.6 if B else 1),.0002),((p.x+q.x)/2,(p.y+q.y)/2,.0006),wh,bev=0,rot=(0,0,math.degrees(math.atan2(d.y,d.x))))
                    p=q; a+=random.uniform(-.5,.5)
            for r in(.007,.014): 
                n=9; pr=None
                for i in range(n+1):
                    a=i*2*pi/n; q=c+Vector((cos(a),sin(a)))*r*(1+.25*sin(i*2.4))
                    if pr is not None and i%4: d=q-pr; box((d.length,.0005,.0002),((pr.x+q.x)/2,(pr.y+q.y)/2,.0006),wh,bev=0,rot=(0,0,math.degrees(math.atan2(d.y,d.x))))
                    pr=q
def handheld(loc,rot):
    with grp(loc,rot,1.25):
        rbox(.15,.106,.016,.006,(0,0,0),M('2b2f3a' if not B else 'f4efe9'))
        for s,c in((-1,'ffc22b' if A else '5fd0c5' if B else 'e8ebee'),(1,'ffc22b' if A else 'ff8a6b' if B else 'e8ebee')):
            rbox(.05,.106,.019,.024,(s*.092,0,-.001),M(c)); 
            rbox(.034,.01,.008,.004,(s*.094,.052,.01),M('dark'))
            y=.024 if s<0 else -.014
            cyl(.0125,.002,(s*.092,y,.0185),M('dark')); cyl(.006,.009,(s*.092,y,.022),M('dark')); cyl(.0098,.004,(s*.092,y,.027),M('3a3f4c' if not B else '6a668c','rubber')); torus(.0085,.0011,(s*.092,y,.0292),M('5a6070' if not B else '8d89b4'))
            for i in range(5): box((.012,.0012,.0004),(s*.09,-.042-.0+i*.0022,.0182),M('dark'),bev=0)
        for (dx,dy),c in zip(((.011,0),(0,.011),(-.011,0),(0,-.011)),('ff5a4d','35c7ff','5ad08a','ffc22b')): cyl(.0052,.004,(.092+dx,.024+dy,.0195),M(c if not C else '22252b','gloss')); 
        for (dx,dy),t in zip(((.011,0),(0,.011),(-.011,0),(0,-.011)),'AXYB'): text(t,.0058,(.092+dx,.024+dy,.0217),M('ffffff'))
        box((.026,.0085,.004),(-.092,-.014,.0195),M('dark')); box((.0085,.026,.004),(-.092,-.014,.0195),M('dark'))
        rbox(.142,.09,.001,.004,(0,0,.0158),M('0c0d10','gloss'))
        with grp((0,0,.0171)): picture(.128,.076,0,1.3)
        cyl(.003,.002,(-.079,.042,.0185),M('ffffff')); cyl(.003,.002,(.079,.042,.0185),M('ffffff'))
        for x in(-.05,.05): rbox(.018,.006,.004,.002,(x,.052,.007),M('dark'))
def laptop(loc,rot,kind=2,detail=True):
    with grp(loc,rot):
        body='9aa3b0' if not B else 'cfd4ee'
        rbox(.34,.235,.014,.012,(0,0,0),M(body,'metal'))
        rbox(.30,.105,.0008,.004,(0,.045,.0137),M('dark'),bev=0)
        if detail:
            for r in range(5):
                n=[14,13,13,12,8][r]; 
                for i in range(n):
                    w=.292/n; box((w*.84,.0165,.004),(-.146+w*(i+.5),.0865-r*.0205,.0158),M('30343d' if (i+r)%9 else 'acc'),bev=.0008 if not B else .0018)
        rbox(.105,.066,.0006,.005,(0,-.062,.0138),M('b7bfca' if not B else 'e4e7f7','metal'),bev=0)
        for s in(-1,1):
            for i in range(3): box((.009,.004,.003),(s*.171,-.0+i*.025+.02,.007),M('15171b'),bev=0)
        cyl(.005,.28,(0,.119,.0125),M('dark'),rot=(0,90,0))
        with grp((0,.121,.014),(108,0,0)):
            rbox(.34,.22,.0065,.012,(0,.112,-.006),M(body,'metal')); rbox(.332,.212,.001,.010,(0,.112,.0004),M('101216','gloss'),bev=0)
            with grp((0,.114,.0018)): picture(.312,.186,kind,1.25)
            cyl(.0018,.0006,(0,.2125,.0016),M('2b57a8','gloss'))
def fan(loc,rot,r,c,e=2.2):
    with grp(loc,rot):
        rbox(r*2.12,r*2.12,.024,.008,(0,0,-.012),M('22252d' if not B else '5a5680')); cyl(r*.97,.025,(0,0,0),M('0f1116'),bev=0)
        torus(r*.93,.0035,(0,0,.0125),M(c,'emit',e))
        for i in range(7):
            with grp((0,0,.0135),(0,0,i*360/7)): box((r*.6,r*.36,.0018),(r*.56,0,0),M(c,'emit',.35),bev=.0004,rot=(18,0,22))
        cyl(r*.3,.006,(0,0,.014),M('2a2e38' if not B else '6a668c'))
def pc(loc,rot):
    W,D,H=.21,.43,.44
    with grp(loc,rot):   # open side faces -y ; x along depth
        sh=M('dark' if not B else 'f4efe9','metal' if C else 'plastic'); inn=M('1b1f29' if not B else '544f7c')
        t=.012
        box((D,.008,H),(0,W/2,H/2+.02),inn); box((D,W,t),(0,0,.026),sh); box((D,W,t),(0,0,H+.014),sh)
        box((t,W,H),(D/2,0,H/2+.02),sh); box((t,W,H),(-D/2,0,H/2+.02),sh)
        for x in(-1,1):
            for y in(-1,1): box((.05,.03,.02),(x*D*.38,y*W*.33,.01),M('dark'))
        box((D-.03,W-.02,.085),(0,.004,.074),M('262b37' if not B else '6a668c')); 
        text('FIG  650W',.024,(-.1,-W/2+.005,.078),M('acc'),rot=(90,0,0))
        with grp((-.045,W/2-.008,.275),(90,0,0)):  # motherboard, z toward viewer
            rbox(.265,.27,.004,.004,(0,0,0),M('1c5a45' if A else '3f8f86' if B else '14181f'),bev=.0006)
            chips(40 if C else 16,-.12,-.125,.12,-.02,.006,('2a2e38','8d949e','d9b25a')); 
            for i in range(5 if not B else 3): cyl(.0055,.012,(-.115+i*.017,.118,.01),M('c9ced6','metal'))
            box((.03,.1,.03),(-.112,.05,.018),M('8d949e','metal')); 
            for i in range(6): box((.032,.004,.032),(-.112,.012+i*.0155,.019),M('5b6370','metal'),bev=.0005)
            fan((-.03,.052,.062),(0,0,0),.048,'35c7ff')
            for i in range(9 if not B else 6): box((.092,.092,.0022 if not B else .0035),(-.03,.052,.012+i*.0045*(1 if not B else 1.5)),M('c9ced6','metal'),bev=.0003)
            for i in range(4):
                box((.006,.118,.03),(.045+i*.013,.052,.019),M('2a2e38' if i%2 else '3a4152')); box((.0066,.118,.007),(.045+i*.013,.052,.037),M(['ff4f8b','a07aff','35c7ff','5ad08a'][i],'emit',2.2))
            box((.012,.05,.012),(.118,.02,.01),M('e9ecf0'))
            for i in range(2): box((.13,.007,.01),(-.03,-.085-i*.025,.008),M('8d949e','metal'))
        with grp((-.055,-.012,.205)):  # graphics card
            box((.27,.125,.045),(0,0,0),M('main' if not C else '23262d')); box((.274,.128,.008),(0,0,.024),M('8d949e','metal'))
            box((.255,.003,.012),(0,-.0635,.006),M('acc','emit',1.6)); text('FIG GPU',.02,(-.05,-.0655,-.011),M('ffffff'),rot=(90,0,0))
            for x in(-.08,.0,.08): cyl(.036,.004,(x,0,-.024),M('15171b')); 
        for i in range(3): fan((D/2-.03,.0,.165+i*.118),(0,-90,0),.053,['a07aff','ff4f8b','35c7ff'][i])
        for i in range(5):
            c=['ff5a4d','ffc22b','15171b','35a7ff','15171b'][i]; wire([(.09+i*.006,.0,.118),(.13+i*.004,-.02,.17+i*.012),(.118,.06,.25+i*.02),(.075,.085,.262+i*.014)],.0027 if not B else .0042,M(c))
        wire([(.02,-.0,.118),(.05,-.055,.15),(.07,-.05,.2),(.06,-.03,.225)],.004 if not B else .006,M('15171b'))
        for x in(-.18,.18): cyl(.004,.004,(x,-W/2-.002,H+.014),M('c9ced6','metal'),rot=(90,0,0))
        text('POWER',.0001,(0,0,0),sh); cyl(.008,.004,(D/2-.03,-.05,H+.021),M('35c7ff','emit',2))
def controller(loc,rot,c='ffffff'):
    with grp(loc,rot,1.0):
        me=bpy.data.metaballs.new('mb'); me.resolution=me.render_resolution=.0035 if not A else .0125; me.threshold=.3
        o=bpy.data.objects.new('mb%d'%random.randint(0,99999),me); col.objects.link(o)
        for x,y,z,r in((-.03,0,.02,.036),(0,0,.02,.034),(.03,0,.02,.036),(-.052,-.004,.019,.036),(.052,-.004,.019,.036),(-.066,-.036,.016,.027),(.066,-.036,.016,.027),(-.07,-.056,.014,.022),(.07,-.056,.014,.022)):
            e=me.elements.new(); e.co=(x,y,z); e.radius=r
        bpy.context.view_layer.update(); d=bpy.context.evaluated_depsgraph_get(); m=bpy.data.meshes.new_from_object(o.evaluated_get(d)); bpy.data.objects.remove(o)
        m.materials.clear(); zz=max(v.co.z for v in m.vertices)
        fin(m,(0,0,0),(0,0,0),M(c))
        z=zz-.002
        for x,y in((-.048,.012),(.026,-.014)): cyl(.0125,.004,(x,y,z),M('dark')); cyl(.0085,.008,(x,y,z+.005),M('3a3f4c','rubber'))
        for (dx,dy),k in zip(((.01,0),(0,.01),(-.01,0),(0,-.01)),('ff5a4d','ffc22b','35a7ff','5ad08a')): cyl(.0048,.005,(.05+dx,.012+dy,z),M(k,'gloss'))
        box((.022,.0075,.005),(-.026,-.014,z),M('dark')); box((.0075,.022,.005),(-.026,-.014,z),M('dark')); cyl(.006,.003,(0,.014,z+.001),M('main','emit',1.5))
def headphones(loc,rot=(0,0,0),c='main',s=1):
    with grp(loc,rot,s):
        torus(.082,.008,(0,0,.1),M('dark'),rot=(90,0,0),arc=180); torus(.079,.006,(0,0,.1),M(c),rot=(90,0,0),arc=180)
        for x in(-1,1): cyl(.036,.026,(x*.083,0,.085),M(c),rot=(0,90,0)); cyl(.034,.018,(x*.066,0,.085),M('dark','rubber'),rot=(0,90,0)); cyl(.018,.004,(x*.0975,0,.085),M('c9ced6','metal'),rot=(0,90,0))
def speaker(loc,c='dark',s=1,rot=(0,0,0)):
    with grp(loc,rot,s):
        box((.13,.12,.22),(0,0,.11),M(c)); 
        for z,r in((.075,.05),(.17,.028)): torus(r,.005,(0,-.061,z),M('8d949e','metal'),rot=(90,0,0)); cyl(r*.95,.006,(0,-.06,z),M('30343d'),rot=(90,0,0)); ball(r*.4,(0,-.06,z),M('8d949e','metal'),scale=(1,.5,1))
def carton(loc,w,d,h,c,c2,label=''):
    with grp(loc):
        box((w,d,h),(0,0,h/2),M(c),bev=.004); box((w*1.004,d*1.004,h*.2),(0,0,h*.16),M(c2),bev=0); box((w*.7,.002,h*.42),(0,-d/2-.001,h*.56),M('ffffff'),bev=0)
        ball(min(w,h)*.15,(0,-d/2-.002,h*.56),M(c2),scale=(1,.12,1)); 
        if label: text(label,h*.13,(0,-d/2-.004,h*.17),M('ffffff'),rot=(90,0,0))
def screwdriver(loc,rot,c):
    with grp(loc,rot):
        cyl(.011,.085,(0,0,0),M(c),rot=(0,90,0)); cyl(.0085,.02,(.05,0,0),M('dark'),rot=(0,90,0),r2=.005); cyl(.0032,.085,(.1,0,0),M('c9ced6','metal'),rot=(0,90,0))
        if not A: [box((.07,.002,.003),(-.0,.0108*cos(a),.0108*sin(a)),M('dark'),bev=0) for a in(0,1.05,2.1,3.14,4.2,5.2)]
# ---------------------------------------------------------------- customer
def customer(who,loc,face,reach=True):
    before=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','people',who+'.glb'))
    new=[o for o in bpy.data.objects if o not in before]
    for o in [o for o in new if o.name.startswith('Icosphere')]: bpy.data.objects.remove(o); 
    new=[o for o in bpy.data.objects if o not in before]
    arm=next(o for o in new if o.type=='ARMATURE'); me=next(o for o in new if o.type=='MESH')
    if arm.animation_data: arm.animation_data_clear()
    for pb in arm.pose.bones: pb.matrix_basis=Matrix()
    top=next((o for o in new if o.parent is None),arm); top.rotation_mode='XYZ'; top.location=loc; top.rotation_euler=(0,0,radians(face))
    if B: top.scale=(1,1,.93)
    bpy.context.view_layer.update()
    def turn(n,axis,deg):
        pb=arm.pose.bones.get(n)
        if not pb: return
        p=pb.head.copy(); pb.matrix=Matrix.Translation(p)@Matrix.Rotation(radians(deg),4,axis)@Matrix.Translation(-p)@pb.matrix; bpy.context.view_layer.update()
    if reach:
        for s,k in(('L',1),('R',.85)): turn('upper_arm.'+s,'X',-24*k); turn('forearm.'+s,'X',-58*k)
        turn('head','X',7); turn('head','Z',6)
    kinds={}
    for sl in me.material_slots:
        h=sl.material.name.split('.')[0][1:]
        sl.material=M(h,'skin' if h in SKIN else 'fabric')
    hv=me.vertex_groups['head'].index
    for mi,sl in enumerate(me.material_slots):
        ps=[me.data.vertices[v].co for p in me.data.polygons if p.material_index==mi for v in p.vertices if any(g.group==hv and g.weight>.5 for g in me.data.vertices[v].groups)]
        if ps: print('HM',who,sl.material.name[:16],len(ps),[[round(f(p[i] for p in ps),3) for i in range(3)] for f in (min,max)])
    print(who,'headbone',arm.data.bones['head'].head_local, 'dims',me.dimensions)
    main=who==WHO
    if not A or main:
        bm=bmesh.new(); bm.from_mesh(me.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0004)
        if B or main:
            dl=bm.verts.layers.deform.active; zc=arm.data.bones['head'].head_local.z
            kill=[v for v in bm.verts if v[dl].get(hv,0)>.5]; print('head verts',len(kill),min(v.co.z for v in kill),max(v.co.z for v in kill)); bmesh.ops.delete(bm,geom=kill,context='VERTS')
        bm.to_mesh(me.data); bm.free()
        if not A: me.data.shade_smooth(); m=me.modifiers.new('s','SUBSURF'); m.levels=m.render_levels=2
    if B or main:
        w=arm.matrix_world@arm.pose.bones['head'].head
        e=bpy.data.objects.new('h',None); col.objects.link(e); G.append(e); e.location=w; e.rotation_euler=(radians(4),0,radians(face)); e.scale=((1.0 if B else 1.13),)*3
        (toon if B else sculpt)(who); G.pop()
    return me
SKIN={'b8605c','a8704a','926140','f1c7a5','e3ad86','764932','cd9663a','d9663a'}-{'d9663a'}
LOOK={'Customer_hoodie':('a8704a','2a1a15',False,True),'Customer_student':('f1c7a5','2a2430',True,False),'Customer_sundress':('e3ad86','8a4a28',True,False)}
def toon(who):
    sk,hr,long_,beard=LOOK.get(who,LOOK['Customer_hoodie']); S=M(sk,'skin'); Hr=M(hr,'fabric'); f=-1   # face looks along -y
    cyl(.052,.1,(0,0,.02),S)
    ball(.152,(0,0,.185),S,scale=(1,.94,1.08)); ball(.118,(0,f*.022,.115),S,scale=(1.05,.95,.8))
    for x in(-1,1):
        ball(.034,(x*.15,.008,.17),S,scale=(.5,.8,1.1))
        ball(.041,(x*.056,f*.124,.196),M('ffffff','gloss'),scale=(.9,.5,1.15)); ball(.026,(x*.053,f*.1365,.195),M('5a3a22' if beard else '2f7a5a','gloss'),scale=(.95,.42,1.1)); ball(.0165,(x*.052,f*.1445,.195),M('15100e','gloss'),scale=(1,.35,1.1)); ball(.0062,(x*.052-.007,f*.150,.205),M('ffffff','emit',1.5))
        with grp((x*.058,f*.136,.257),(0,x*-8,0)): ball(.034,(0,0,0),Hr,scale=(1,.3,.26))
        ball(.03,(x*.088,f*.112,.135),M('f08a78','skin'),scale=(1,.3,.75))
    ball(.0235,(0,f*.155,.158),S,scale=(1.05,.9,.9))
    wire([(-.042,f*.136,.108),(-.02,f*.147,.094),(.02,f*.147,.094),(.042,f*.136,.108)],.0052,M('9c3b3b'))
    if beard:
        ball(.126,(0,f*.012,.092),Hr,scale=(1.07,1.0,.62)); wire([(-.036,f*.142,.112),(-.014,f*.152,.1),(.014,f*.152,.1),(.036,f*.142,.112)],.006,M('f4d9d0'))
    if beard: beanie((0,.012,.283),.162,.165,.15); ball(.15,(0,.05,.17),Hr,scale=(1.03,.85,.9)); return
    ball(.163,(0,.026,.225),Hr,scale=(1.02,.95,.92))
    for x,y,z,r in((-.07,-.085,.318,.056),(0,-.098,.334,.06),(.07,-.082,.316,.056),(-.125,-.02,.29,.055),(.125,-.02,.29,.055),(.03,.02,.36,.075),(-.05,.03,.35,.075)): ball(r,(x,y,z),Hr,scale=(1.15,1,.8))
    if long_: ball(.13,(0,.075,.1),Hr,scale=(1.15,.7,1.35)); [ball(.05,(x*.143,.02,.1),Hr,scale=(.7,.9,2.0)) for x in(-1,1)]
def shell(fn,mats,pick=None,sub=6,dec=None,loc=(0,0,0)):
    me=bpy.data.meshes.new('h'); bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1)
    kill=[]
    for v in bm.verts:
        q=fn(v.co.copy()); 
        if q is None: kill.append(v)
        else: v.co=q
    bmesh.ops.delete(bm,geom=kill,context='VERTS')
    if pick:
        for f in bm.faces: f.material_index=pick(f.calc_center_median())
    bm.to_mesh(me); bm.free()
    for m in mats: me.materials.append(m)
    o=fin(me,loc,(0,0,0),None)
    if dec and A: d=o.modifiers.new('d','DECIMATE'); d.ratio=dec; d.use_symmetry=True; d.symmetry_axis='X'
    return o
def beanie(loc,rx,ry,rz,c='e0a030',c2='b8801f'):
    ribs=lambda a,k:1+(0 if A else k*cos(44*a))
    def dome(v):
        if v.z<-.05: return None
        a=math.atan2(v.y,v.x); f=ribs(a,.012*(1-v.z*v.z)); return Vector((v.x*rx*f,v.y*ry*f,v.z*rz))
    shell(dome,[M(c,'fabric')],dec=.02,loc=loc)
    n=16 if A else 264; k=8; vs=[];fs=[]
    for i in range(n):
        a=2*pi*i/n
        for j in range(k):
            b=2*pi*j/k+pi/8; f=1+.05+.055*max(-.8,min(.8,cos(b)))*1.0; f*=ribs(a,.012 if cos(b)>0 else 0); vs.append((rx*f*cos(a),ry*f*sin(a),max(-.8,min(.8,sin(b)))*rz*.27))
    for i in range(n):
        for j in range(k): i2=(i+1)%n;j2=(j+1)%k; fs.append((i*k+j,i2*k+j,i2*k+j2,i*k+j2))
    me=bpy.data.meshes.new('cuff'); me.from_pydata(vs,[],fs); fin(me,(loc[0],loc[1],loc[2]+.004),(0,0,0),M(c2,'fabric'))
    box((rx*.32,rx*.12,rz*.26),(loc[0]+rx*.45,loc[1]-ry*1.0,loc[2]+.004),M('5a3a22','fabric'),bev=.002,rot=(0,0,25))
def sculpt(who):
    """A modelled face, used smooth in the detailed style and cut into flat planes in the low-poly one."""
    sk,hr,_,_=LOOK[who]; S=M(sk,'skin'); Hr=M(hr,'fabric'); Z=.165 if not A else .17; g=lambda d,s: math.exp(-(d/s)**2)
    cyl(.054,.16,(0,.014,.0),S,r2=.05)
    def skin(v):
        z=v.z*.152; x=v.x*.098*(1-(.30*(-v.z)**1.6 if v.z<0 else 0)); y=v.y*.118
        if v.z<0 and v.y>0: y*=1-.25*(-v.z)
        if v.y<0:
            ax=abs(x); d=0
            sl=min(1,max(0,(.034-z)/.062)); fall=1 if z>-.03 else max(0,1-(-.03-z)/.011)
            d+=.030*g(x,.0125)*sl*fall+.010*g(ax-.0155,.0075)*g(z+.029,.0085)
            d+=.007*g(z-.043,.011)*g(ax-.036,.03)-.0155*g(ax-.040,.021)*g(z-.017,.0145)
            d+=.007*g(ax-.056,.022)*g(z+.022,.02)
            sm=z-ax*ax*11
            d+=.0075*g(sm+.066,.0055)*g(x,.024)+.0095*g(sm+.0795,.0065)*g(x,.021)-.0045*g(sm+.0722,.0026)*g(x,.029)
            d+=.010*g(z+.122,.017)*g(x,.024)
            y-=d*min(1,-v.y*1.6)
        return Vector((x,y,z+Z))
    def pick(c):
        x,z=c.x,c.z-Z; sm=z-x*x*11
        if c.y<-.05 and (x/.031)**2+((sm+.0725)/.0145)**2<1: return 1
        return 0
    o=shell(skin,[S,M('9a5548','skin'),M('7f5236','skin')],None if A else pick,dec=.05)
    if A: ball(.021,(0,-.1155,Z-.0665),M('9a5548'),scale=(1.15,.35,.2),sub=2); ball(.018,(0,-.1165,Z-.0785),M('a86052'),scale=(1.1,.35,.26),sub=2)
    for s in(-1,1):
        e=(s*.040,-.0825,Z+.0165)
        if A:
            me=ball(.0185,e,M('f4f1ec'),sub=3); ball(.0088,(e[0]*.985,e[1]-.0155,e[2]),M('4a2f1c'),scale=(1,.4,1)); ball(.0048,(e[0]*.985,e[1]-.0178,e[2]),M('120d0b'),scale=(1,.4,1))
        else:
            ball(.0185,e,M('f4f1ec','gloss')); ball(.0092,(e[0]*.985,e[1]-.0148,e[2]),M('5b3820','gloss'),scale=(1,.48,1)); ball(.0047,(e[0]*.985,e[1]-.0176,e[2]),M('0c0908','gloss'),scale=(1,.4,1))
        ball(.0018,(e[0]*.985-.003,e[1]-.0194,e[2]+.004),M('ffffff','emit',1.6),sub=2)
        shell(lambda v: None if v.z<.42-.1*(v.x*s) or v.y>.45 else v*.0207,[S],sub=4,dec=.3,loc=e); shell(lambda v: None if v.z>-.55 or v.y>.45 else v*.0202,[S],sub=4,dec=.3,loc=e)
        wire([(s*.017,-.1165,Z+.0475),(s*.034,-.1175,Z+.0525),(s*.052,-.106,Z+.0485),(s*.064,-.092,Z+.0415)],.0042,Hr)
        ball(.03,(s*.098,.012,Z-.002),S,scale=(.36,.68,1.12),rot=(0,0,s*-18)); ball(.018,(s*.106,.006,Z+.0),M('8a5838','skin'),scale=(.25,.6,1.1),rot=(0,0,s*-18))
    def hair(v):
        if v.y<.02 and not(abs(v.x)>.86 and v.y>-.22 and v.z>-.15) or v.z<-.55: return None
        return Vector((v.x*.103,v.y*.124,v.z*.152+Z))
    shell(hair,[Hr],dec=.04)
    beanie((0,.004,Z+.074),.106,.127,.098)
# ---------------------------------------------------------------- store
def area(loc,rot,sx,sy,power,c=(1,1,1)):
    l=bpy.data.lights.new('l','AREA'); l.shape='RECTANGLE'; l.size=sx; l.size_y=sy; l.energy=power; l.color=c
    o=bpy.data.objects.new('l',l); col.objects.link(o); o.location=loc; o.rotation_euler=[radians(a) for a in rot]; o.visible_camera=False; return o
def cabinet(loc,rot,w=1.5,h=2.15,fill=0):
    """Lit glass display cabinet, front along -y."""
    with grp(loc,rot):
        d=.45; fr=M('trim' if not C else '8d949e','metal'); g=M('ffffff','glass')
        box((w,d,.34),(0,0,.17),M('main')); box((w+.01,d+.01,.05),(0,0,.025),M('dark')); box((w,d,.16),(0,0,h-.08),M('main'))
        text(['PHONES','AUDIO','GAMING','PARTS'][fill%4],.1,(0,-d/2-.006,h-.08),M('ffffff','emit',1.2),rot=(90,0,0),ex=.003)
        box((w,.02,h-.5),(0,d/2-.01,h/2+.09),M('wall','wall'))
        for x in(-1,1):
            for y in(-1,1): box((.028,.028,h-.5),(x*(w/2-.014),y*(d/2-.014),h/2+.09),fr,bev=.004)
            box((.006,d-.05,h-.52),(x*(w/2-.014),0,h/2+.09),g,bev=0)
        box((w-.05,.006,h-.52),(0,-d/2+.012,h/2+.09),g,bev=0); cyl(.007,.2,(.05,-d/2-.012,1.1),fr); box((.008,.012,h-.5),(0,-d/2+.01,h/2+.09),fr,bev=0)
        for k,z in enumerate((.36,.86,1.36)):
            if k: box((w-.05,d-.06,.012),(0,0,z-.006),g,bev=0); box((w-.05,.014,.02),(0,-d/2+.035,z-.01),fr,bev=.002)
            box((w-.08,.02,.012),(0,-d/2+.06,z+.475),M('ffffff','emit',5),bev=0)
            n=4 if w>1.2 else 3
            for i in range(n):
                x=-w/2+w*(i+.5)/n; j=(i+k*2+fill)%5; cc=['main','acc','ff5a4d','5ad08a','a07aff'][(i*2+k+fill)%5]
                if j==0: headphones((x,0,z),(0,0,15),cc,1.35); box((.1,.1,.02),(x,0,z+.01),M('dark'))
                elif j==1: speaker((x,0,z),'dark',1.15)
                elif j==2: carton((x,.02,z),.24,.14,.3,cc,'dark')
                elif j==3:
                    with grp((x,.0,z+.02),(72,0,0),1.6): rbox(.078,.16,.008,.012,(0,.08,0),M('dark')); 
                    with grp((x,-.012,z+.022),(72,0,0),1.6):
                        with grp((0,.08,.0105),(0,0,90)): picture(.148,.068,i,1.4)
                    box((.16,.12,.02),(x,0,z+.01),M('ffffff'))
                else: 
                    box((.18,.14,.03),(x,0,z+.015),M('ffffff')); controller((x,-.02,z+.03),(35,0,0),cc)
                box((.09,.004,.035),(x,-d/2+.045,z+.02),M('ffffff')); text('$%d'%[49,129,35,299,59][j],.026,(x,-d/2+.041,z+.02),M('main2'),rot=(90,0,0))
def tv(loc,rot,w,k):
    with grp(loc,rot):
        h=w*.58; box((w,.04,h),(0,0,0),M('15171b')); 
        with grp((0,-.0215,0),(90,0,0)): picture(w-.035,h-.035,k,1.35)
def store():
    X0,X1,Y0,Y1,HH=-4.2,4.2,-2.4,7.2,3.25
    fl=M('floor','floor'); gr=M('c3c8cf' if not B else 'e6ddd3')
    box((X1-X0,Y1-Y0,.1),(0,(Y0+Y1)/2,-.055),gr,bev=0); T=.8 if not A else .9
    ny=int((Y1-Y0)/T)+1; nx=int((X1-X0)/T)+1
    for i in range(nx):
        for j in range(ny): box((T-.008,T-.008,.01),(X0+T*(i+.5),Y0+T*(j+.5),-.005),fl,bev=.002)
    W=M('wall','wall')
    for x in(X0-.05,X1+.05): box((.1,Y1-Y0,HH),(x,(Y0+Y1)/2,HH/2),W,bev=0); s=-1 if x>0 else 1; box((.02,Y1-Y0,.34),(x+s*.06,(Y0+Y1)/2,2.62),M('main'),bev=0); box((.024,Y1-Y0,.04),(x+s*.06,(Y0+Y1)/2,2.42),M('acc'),bev=0); box((.03,Y1-Y0,.12),(x+s*.06,(Y0+Y1)/2,.06),M('trim'),bev=0)
    box((X1-X0,Y1-Y0,.1),(0,(Y0+Y1)/2,HH+.05),M('ffffff','wall'),bev=0)
    for x in(-2.6,0,2.6):
        for y in(-.9,1.5,3.9,6.2):
            box((1.25,.34,.05),(x,y,HH-.02),M('trim')); box((1.17,.27,.02),(x,y,HH-.05),M('ffffff','emit',4.5 if C else 3),bev=0); area((x,y,HH-.08),(0,0,0),1.2,.3,LP[0],LP[1])
    # glass shopfront
    fr=M('trim' if B else '3a4252' if A else '23262b','metal'); g=M('ffffff','glass')
    for i in range(8): box((.07,.1,2.7),(X0+(X1-X0)*i/7,Y1,1.35),fr)
    for z in(.06,2.7): box((X1-X0,.1,.1),(0,Y1,z),fr)
    box((X1-X0,.01,2.6),(0,Y1,1.35),g,bev=0); box((X1-X0,.12,HH-2.7),(0,Y1,(HH+2.7)/2),M('main'),bev=0); text('FIG ELECTRONICS',.32,(0,Y1-.075,2.98),M('ffffff','emit',1.3),rot=(90,0,0),ex=.01)
    for x in(-.12,.12): cyl(.016,.7,(x+.6,Y1-.07,1.1),M('c9ced6','metal'))
    # street outside
    box((40,30,.1),(0,Y1+15.1,-.12),M('9aa3b0' if not B else 'b9bfd8'),bev=0); box((40,3,.12),(0,Y1+1.6,-.06),M('d5d9de'),bev=0)
    for i in range(8):
        w=4.6; box((w-.1,4,6+2.2*abs(sin(i*2.1))),(-17+i*4.9,Y1+15,3),M(['c9876a','8fa6c0','d9c3a0','a9b7a0'][i%4])); 
        for a in range(3):
            for b in range(3): box((.8,.05,1.1),(-17+i*4.9+(a-1)*1.35,Y1+12.98,1.6+b*2),M('5f86ad','gloss'),bev=0)
    for x in(-3.2,2.9): cyl(.09,2.2,(x,Y1+2.4,1.0),M('7a5a44')); [ball(.8,(x+dx,Y1+2.4+dy,dz),M('5da35a' if not C else '3f7a3c','fabric')) for dx,dy,dz in((0,0,2.6),(.5,.2,2.3),(-.5,.1,2.35))]
    # side cabinets and TV wall
    for i in range(4): cabinet((X0+.3,1.15+i*1.62,0),(0,0,90),1.5,2.15,i)
    for i,(y,z,w) in enumerate(((1.35,1.75,1.45),(3.05,1.75,1.45),(4.75,1.75,1.45),(6.3,1.75,1.2))): tv((X1-.08,y,z),(0,0,-90),w,i)
    box((.45,5.9,.5),(X1-.25,3.8,.25),M('main')); box((.5,6,.04),(X1-.27,3.8,.52),M('ffffff','gloss'))
    for i in range(5): speaker((X1-.28,1.2+i*1.3,.54),'dark',1.1,(0,0,-90)); carton((X1-.3,1.8+i*1.25,.54),.2,.3,.24,['ff5a4d','main','5ad08a'][i%3],'dark')
    # laptop tables
    for k,(x,y) in enumerate(((1.35,3.1),(-1.35,4.3),(1.35,5.4))):
        box((1.7,.85,.05),(x,y,.86),M('ffffff','gloss')); box((1.6,.75,.06),(x,y,.8),M('main'))
        for a in(-1,1): box((.06,.7,.8),(x+a*.72,y,.4),M('trim','metal'))
        for i in range(3): laptop((x-.52+i*.52,y-.1,.885),(0,0,0),i+k,detail=not B and k==0); box((.1,.004,.05),(x-.52+i*.52,y-.33,.91),M('ffffff')); text('$%d'%(499+i*150),.032,(x-.52+i*.52,y-.333,.91),M('main2'),rot=(90,0,0))
    for x,t in((-1.9,'COMPUTERS'),(1.75,'GAMING')):
        box((1.5,.05,.3),(x,3.4,2.62),M('main')); box((1.5,.054,.03),(x,3.4,2.485),M('acc'),bev=0); text(t,.17,(x,3.37,2.63),M('ffffff','emit',1.2),rot=(90,0,0),ex=.003)
        for a in(-1,1): cyl(.006,.5,(x+a*.6,3.4,3.0),M('8d949e','metal'))
def counter():
    fr=M('trim' if not C else '9aa1ab','metal'); g=M('ffffff','glass'); L=4.4
    box((L,.62,.3),(0,0,.15),M('main')); box((L+.02,.64,.06),(0,0,.03),M('dark')); box((L-.04,.6,.02),(0,0,.31),M('ffffff'))
    for x in(-L/2,-L/6,L/6,L/2):
        for y in(-.3,.3): box((.03,.03,.62),(x,y,.61),fr,bev=.004)
    for y in(-.31,.31): box((L+.03,.035,.035),(0,y,.915),fr,bev=.005); box((L-.02,.006,.58),(0,y*.97,.61),g,bev=0)
    box((L,.6,.012),(0,0,.927),g,bev=0); box((L-.04,.5,.01),(0,0,.62),g,bev=0)
    box((L-.1,.015,.015),(0,.27,.89),M('ffffff','emit',4),bev=0)
    for i in range(12):
        x=-2+i*.365; j=i%4; cc=['main','acc','ff5a4d','5ad08a','a07aff'][i%5]
        if j==0: controller((x,.05,.63),(0,0,170),cc)
        elif j==1:
            with grp((x,.02,.63),(0,0,8),1.3): rbox(.078,.16,.008,.012,(0,0,0),M('dark')); 
            with grp((x,.02,.6415),(0,0,98),1.3): picture(.148,.068,i,1.2)
        elif j==2: headphones((x,.05,.66),(80,0,0),cc,1.1)
        else: carton((x,.05,.63),.17,.12,.16,cc,'dark')
        speaker((x+.1,.05,.32),'dark',.9,(0,0,180)) if i%2 else carton((x+.1,.05,.32),.24,.2,.2,cc,'dark')
def bench():
    z=.9335
    rbox(1.12,.5,.006,.03,(.2,-.02,z),M('mat','rubber'),bev=.002); z+=.006
    for i in range(1,(12 if not B else 1)): box((.0012,.46,.0004),(.2-.56+i*.0935,-.02,z),M('4a5f8c' if A else '3a3f47'),bev=0)
    for i in range(1,(5 if not B else 1)): box((1.08,.0012,.0004),(.2,-.27+i*.1,z),M('4a5f8c' if A else '3a3f47'),bev=0)
    pc((.93,.06,z-.006),(0,0,-24))
    phone_open((.08,-.05,z),(0,0,6)); phone_screen((-.1,-.03,z+.001),(0,0,16))
    handheld((.36,-.13,z+.001),(0,0,-8)); laptop((.4,.1,z),(0,0,-6),2)
    controller((-.27,-.14,z),(0,0,24),'ffffff')
    screwdriver((-.02,-.2,z+.011),(0,0,8),'ff5a4d'); screwdriver((.0,-.235,z+.011),(0,0,3),'ffc22b')
    rbox(.1,.07,.005,.01,(-.17,.14,z),M('8d949e','metal'),bev=.001)
    for i in range(9): screw(-.2+random.uniform(0,.06),.12+random.uniform(0,.04),z+.0075,.0045)
    # payment tablet and a sign
    with grp((-.95,-.02,.9335),(0,0,14)):
        rbox(.2,.16,.02,.02,(0,0,0),M('ffffff')); box((.04,.03,.12),(0,.02,.07),M('trim','metal'),rot=(14,0,0))
        with grp((0,-.0,.2),(68,0,0)): rbox(.32,.22,.014,.014,(0,0,-.014),M('15171b')); 
        with grp((0,-.0,.2),(68,0,0)):
            with grp((0,0,.0012)): picture(.29,.19,2,1.2)
LP={'A':(17,(1,.98,.95)),'B':(17,(1,.94,.86)),'C':(13,(1,.97,.93))}[ST]
store(); counter(); bench()
pass
customer(WHO,(-.42,.68,0),0)
customer('Customer_student',(-2.0,3.0,0),200,False); customer('Customer_sundress',(2.5,2.9,0),90,False)
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(*lin({'A':'9fd0f5','B':'cfe3ff','C':'c3d4e4'}[ST]),1); bg.inputs[1].default_value={'A':.95,'B':1.0,'C':1.1}[ST]
su=bpy.data.lights.new('sun','SUN'); su.energy=5; su.angle=.02 if A else .06; su.color=(1,.93,.82); so=bpy.data.objects.new('sun',su); col.objects.link(so); so.rotation_euler=(radians(48),0,radians(25))
# render
sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices()
for d in pr.devices: d.use=d.type=='OPTIX'
sc.cycles.device='GPU'; draft='draft' in OPT; sc.cycles.samples=32 if draft else 96; sc.cycles.use_denoising=True; sc.cycles.denoiser='OPTIX' if draft else 'OPENIMAGEDENOISE'; sc.cycles.caustics_reflective=sc.cycles.caustics_refractive=False; sc.cycles.max_bounces=8; sc.cycles.transparent_max_bounces=32; sc.cycles.sample_clamp_indirect=1.5; sc.cycles.sample_clamp_direct=6
sc.render.resolution_x,sc.render.resolution_y=(960,540) if draft else (1920,1080)
try: sc.view_settings.view_transform='AgX' if C else 'Standard'
except TypeError: pass
if C:
    try: sc.view_settings.look='AgX - High Contrast'
    except TypeError as e: print(e)
sc.view_settings.exposure={'A':-.35,'B':-.4,'C':.2}[ST]
cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); col.objects.link(co); sc.camera=co
SH={'shop':((.12,-1.28,1.72),(-.02,1.5,1.13),21,0),'devices':((.27,-.62,1.5),(.31,.03,.975),30,5.6),'face':((-.22,-.62,1.6),(-.42,.7,1.5),40,2.8)}
for n,(p,t,l,fs) in SH.items():
    if n not in OPT: continue
    co.location=p; co.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler(); cam.lens=l; cam.clip_start=.02
    cam.dof.use_dof=bool(fs) and not A; cam.dof.focus_distance=(Vector(t)-Vector(p)).length; cam.dof.aperture_fstop=fs or 8
    sc.render.filepath=OUT+'/%s_%s%s.png'%(ST,n,os.environ.get('TAG','')); bpy.ops.render.render(write_still=True)
