"""Makes the night and dawn versions of the daytime camp picture, plus the fog texture.

Input: camp_day_raw.png and *_cutout.png in the working directory.
Requires: numpy, opencv-python.
"""
import cv2,numpy as np
rng=np.random.default_rng(4)
im=cv2.resize(cv2.imread('camp_day_raw.png'),None,fx=2,fy=2,interpolation=cv2.INTER_LANCZOS4)
H,W=im.shape[:2]; f=im.astype('f4')/255
b,g,r=cv2.split(f)
sky=((b>r+.10)&(b>.45)&(b>g*1.02)).astype('u1'); sky[int(H*.46):]=0
sky=cv2.morphologyEx(sky,cv2.MORPH_CLOSE,np.ones((9,9)))
# the sky runs unbroken from the top in each column (lamp post aside)
n,l,st,_=cv2.connectedComponentsWithStats(sky); keep=np.zeros(n,bool)
for i in range(1,n): keep[i]=st[i,4]>600
sky=keep[l].astype('f4')
ridge=np.interp(np.arange(W)/2,[0,150,300,420,445,490,530,560,612,625],[190,193,196,197,193,184,187,185,189,486])*2
sky[np.mgrid[0:H,0:W][0]>ridge[None]]=0
up=(np.mgrid[0:H,0:W][0]<ridge[None]-4)&(np.arange(W)[None]<1200); sky[up]=1
sky=cv2.GaussianBlur(sky,(0,0),1.3)[...,None]
yy,xx=np.mgrid[0:H,0:W].astype('f4'); v=yy/H; u=xx/W
def noise(w,h,octs=5,x0=4,wrap=True):
    o=np.zeros((h,w),'f4'); a=1
    for k in range(octs):
        nx=x0*2**k; ny=max(2,int(nx*h/w)); q=rng.random((ny+3,nx)).astype('f4')
        q=np.hstack([q[:,-2:],q,q[:,:2]]); s=w/nx
        big=cv2.resize(q,(int((nx+4)*s),int((ny+3)*h/ny)),interpolation=cv2.INTER_CUBIC)
        o+=a*big[:h,int(2*s):int(2*s)+w]; a*=.55
    return (o-o.min())/(o.max()-o.min())
def col(h): return np.array([int(h[i:i+2],16) for i in(4,2,0)],'f4')/255
def grad(stops):
    out=np.zeros((H,W,3),'f4')
    for c in range(3): out[...,c]=np.interp(v,[s[0] for s in stops],[col(s[1])[c] for s in stops])
    return out
lum=(f@np.array([.11,.59,.30],'f4'))[...,None]
# depth: far horizon, near foreground; the camp is below the slope line
edge=np.interp(u[0],[0,.12,.30,.55,.72,1],[.80,.76,.70,.60,.52,.24])   # top edge of the slope
far=np.clip((edge[None]-v)/.16,0,1); far=far*far*(3-2*far)*np.clip((.70-u)/.05,0,1)
fogN=noise(W,H,5,4)
def mix(a,c,m): return a*(1-m)+c*m
# NIGHT
base=mix(np.repeat(lum,3,2),f,.32)
night=np.power(base,1.25)*np.array([.40,.31,.21],'f4')*1.05
cl=noise(W,H,5,3)
ns=grad([(0,'050d16'),(.22,'0d2230'),(.44,'2a4c58')])
ns+= (np.clip(cl-.45,0,1)*.22)[...,None]*col('8FB4BC')
stars=np.zeros((H,W),'f4')
for _ in range(170):
    x,y=rng.integers(3,W-3),int(rng.random()**1.4*H*.36); stars[y,x]=rng.uniform(.5,1.3)
stars=cv2.GaussianBlur(stars,(0,0),1.0)*4.2; ns+=(stars*np.clip(1-cl*1.1,0,1))[...,None]
mx,my=W*.30,H*.15; d=np.hypot(xx-mx,yy-my)
ns+=(np.exp(-d/90)*.30)[...,None]*col('BFD9DC'); moon=np.clip((27-d)/2,0,1); ns=mix(ns,np.ones_like(ns)*col('E6EDE4'),moon[...,None]*.92)
night=mix(night,ns,sky)
fog=np.clip(far*(.55+.6*fogN),0,.93)*(1-sky[...,0])
band=np.exp(-((v-.43)/.07)**2)*np.clip(1.2-u*1.15,0,1)*(.5+.6*fogN)
F=np.clip(np.maximum(fog,band*.8),0,.93)[...,None]
fc=mix(np.ones_like(f)*col('4A6C74'),np.ones_like(f)*col('8FA9AC'),(fogN*.6)[...,None])
night=mix(night,fc*.82,F)
night*= (1-.35*np.clip(np.hypot(u-.5,(v-.5))*1.5-.45,0,1))[...,None]
# DAWN
warm=np.power(mix(np.repeat(lum,3,2),f,.62),1.12)*np.array([.62,.63,.78],'f4')
ds=grad([(0,'2c4a68'),(.20,'8a7a93'),(.34,'e29a7c'),(.45,'ffd59a')])
ds+=(np.clip(cl-.5,0,1)*.5)[...,None]*col('FFC9A0')
sd=np.hypot((xx-W*.36)*.8,yy-H*.43); ds+=(np.exp(-sd/170)*.5)[...,None]*col('FFE2A8')
dawn=mix(warm,ds,sky); dawn+=(np.exp(-sd/330)*.20*(1-sky[...,0]))[...,None]*col('FFC078')
F2=np.clip(np.maximum(far*(.12+.75*fogN)*np.clip((v-.44)/.1,0,1),band*.55),0,.75)[...,None]
dawn=mix(dawn,np.ones_like(f)*col('F0CDAE'),F2)
# DAY: a light film tone so it matches the characters
day=np.power(f,.96); day=mix(np.repeat(lum,3,2),day,.92); day=day*np.array([.93,1,1.04],'f4')
q=[cv2.IMWRITE_WEBP_QUALITY,86]
for n,i in(('night',night),('dawn',dawn),('day',day)):
    i=np.clip(i+rng.normal(0,.006,(H,W,1)).astype('f4'),0,1); cv2.imwrite(f'camp_{n}.webp',(i*255).astype('u1'),q)
# fog texture (seamless horizontally)
fw,fh=1024,512; N=noise(fw,fh,5,4); vy=np.linspace(0,1,fh)[:,None]; env=np.sin(np.pi*vy)**1.3
a=np.clip((N-.28)*1.7,0,1)*env
t=np.dstack([np.full((fh,fw),c,'f4') for c in (col('A9BEC0')*255)]+[a*255]); cv2.imwrite('fog.webp',t.astype('u1'),q)
for n in ['crow','commander','foggy','keeper']:
    o=cv2.imread(n+'_cutout.png',-1); cv2.imwrite(n+'.webp',o,[cv2.IMWRITE_WEBP_QUALITY,90])
