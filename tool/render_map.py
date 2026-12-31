"""Renders one map: python3 tool/render_map.py NAME (or "all")."""
import numpy as np,cv2,ctypes,os,subprocess,sys
from numpy.ctypeslib import ndpointer as P

def shift(pts,dx): return [(round(a+dx,3),b) for a,b in pts]
# centres: region 0 is the camp. biomes: what grows or stands in each region.
# castles: regions that hold one. roads: pairs of regions, in marching order by default.
MAPS=dict(
 fraction=dict(seed=11,centres=[(.20,.70),(.50,.76),(.80,.79),(.67,.48),(.35,.38),(.62,.175),(.98,.23),(1.26,.27),(1.21,.67),(1.53,.50)],
  river=[(.80,-.02),(.80,.10),(.81,.22),(.84,.36),(.90,.50),(.95,.66),(.98,.82),(.98,1.02)],
  biomes='camp village fields pine pinevillage hamlet orchard mountain autumn castle'.split(),peaks=[(7,.075,330,.105,-.045),(7,.06,230,-.02,-.075),(4,.05,120,-.09,-.05),(9,.06,190,.17,-.02),(9,.05,150,-.16,-.01)]),
 words=dict(seed=23,centres=[(1.60,.66),(1.32,.76),(1.02,.80),(.72,.76),(.98,.48),(1.28,.40),(1.50,.22),(1.16,.17),(.78,.25),(.40,.46)],
  river=[(.98,-.02),(.97,.14),(.88,.32),(.72,.48),(.56,.64),(.50,.84),(.50,1.02)],grass=('7DB356','9CC766','5B9A4C'),
  biomes='camp lavender village orchard lavender hamlet pine village autumn castle'.split(),peaks=[(6,.05,150,.10,-.05),(9,.055,170,-.17,-.02),(9,.05,120,.15,-.06)],roof='8A5A9E'),
 numbers=dict(seed=37,centres=shift([(.22,.24),(.50,.18),(.80,.20),(1.08,.30),(.86,.52),(.58,.52),(.32,.62),(.62,.81),(.96,.81),(1.30,.68)],.12),
  river=[(-.02,.44),(.30,.43),(.62,.37),(.92,.38),(1.08,.45),(1.34,.50),(1.60,.50),(1.86,.52)],grass=('A9A45C','C2B56C','8C9450'),
  biomes='camp pine mountain village mesa fields hamlet pine mesa castle'.split(),peaks=[(2,.075,340,.02,-.08),(2,.06,240,.11,-.03),(4,.045,150,.10,.00),(8,.05,170,.00,.09),(9,.06,200,.17,-.01),(9,.05,150,-.05,-.13)],roof='A8503A'),
 feelings=dict(seed=52,centres=shift([(.30,.77),(.28,.46),(.46,.20),(.78,.15),(1.10,.21),(1.34,.43),(1.28,.73),(.98,.83),(.66,.78),(.80,.49)],.10),river=None,grass=('86B45C','A4C46A','5F9A50'),
  biomes='camp autumn village lavender pine mountain orchard fields autumn castle'.split(),peaks=[(5,.07,300,.11,-.02),(5,.05,200,.08,.07),(1,.05,140,-.10,.00),(9,.045,120,-.15,.02),(9,.045,120,.16,.00)],roof='3F7F86'),
 light=dict(seed=83,centres=shift([(.22,.72),(.48,.80),(.78,.80),(1.08,.76),(1.34,.62),(1.24,.36),(.98,.20),(.68,.22),(.38,.36),(.80,.50)],.12),river=[(1.86,.36),(1.62,.44),(1.30,.52),(1.12,.60),(.98,.66),(.80,.66),(.60,.60),(.46,.58),(.24,.52),(-.02,.50)],grass=('6FB08A','93C9A0','4F9672'),
  biomes='camp orchard village lavender pine hamlet mountain pinevillage fields castle'.split(),peaks=[(6,.07,320,.10,-.03),(6,.05,220,-.10,-.05),(5,.05,150,.13,-.05),(9,.045,120,-.15,-.02),(8,.05,130,-.12,-.05)],roof='3E8FB0'),
 caravan=dict(seed=97,centres=[(1.62,.26),(1.36,.20),(1.06,.22),(.78,.28),(.48,.24),(.30,.48),(.46,.76),(.80,.80),(1.12,.74),(1.44,.62)],river=None,grass=('CDB06A','DDC584','B0935A'),
  biomes='camp mesa dunes village mesa dunes hamlet fields dunes castle'.split(),peaks=[(4,.06,230,-.10,-.05),(3,.05,170,.10,-.09),(5,.06,250,-.12,.00),(9,.055,180,.15,-.02),(9,.045,130,-.15,.02),(1,.05,150,.05,-.11)],roof='C98A2E'),
 harbour=dict(seed=112,centres=shift([(.24,.26),(.54,.18),(.86,.18),(1.16,.26),(1.30,.50),(1.06,.62),(.76,.52),(.42,.56),(.58,.82),(1.02,.86)],.13),river=[(1.12,-.02),(1.13,.10),(1.10,.22),(1.12,.34),(1.10,.46)],grass=('7FA66A','A0C088','5E8C58'),
  biomes='camp pine hamlet harbour autumn village lavender pinevillage harbour castle'.split(),peaks=[(1,.06,240,-.06,-.07),(4,.06,220,.13,-.02),(7,.05,160,-.13,.00),(9,.05,150,.16,-.03)],roof='2F4F7A'),
 tongues=dict(seed=131,centres=shift([(.26,.52),(.50,.30),(.80,.19),(1.10,.17),(1.36,.32),(1.40,.60),(1.18,.80),(.88,.82),(.58,.74),(.88,.50)],.10),river=None,grass=('7FB060','A2CB7C','5F9450'),
  biomes='camp harbour orchard hamlet pine lavender village fields autumn castle'.split(),peaks=[(4,.06,280,.10,-.04),(4,.05,190,-.04,-.10),(3,.045,150,.08,-.07),(9,.045,120,-.15,-.02),(9,.045,130,.16,.01)],roof='4E8A4A'),
 land=dict(seed=71,centres=[(.92,.56),(1.22,.33),(1.52,.25),(.62,.32),(.33,.25),(.54,.71),(1.28,.74),(.93,.86),(.92,.24)],river=None,castles=[1,2,3,4,5,6,7,8],
  biomes='camp castle castle castle castle lake dunes harbour castle'.split(),roads=[(0,1),(1,2),(0,3),(3,4),(0,5),(0,6),(0,7),(0,8)],peaks=[(1,.06,240,.15,.02),(2,.07,320,.13,-.02),(2,.055,240,-.02,-.13),(4,.05,120,-.14,.02),(5,.05,110,-.13,.03)],roofs=dict([(1,'4B6E8C'),(2,'A8503A'),(3,'8A5A9E'),(4,'3F7F86'),(5,'3E8FB0'),(6,'C98A2E'),(7,'2F4F7A'),(8,'4E8A4A')])),
)
NAME=sys.argv[1] if len(sys.argv)>1 else 'all'
if NAME=='all':
    for m in MAPS: subprocess.run([sys.executable,__file__,m],check=True)
    sys.exit()
