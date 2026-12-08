import numpy as np, sys, json
from PIL import Image
from scipy import ndimage
def load(p):
    im=np.array(Image.open(p).convert("RGBA")).astype(np.int32)
    r,g,b,a=im[...,0],im[...,1],im[...,2],im[...,3]
    m=np.maximum(r,b); spill=g>m
    im[...,1]=np.where(spill,np.minimum(g,m+ (g-m)//4),g)
    # kill very greenish semi-transparent fringe
    a2=np.where((g>r+60)&(g>b+60)&(a<250),0,a); im[...,3]=a2
    return im.astype(np.uint8)
def comps(im,dil=10,minarea=3000):
    mask=im[...,3]>40
    lab,n=ndimage.label(ndimage.binary_dilation(mask,iterations=dil))
    out=[]
    for i,sl in enumerate(ndimage.find_objects(lab)):
        area=(mask[sl]&(lab[sl]==i+1)).sum()
        if area<minarea: continue
        sub=im[sl].copy(); sub[...,3]=np.where(lab[sl]==i+1,sub[...,3],0)
        ys,xs=np.where(sub[...,3]>40); sub=sub[ys.min():ys.max()+1,xs.min():xs.max()+1]
        out.append(((sl[0].start+sl[0].stop)/2,(sl[1].start+sl[1].stop)/2,sub))
    return out
def order(cs,rows):
    cs=sorted(cs,key=lambda c:c[0])
    if rows==1: return sorted(cs,key=lambda c:c[1])
    ys=[c[0] for c in cs]; thr=(min(ys)+max(ys))/2
    top=sorted([c for c in cs if c[0]<thr],key=lambda c:c[1]); bot=sorted([c for c in cs if c[0]>=thr],key=lambda c:c[1])
    return top+bot
if __name__=="__main__":
    for f,rows in [("hero_sheet_a.png",1),("hero_sheet_b.png",1),("goose_sheet.png",2),("items_sheet.png",2),("terrain_sheet.png",2),("props_sheet.png",2)]:
        cs=order(comps(load(f)),rows)
        print(f,[ (c[2].shape[1],c[2].shape[0]) for c in cs])
        for i,c in enumerate(cs): Image.fromarray(c[2]).save(f"cut_{f[:-4]}_{i}.png")
