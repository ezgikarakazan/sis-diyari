import ctypes,numpy as np,cv2,sys
L=ctypes.CDLL('build/tool/libsoldier.so');L.render.argtypes=[ctypes.c_int,ctypes.c_int,ctypes.c_float,ctypes.c_int,ctypes.c_void_p]
S=int(sys.argv[1]) if len(sys.argv)>1 else 240; SS=2
def fr(T,a,f):
    N=S*SS;o=np.zeros((N,N,4),'f4');L.render(T,a,f,N,o.ctypes.data)
    q=cv2.resize(o,(S,S),interpolation=cv2.INTER_AREA);A=q[...,3:];rgb=np.where(A>0,q[...,:3]/np.maximum(A,1e-4),0);return np.dstack([rgb[...,::-1],A])
if __name__=='__main__':
    # one 4-row block per type: 6 idle, 10 run, 8 strike, 8 cheer frames
    sheets=[]
    for T in range(4):
        fs=[fr(T,0,i/6) for i in range(6)]+[fr(T,1,i/10) for i in range(10)]+[fr(T,2,i/8) for i in range(8)]+[fr(T,3,i/8) for i in range(8)]
        im=np.vstack([np.hstack(fs[r*8:r*8+8]) for r in range(4)]);cv2.imwrite(f'build/tool/soldier_{T}.png',np.clip(im*255,0,255).astype('u1'));sheets.append(im)
    cv2.imwrite('assets/images/soldiers.webp',np.clip(np.vstack(sheets)*255,0,255).astype('u1'),[cv2.IMWRITE_WEBP_QUALITY,88])