CFG=MAPS[NAME]; rng=np.random.default_rng(CFG['seed']); BIO=CFG['biomes']; CASTLES=CFG.get('castles',[9]); G=CFG.get('grass',('6FA84A','8DBB52','4F8A3F'))
W,M,U=3300,2560,1800; KY,KH=.62,.80; OFF=90; H=int(M*KY)+OFF
C=CFG['centres']; N=len(C); LINKS=CFG.get('roads',[(i,i+1) for i in range(N-1)])
IS=lambda *names: np.isin(rid,[i for i,b in enumerate(BIO) if b in names])
yy,xx=np.mgrid[0:M,0:W].astype('f4'); u=xx/U; v=yy/M; AS=M*KY/U
def noise(n0,octs=5,g=.5):
    o=np.zeros((M,W),'f4');a=1
    for k in range(octs):
        n=n0*2**k; q=rng.random((int(n*M/U)+3,int(n*W/U)+3)).astype('f4')
        o+=a*cv2.resize(q,(W,M),interpolation=cv2.INTER_CUBIC);a*=g
    o-=o.min();return o/o.max()
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def col(h): return np.array([int(h[i:i+2],16) for i in(4,2,0)],'f4')/255
def put(m,h): 
    global color; color=color*(1-m[...,None])+col(h)*m[...,None]
