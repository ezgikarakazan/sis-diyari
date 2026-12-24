import cv2,numpy as np
rng=np.random.default_rng(5); I='assets/images/'
im=cv2.imread('assets/images/foggy.webp',-1).astype('f4')/255; S=240
im[...,:3]*=im[...,3:]; h,w=im.shape[:2]; s=S*.66/h; im=cv2.resize(im,None,fx=s,fy=s,interpolation=cv2.INTER_AREA); h,w=im.shape[:2]
yy,xx=np.mgrid[0:S,0:S].astype('f4'); fr=[]
def put(sx,sy,dx=0,shear=0,wob=0,ph=0):
    # feet at S*.94
    v=(S*.94-yy)/sy; u=(xx-S/2-dx-shear*v)/sx+wob*np.sin(v*.09+ph)
    return cv2.remap(im,(u+w/2).astype('f4'),(h-v).astype('f4'),cv2.INTER_LINEAR,borderValue=0)
for i in range(8): # hopping run
    p=i/8*2*np.pi; k=np.cos(p); fr.append(put(1+.09*k,1-.11*k,shear=-.10*np.sin(p),wob=1.6,ph=p))
n=sum(cv2.resize(rng.random((a,a)).astype('f4'),(S,S),interpolation=cv2.INTER_CUBIC)*b for a,b in((7,.5),(15,.3),(31,.2))); n=(n-n.min())/np.ptp(n)
for i in range(8): # dissolving into light
    t=(i+.5)/8; f=put(1+.55*t,1+.35*t,wob=5*t,ph=t*6); k=np.clip((n-t*1.25+.28)/.22,0,1)*(1-t**2.2); f*=k[...,None]
    edge=np.clip(1-abs(n-t*1.25+.12)/.13,0,1)*f[...,3]/np.maximum(k,.1)*(1-t); lum=np.array([.45,.80,1.0],'f4'); f[...,:3]=np.minimum(f[...,:3]*(1+.9*t)+edge[...,None]*lum,1); f[...,3]=np.clip(np.maximum(f[...,3],edge*.9),0,1); f[...,:3]=np.minimum(f[...,:3],f[...,3:]); fr.append(f)
a=np.vstack([np.hstack(fr[r*8:r*8+8]) for r in range(2)]); A=a[...,3:]; o=np.dstack([np.where(A>0,a[...,:3]/np.maximum(A,1e-4),0),A]); cv2.imwrite(I+'foggy_frames.webp',(o*255).clip(0,255).astype('u1'),[cv2.IMWRITE_WEBP_QUALITY,86])
bg=np.array([.45,.35,.25]); cv2.imwrite('build/tool/foggy_preview.png',((a[...,:3]+bg*(1-A))*255).clip(0,255).astype('u1'))
