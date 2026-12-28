"""Renders the town's buildings: python3 tool/render_buildings.py"""
import ctypes,cv2,numpy as np
L=ctypes.CDLL('build/tool/libbuilding.so');L.render.argtypes=[ctypes.c_int,ctypes.c_int,ctypes.c_void_p]
S=640
for i,name in enumerate(['library','barracks']):
    o=np.zeros((S*2,S*2,4),'f4');L.render(i,S*2,o.ctypes.data)
    q=cv2.resize(o,(S,S),interpolation=cv2.INTER_AREA);a=q[...,3:];rgb=np.where(a>0,q[...,:3]/np.maximum(a,1e-4),0)
    cv2.imwrite(f'assets/images/{name}.webp',(np.dstack([rgb[...,::-1],a])*255).clip(0,255).astype('u1'),[cv2.IMWRITE_WEBP_QUALITY,90])
