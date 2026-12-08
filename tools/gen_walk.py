# Front/back walk-cycle generator: ek base frame se 8-frame cycle (bob, foot-lift, sway, dress swish)
import numpy as np, sys, math
from PIL import Image

def smooth(t):
    t=np.clip(t,0,1); return t*t*(3-2*t)

def gen(path_in, base_i, H, A, ymax, xm, lift, hem=0.0, hem_top=None, tw=7, bobd=2, sway=1.0, out_path=None):
    im=Image.open(path_in).convert('RGBA'); w,h=im.size; fw=w//8
    def getf(k): return np.array(im.crop((k*fw,0,(k+1)*fw,h)))
    ys,xs=np.mgrid[0:h,0:fw]
    frames=[]
    for i in range(8):
        base=getf(i if base_i is None else base_i)   # base_i=None -> har frame apna (flame/cape anim bachti hai)
        phi=2*math.pi*i/8
        sn=math.sin(phi)
        d=round(bobd*(1-abs(sn)))                     # contact par body neeche
        liftL=round(lift*max(0,sn)); liftR=round(lift*max(0,-sn))
        dxs=round(sway*sn)
        s=np.where(ys<H,1.0,np.clip(1-(ys-H)/max(1,(ymax-H)),0,1))     # bob/sway weight (pair zameen par)
        r=np.where(ys<H,0.0,np.clip((ys-H)/max(1,(A-H)),0,1))            # foot-lift weight
        t=smooth((xs-(xm-tw))/(2.0*tw))
        lf=liftL*(1-t)+liftR*t
        sy=np.rint(ys+lf*r-d*s).astype(int)
        dx=dxs*s
        if hem and hem_top is not None:
            dx=dx+np.rint(-hem*sn*np.clip((ys-hem_top)/max(1,(A-hem_top)),0,1))
        sx=np.rint(xs-dx).astype(int)
        ok=(sy>=0)&(sy<h)&(sx>=0)&(sx<fw)
        out=np.zeros_like(base)
        out[ok]=base[sy[ok],sx[ok]]
        frames.append(out)
    sheet=np.concatenate(frames,axis=1)
    Image.fromarray(sheet,'RGBA').save(out_path or path_in)

if __name__=='__main__':
    pass