n1,n2,n3=noise(5),noise(9),noise(28,4)
wu=u+(n1-.5)*.13; wv=v+(n2-.5)*.09/AS*1.4
D=np.stack([np.hypot(wu-a,(wv-b)*AS) for a,b in C]); rid=D.argmin(0).astype('i4'); 
dc=np.stack([np.hypot(u-a,(v-b)*AS) for a,b in C])
srt=np.sort(D,0); 
field=np.exp(-(D/.155)**2).sum(0)+ (n3-.5)*.16
field=field*(1-ss(.93,.965,v))*ss(.0,.045,v)*(1-ss(W/U-.05,W/U-.02,u))
land=ss(.34,.62,field)
# height
hills=np.power(noise(7,5),1.6)
h=8+land*30+land*hills*70
def bump(i,r,a,dx=0,dy=0): return a*np.exp(-((np.hypot(u-C[i][0]-dx,(v-C[i][1]-dy)*AS)/r)**2))
rid_n=np.abs(noise(10,6,.55)-.5)*2
for i,r,a_,dx,dy in CFG['peaks']: h+=bump(i,r,a_,dx,dy)*((1.15 if a_>=230 else 1.1)-rid_n)
hc=[h[int(b*M),int(a*U)] for a,b in C]
for i in CASTLES: hc[i]+=40
for i in range(N):
    f=1-ss(.055,.13 if i in CASTLES else .115,dc[i]); h=h*(1-f)+(hc[i]*.55+22)*f
