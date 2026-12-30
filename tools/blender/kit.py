"""Low-poly modelling helpers and the electronics used all over the shop."""
import bpy, bmesh, math, random, sys, os
from math import pi, sin, cos, radians
from mathutils import Vector, Matrix, Euler
ST='A'  # crisp low-poly; B (soft) and C (detailed) are the two styles that were not chosen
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
def tv(loc,rot,w,k):
    with grp(loc,rot):
        h=w*.58; box((w,.04,h),(0,0,0),M('15171b')); 
        with grp((0,-.0215,0),(90,0,0)): picture(w-.035,h-.035,k,1.35)