if 'lake' in BIO: k=BIO.index('lake'); q=np.hypot((u-C[k][0]-.035)/1.5,(v-C[k][1]-.088)*AS)+(n3-.5)*.02; h=h*ss(.026,.045,q)+4*(1-ss(.026,.045,q)) # below the gate
# river
def dist_line(pts,k=10):
    m=np.ones((M//2,W//2),'u1'); p=np.array([[a*U/2,b*M/2] for a,b in pts],'f4')
    t=np.linspace(0,1,len(pts)); T=np.linspace(0,1,900); d=min(3,len(pts)-1)
    from scipy.interpolate import make_interp_spline
    q=make_interp_spline(t,p,k=d)(T); im=np.ones((M//2,W//2),'u1'); cv2.polylines(im,[q.astype('i4').reshape(-1,1,2)],False,0,1)
    return cv2.resize(cv2.distanceTransform(im,cv2.DIST_L2,5),(W,M))*2,q*2
rd=dist_line(CFG['river'])[0]+(n3-.5)*26 if CFG['river'] else np.full((M,W),1e4,'f4')
h=h*ss(18,95,rd)+2*(1-ss(18,95,rd)); land=land*ss(16,34,rd)
SEA=17; water=h<SEA
# colours
slope=np.hypot(*np.gradient(cv2.GaussianBlur(h,(0,0),3)))
color=np.ones((M,W,3),'f4')*col(G[0])
put(ss(.35,.75,noise(8)),G[1]); put(ss(.5,.8,noise(16))*.7,G[2])
put(IS('autumn')*.75,'B99A45'); put(IS('mountain','castle')*.45,'8E9A6A'); put(IS('mesa')*.6,'C98A55'); put(IS('dunes')*.9,'E3C98C')
put(ss(1.0,1.9,slope),'8B7F6C'); put(ss(1.7,2.8,slope)*.8,'6E655B')
put(ss(215,265,h+(n3-.5)*70)*(slope<4.5),'F4F7F5')
put(1-ss(SEA+4,SEA+16,h+(n3-.5)*8),'E6CF93')
# fields
F=IS('fields','lavender'); ang=.5; fu=u*np.cos(ang)+v*AS*np.sin(ang); fv=-u*np.sin(ang)+v*AS*np.cos(ang)
cell=(np.floor(fu/.055)*7+np.floor(fv/.04)*13).astype(int)%4; edge=(np.abs((fu/.055)%1-.5)<.45)&(np.abs((fv/.04)%1-.5)<.44)
fm=F&edge&(slope<.8)&(h>SEA+14)&(dc.min(0)>.05)&(rd>70)
lav=IS('lavender')
for k,(cc,lc) in enumerate(zip(['E3BE4B','C9A83A','7FB14A','D9D26A'],['A98BD0','8F6FC0','C3A6E0','7FB14A'])): put((fm&~lav&(cell==k))*1.,cc); put((fm&lav&(cell==k))*1.,lc)
h+=fm*(np.sin(fv*900)*1.2+3)
# road
def curve(a,b): return ((a[0]+b[0])/2+(b[1]-a[1])*.10,(a[1]+b[1])/2-(b[0]-a[0])*.05)
if 'roads' in CFG:
    PATHS=[dist_line([C[i],curve(C[i],C[j]),C[j]]) for i,j in LINKS]; road=np.minimum.reduce([p[0] for p in PATHS]); PATHS=[p[1] for p in PATHS]
else:
    pts=[C[0]]
    for a,b in zip(C[:-1],C[1:]): pts+=[curve(a,b),b]
    road,ROAD=dist_line(pts)
rm=1-ss(9,15,road+(n3-.5)*9)
br=(rd<62)&(road<30)
hs=cv2.GaussianBlur(h,(0,0),12); m=1-ss(14,36,road); h=np.where(br,h,h*(1-m)+hs*m)
put(rm*(~br)*.95,'D9B77C')
h=np.where(br,58+(road>21)*13,h); color[br]=col('B9AB97'); color[br&(road>21)]=col('DDD0BA'); water&=~br
# houses, tents, trees, castle
ids=np.arange(M*W).reshape(M,W)
def box(cx,cy,w,d,a,H1,roof,wall,rc):
    x0,x1=int(cx-w-d),int(cx+w+d); y0,y1=int(cy-(w+d)*1.6),int(cy+(w+d)*1.6)
    if x0<0 or y0<0 or x1>=W or y1>=M:return
    s=np.s_[y0:y1,x0:x1]; X=xx[s]-cx;Y=(yy[s]-cy)*KY*1.25; c,q=np.cos(a),np.sin(a); p=X*c+Y*q; r=-X*q+Y*c
    ins=(abs(p)<w)&(abs(r)<d); base=np.median(h[s][ins]); rh=base+H1+roof*(1-abs(r)/d)
    inner=(abs(p)<w-1)&(abs(r)<d-3)
    h[s]=np.where(ins,np.where(inner,rh,base+H1),h[s]); cc=color[s]; cc[ins]=col(wall); cc[inner]=col(rc)*(1+.12*np.sin(p[inner,None]*1.1)); 
def cyl(cx,cy,r,H1,roof,wall,rc,base=None,cren=False):
    s=np.s_[int(cy-r*1.9):int(cy+r*1.9)+1,int(cx-r)-1:int(cx+r)+2]; d=np.hypot(xx[s]-cx,(yy[s]-cy)*KY); ins=d<r
    b=np.median(h[s][ins]) if base is None else base; k=d/r
    top=b+H1+(roof*(1-k) if roof else 0)
    if cren: 
        an=np.arctan2(yy[s]-cy,xx[s]-cx); top=np.where((k>.75)&(np.sin(an*8)>0),b+H1+11,b+H1)
    h[s]=np.where(ins,top,h[s]); cc=color[s]; cc[ins]=col(rc)*(1-.1*k[ins,None]); cc[ins&(k>.90)]=col(wall)
roofs=['C8573A','B8452F','D8734A','A8503A']
def scatter(i,n,r0,r1,fn,mind=.02,cond=lambda x,y:True):
    pts=[];t=0
    while len(pts)<n and t<9000:
        t+=1; a=rng.random()*6.283; r=r0+(r1-r0)*np.sqrt(rng.random()); x=C[i][0]+r*np.cos(a); y=C[i][1]+r*np.sin(a)/AS
        X,Y=int(x*U),int(y*M)
        if not(30<X<W-30 and 60<Y<M-60) or rid[Y,X]!=i or h[Y,X]<SEA+12 or road[Y,X]<34 or rd[Y,X]<75 or slope[Y,X]>1.3 or not cond(x,y):continue
        if any(np.hypot(x-p,(y-q)*AS)<mind for p,q in pts):continue
        pts.append((x,y))
    for x,y in sorted(pts,key=lambda p:p[1]): fn(x*U,y*M)
def house(x,y): box(x,y,rng.uniform(17,23),rng.uniform(12,15),rng.uniform(-.5,.5),rng.uniform(17,23),17,'F2E3C6',roofs[rng.integers(4)])
def tent(x,y): cyl(x,y,rng.uniform(19,24),4,38,'D9C9A6','F0E4C8')
def pine(x,y): cyl(x,y,rng.uniform(8,12),6,rng.uniform(34,50),'2F5B3A',['2F6B45','3A7A4A','285C40'][rng.integers(3)])
def leaf(cs):
    def f(x,y):
        r=rng.uniform(10,14); s=np.s_[int(y-r*1.9):int(y+r*1.9)+1,int(x-r)-1:int(x+r)+2]; d=np.hypot(xx[s]-x,(yy[s]-y)*KY)/r; ins=d<1
        b=np.median(h[s][ins]); h[s]=np.where(ins,b+12+r*1.7*np.sqrt(np.clip(1-d*d,0,1)),h[s]); color[s][ins]=col(cs[rng.integers(len(cs))])
    return f
green=leaf(['5E9B43','6FAE4B','4C8A3C']); fall=leaf(['D98A33','C9622E','E3B04A','A8502F']); fruit=leaf(['7DB551','E07A5A','8FC25A'])
GROW=dict(camp=[(6,.05,.10,tent,.045),(26,.09,.17,green,.018)],village=[(12,.05,.12,house,.036),(16,.08,.17,green,.02)],fields=[(4,.055,.10,house,.04),(14,.1,.17,green,.02)],
 lavender=[(3,.055,.10,house,.045),(16,.1,.18,green,.02)],pine=[(95,.055,.17,pine,.0125)],pinevillage=[(9,.05,.12,house,.036),(40,.08,.19,pine,.015)],hamlet=[(8,.05,.10,house,.04),(34,.08,.17,green,.018)],
 orchard=[(60,.055,.16,fruit,.0215)],mountain=[(40,.055,.19,pine,.015)],autumn=[(95,.055,.18,fall,.0165)],mesa=[(5,.05,.10,house,.045),(20,.07,.18,fall,.022)],castle=[(50,.10,.21,pine,.015)],
 lake=[(6,.09,.14,house,.04),(24,.10,.18,green,.02)],dunes=[(8,.05,.13,tent,.045)],harbour=[(12,.05,.12,house,.036),(10,.08,.16,green,.02)])
for i,bio in enumerate(BIO):
    for n_,r0,r1,fn,gap in GROW[bio]: scatter(i,n_,r0,r1,fn,gap)
# castle: the region centre is in front of the gate, the castle behind
st='C9BFAF'
def wall(x0,y0,x1,y1,t,H1):
    s=np.s_[int(y0):int(y1)+1,int(x0):int(x1)+1]; e=(np.minimum(xx[s]-x0,x1-xx[s])<4)|(np.minimum(yy[s]-y0,y1-yy[s])<5)
    cr=e&((((xx[s]+yy[s]*KY)//9)%2)==0); h[s]=b+H1+cr*10; color[s]=col(st); color[s][~e]=col('A99F90')
def castle(i,rf,z):
    global b
    cx,cy=C[i][0]*U,(C[i][1]-.030)*M; b=np.median(h[int(cy)-20:int(cy)+20,int(cx)-60:int(cx)+60]); wx,wy=118*z,120*z
    wall(cx-wx,cy-wy,cx+wx,cy-wy+26*z,0,56*z);wall(cx-wx,cy-wy,cx-wx+18*z,cy+wy,0,56*z);wall(cx+wx-18*z,cy-wy,cx+wx,cy+wy,0,56*z);wall(cx-wx,cy+wy-26*z,cx+wx,cy+wy,0,56*z)
    wall(cx-52*z,cy-62*z,cx+52*z,cy+30*z,0,112*z)
    cyl(cx-40*z,cy-45*z,24*z,150*z,62*z,st,rf,b);cyl(cx+40*z,cy-45*z,24*z,150*z,62*z,st,rf,b);cyl(cx,cy-20*z,30*z,196*z,80*z,st,rf,b)
    for sx in(-1,1):
        for sy in(-1,1): cyl(cx+sx*wx,cy+sy*wy,25*z,84*z,54*z,st,rf,b)
    wall(cx-34*z,cy+wy-34*z,cx+34*z,cy+wy+8,0,84*z); s=np.s_[int(cy+wy)+4:int(cy+wy)+10,int(cx-17*z):int(cx+18*z)]; 
    g=np.s_[int(cy+wy)+9:int(cy+wy)+13,int(cx-17*z):int(cx+18*z)]; h[g]=b+52*z; color[g]=col('4A3226')
for i in CASTLES: castle(i,CFG.get('roofs',{}).get(i,CFG.get('roof','4B6E8C')),.72 if len(CASTLES)>1 else 1)
# water
h=np.where(water,SEA,h)
dep=ss(0,1,np.clip(.62-field,0,.6)/.5); wc=col('5CC4BE')*(1-dep[...,None])+col('1F6F92')*dep[...,None]
wc=wc*(1+(noise(60,3)[...,None]-.5)*.10); shore=cv2.distanceTransform(water.astype('u1'),cv2.DIST_L2,5)
foam=np.exp(-((shore-10-n3*12)/4)**2)*.7+np.exp(-shore/4)*.6
wc=wc*(1-foam[...,None])+col('F2FBF8')*foam[...,None]; color=np.where(water[...,None],wc,color)
# light
L=ctypes.CDLL('build/tool/libmap.so'); f=P('f4',flags='C');i4=P('i4',flags='C')
L.shadow.argtypes=[f,f,ctypes.c_int,ctypes.c_int]+[ctypes.c_float]*3+[ctypes.c_int]
L.render.argtypes=[f,f,i4,ctypes.c_int,ctypes.c_int,ctypes.c_float,ctypes.c_float,ctypes.c_int,f,i4,ctypes.c_int]
h=np.ascontiguousarray(h,'f4'); sh=np.zeros_like(h); L.shadow(h,sh,W,M,-.80,-.62,.62,260); sh=cv2.GaussianBlur(sh,(0,0),1.2)
gy,gx=np.gradient(cv2.GaussianBlur(h,(0,0),.9)); nz=1/np.sqrt(gx*gx+gy*gy+1); nd=(gx*.62+gy*.30+.72)*nz   # from the back left
nd=np.clip(nd,0,1.35); ao=np.clip(1-(cv2.GaussianBlur(h,(0,0),16)-h)/60,.55,1.08)
sun=nd*(.25+.75*sh)
tex=1+(rng.random((M,W)).astype('f4')-.5)*.10
amb=np.array([.52,.46,.40],'f4'); sc=np.array([.74,.90,1.0],'f4')
lit=color*(amb*ao[...,None]+sc*sun[...,None])*tex[...,None]
lit=np.where(water[...,None],color*(.62+.38*sh[...,None]),lit)
out=np.zeros((H,W,3),'f4'); oid=np.full((H,W),-1,'i4'); idm=np.where(~water,rid,-1); idm=np.where(water&(field>.6),rid,idm).astype('i4')
L.render(h,np.ascontiguousarray(lit,'f4'),np.ascontiguousarray(idm,'i4'),W,M,KY,KH,OFF,out,oid,H)
out=np.clip(out,0,1.2); out=out/(1+np.clip(out-.85,0,1)*.6)
# scale down
out=out[OFF:]; oid=oid[OFF:]; H-=OFF
w=2000; hh=int(H*w/W); day=cv2.resize(out,(w,hh),interpolation=cv2.INTER_AREA); ID=cv2.resize(oid.astype('i2'),(w,hh),interpolation=cv2.INTER_NEAREST)
pos=[]
for a,b_ in C:
    X,Y=int(a*U),int(b_*M); pos.append([round(a*U/W,4),round(float((Y*KY-h[Y,X]*KH)/H),4)])
print(NAME,w,hh)
g=day.mean(2,keepdims=True); day=np.clip((g+(day-g)*.86)*np.array([.97,.95,1.0],'f4'),0,1)
cv2.imwrite(f'build/tool/day_{NAME}.png',np.clip(day*255,0,255).astype('u1'))

# ---- night and fog layers ----
OUT=f'assets/images/maps/{NAME}/'; os.makedirs(OUT,exist_ok=True); q=[cv2.IMWRITE_WEBP_QUALITY,84]
cv2.imwrite(OUT+'map.webp',(day*255).astype('u1'),q)
ID=cv2.medianBlur(ID.astype('i2'),5).astype(int)
yy,xx=np.mgrid[0:hh,0:w].astype('f4')
def n2(n,octs=5):
    o=np.zeros((hh,w),'f4');a=1
    for k in range(octs):
        m=n*2**k;o+=a*cv2.resize(rng.random((int(m*hh/w)+2,m+2)).astype('f4'),(w,hh),interpolation=cv2.INTER_CUBIC);a*=.55
    o-=o.min();return o/o.max()
lum=(day@np.array([.12,.58,.30],'f4'))[...,None]
base=lum*.72+day*.28
night=np.power(base,1.2)*np.array([.60,.47,.32],'f4')
fog=np.clip(n2(6)*1.5-.35,0,1)[...,None]; fc=np.array([.66,.60,.47],'f4')*(.75+.35*n2(14)[...,None])
fogged=night*(1-fog*.62)+fc*fog*.62
n,l,st,_=cv2.connectedComponentsWithStats((ID<0).astype('u1')); sea_m=l==1+st[1:,4].argmax(); landm=(~sea_m).astype('u1')
ln,ll,ls,_=cv2.connectedComponentsWithStats(landm); landm=ll==1+ls[1:,4].argmax()
seed=np.zeros((hh,w),int)-1; dd=np.full((hh,w),1e9)
for i in range(N):
    m=(ID==i).astype('u1'); n,l,st,_=cv2.connectedComponentsWithStats(m); m=(l==1+st[1:,4].argmax()).astype('u1')
    d=cv2.distanceTransform(1-m,cv2.DIST_L2,5); t=d<dd; dd[t]=d[t]; seed[t]=i
ID=np.where(landm,seed,-1)
meta=[]; polys=[]
for i in range(N):
    m=(ID==i).astype('u1'); m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(41,41))); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((9,9),'u1'))
    n,l,st,_=cv2.connectedComponentsWithStats(m); m=(l==1+st[1:,4].argmax()).astype('u1')
    c=max(cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)[0],key=cv2.contourArea)[:,0].astype('f4')
    k=np.ones(25)/25; c=np.stack([np.convolve(np.r_[c[-12:,j],c[:,j],c[:12,j]],k,'valid') for j in(0,1)],1)[::12]
    polys.append([[round(float(x/w),4),round(float(y/hh),4)] for x,y in c])
    if i==0: continue
    al=cv2.GaussianBlur(cv2.dilate(((ID==i)|(m>0)).astype('f4'),np.ones((11,11))),(0,0),7)
    # a castle rises above its own region, so its fog reaches up behind it
    if i in CASTLES: X,Y=pos[i][0]*w,pos[i][1]*hh; al=np.maximum(al,cv2.GaussianBlur(((abs(xx-X)<w*.062)&(yy<Y)&(yy>Y-hh*.24)&(ID>=0)).astype('f4'),(0,0),7))
    ys,xs=np.where(al>.01); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    o=np.dstack([fogged*255,al*255])[y0:y1,x0:x1]; cv2.imwrite(OUT+f'fog_{i}.webp',np.clip(o,0,255).astype('u1'),q)
    meta.append([round(float(t),4) for t in(x0/w,y0/hh,(x1-x0)/w,(y1-y0)/hh)])
al=cv2.GaussianBlur((ID<0).astype('f4'),(0,0),4)
sea=day*np.array([.40,.30,.18],'f4'); o=cv2.resize(np.dstack([sea*255,al*255]),(w//2,hh//2),interpolation=cv2.INTER_AREA); cv2.imwrite(OUT+'sea_night.webp',np.clip(o,0,255).astype('u1'),q)
def on_screen(R): return np.stack([R[:,0]/W,[(R[k,1]*KY-h[min(M-1,max(0,int(R[k,1]))),min(W-1,max(0,int(R[k,0])))]*KH)/H for k in range(len(R))]],1)
# 12 points between neighbouring regions
seg=[]
for n_,(i,j) in enumerate(LINKS):
    R=PATHS[n_] if 'roads' in CFG else ROAD; near=[int(np.hypot(R[:,0]-C[k][0]*U,R[:,1]-C[k][1]*M).argmin()) for k in (i,j)]; r=on_screen(R)
    seg.append([[round(float(t),4) for t in r[int(k)]] for k in np.linspace(near[0],near[1],13)])
fmt=lambda pts:', '.join(f'Offset({x}, {y})' for x,y in pts)
D=f'// Generated by tool/render_map.py. Do not edit by hand.\nimport \'dart:ui\';\n\nimport \'../map_data.dart\';\n\nconst {NAME}Map = MapData(\'{NAME}\', aspect: {w/hh:.5f}, centers: [{fmt(pos)}], roads: [{", ".join("["+fmt(s_)+"]" for s_ in seg)}], fogRects: [{", ".join("Rect.fromLTWH("+", ".join(map(str,m))+")" for m in meta)}], borders: [{", ".join("["+fmt(p)+"]" for p in polys)}],);\n'
os.makedirs('lib/ui/maps',exist_ok=True); open(f'lib/ui/maps/{NAME}_map.dart','w').write(D)
v=(day*255).copy()
def over(v,o,x0,y0):
    a=o[...,3:]/255.; s=np.s_[y0:y0+o.shape[0],x0:x0+o.shape[1]]; v[s]=v[s]*(1-a)+o[...,:3]*a
for i in range(N//2,N):
    o=cv2.imread(OUT+f'fog_{i}.webp',-1); over(v,o,round(meta[i-1][0]*w),round(meta[i-1][1]*hh))
for i,p in enumerate(polys): cv2.polylines(v,[(np.array(p)*[w,hh]).astype('i4')],True,(120,225,255) if i<N//2 else (170,170,160),3,cv2.LINE_AA)
cv2.imwrite(f'build/tool/preview_{NAME}.png',v)
