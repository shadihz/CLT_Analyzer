#!/usr/bin/env python3
"""Independent check of the start-up example (T300/5208 [0/45/-45/90]s, 300x200, hole at the centre, SSSS, pressure 0.001 MPa,
mesh 100x100): max w, max Tsai-Wu FI, sigma_x of the critical ply on the bottom surface. Usage: python3 devtools/hole_check.py <hole radius mm>
Reproduces the GUI within 0.5 percent (w) and a few percent (FI, depends on the staircase hole mask). Needs numpy + scipy."""
import numpy as np, scipy.sparse as sp, scipy.sparse.linalg as spl
exec(open(__file__.replace("hole_check.py","fe_port.py")).read().split("if __name__")[0])
E1,E2,G12,n12=181e3,10.3e3,7.17e3,0.28; G13=G12; G23=3.679e3
Xt=Xc=1500.; Yt=40.; Yc=246.; S=68.
ang=[0,45,-45,90,90,-45,45,0]; t=0.125; n=len(ang); h=n*t; z=-h/2+t*np.arange(n+1)
n21=n12*E2/E1; d=1-n12*n21; Q=np.array([[E1/d,n12*E2/d,0],[n12*E2/d,E2/d,0],[0,0,G12]])
def Tm(c,s): return np.array([[c*c,s*s,2*c*s],[s*s,c*c,-2*c*s],[-c*s,c*s,c*c-s*s]])
def Qb(a):
    c,s=np.cos(np.radians(a)),np.sin(np.radians(a)); Ti=np.linalg.inv(Tm(c,s)); R=np.diag([1,1,2.])
    return Ti@Q@R@Tm(c,s)@np.linalg.inv(R)
Qbs=[Qb(a) for a in ang]
A=sum(Qbs[k]*t for k in range(n)); D=sum(Qbs[k]*(z[k+1]**3-z[k]**3)/3 for k in range(n))
ABD=np.block([[A,np.zeros((3,3))],[np.zeros((3,3)),D]])
As=np.zeros((2,2))
for a in ang:
    c,s=np.cos(np.radians(a)),np.sin(np.radians(a))
    q55=G13*c*c+G23*s*s; q44=G23*c*c+G13*s*s; q45=(G13-G23)*c*s; As+=5/6*t*np.array([[q55,q45],[q45,q44]])
import sys
r=float(sys.argv[1]); a_,b_,nx,ny,q,cx,cy=300.,200.,100,100,1e-3,150.,100.
hx=a_/nx/2; hy=b_/ny/2; g=1/np.sqrt(3); Ke=np.zeros((20,20))
for xi in (-g,g):
    for et in (-g,g):
        B,Bs=Bmat(xi,et,hx,hy); Ke+=(B.T@ABD@B+Bs.T@As@Bs)*hx*hy
nn=(nx+1)*(ny+1); rows=[];cols=[];vals=[]; F=np.zeros(5*nn); act=np.zeros(nx*ny,bool); used=np.zeros(nn,bool); els=[]
for ey in range(ny):
    for ex in range(nx):
        xc=(ex+.5)*a_/nx; yc=(ey+.5)*b_/ny; k=ex+ey*nx; act[k]=(xc-cx)**2+(yc-cy)**2>r**2
        n1=ex+ey*(nx+1); nd=[n1,n1+1,n1+1+nx+1,n1+nx+1]; els.append(nd)
        if not act[k]: continue
        ed=np.concatenate([5*m+np.arange(5) for m in nd]); I,J=np.meshgrid(ed,ed,indexing='ij')
        rows.append(I.ravel()); cols.append(J.ravel()); vals.append(Ke.ravel()); used[nd]=True
        for m in nd: F[5*m+2]+=q*(a_/nx)*(b_/ny)/4
K=sp.csr_matrix((np.concatenate(vals),(np.concatenate(rows),np.concatenate(cols))),shape=(5*nn,5*nn))
fixed=set()
for j in range(ny+1):
    for i in range(nx+1):
        m=i+j*(nx+1); fixed|={5*m,5*m+1}
        if not used[m]: fixed|={5*m+2,5*m+3,5*m+4}
        if i in (0,nx): fixed|={5*m+2,5*m+4}
        if j in (0,ny): fixed|={5*m+2,5*m+3}
free=np.array(sorted(set(range(5*nn))-fixed)); U=np.zeros(5*nn); U[free]=spl.spsolve(K[free][:,free].tocsc(),F[free])
w=U[2::5]; im=np.argmax(np.abs(w)); print('max|w| = %.4f mm at x=%.1f y=%.1f   (GUI: 3.2521 at 120.0, 90.0)'%(abs(w[im]),(im%(nx+1))*a_/nx,(im//(nx+1))*b_/ny))
B0,_=Bmat(0,0,hx,hy); E=nx*ny
F11=1/(Xt*Xc); F22=1/(Yt*Yc); F66=1/S**2; F12=-0.5*np.sqrt(F11*F22); F1=1/Xt-1/Xc; F2=1/Yt-1/Yc
sxb=np.full((E,n),np.nan); FI=np.full((E,n,2),np.nan)   # [elem, ply, surface 0=bottom 1=top]
for k,nd in enumerate(els):
    if not act[k]: continue
    ed=np.concatenate([5*m+np.arange(5) for m in nd]); kap=(B0@U[ed])[3:]
    for p,a in enumerate(ang):
        c,s=np.cos(np.radians(a)),np.sin(np.radians(a))
        for sf,zz in enumerate((z[p],z[p+1])):
            sg=Qbs[p]@(zz*kap); s12=Tm(c,s)@sg
            if sf==0: sxb[k,p]=sg[0]
            FI[k,p,sf]=F11*s12[0]**2+F22*s12[1]**2+F66*s12[2]**2+2*F12*s12[0]*s12[1]+F1*s12[0]+F2*s12[1]
fm=np.nanmax(FI); k,p,sf=np.unravel_index(np.nanargmax(FI),FI.shape)
print('max FI = %.3f in element at (%.1f, %.1f), ply %d   (GUI: 0.141 at (115.5, 91.0), ply 8)'%(fm,((k%nx)+.5)*a_/nx,((k//nx)+.5)*b_/ny,p+1))
FIe=np.where(np.isnan(FI),-1,FI); crit=np.argmax(np.max(FIe,axis=2),axis=1)
sx_crit=np.array([sxb[e,crit[e]] if act[e] else np.nan for e in range(E)])
S2=sx_crit.reshape(ny,nx)
print('critical ply, bottom surface: sigma_x min %.1f max %.1f   (GUI colour range about -50 ... +25)'%(np.nanmin(S2),np.nanmax(S2)))
ey=int(cy/(b_/ny))-0
xs=lambda i:(i+.5)*a_/nx
print('along y=100, x=100..120:',[(round(xs(i),1),round(S2[ey,i],1)) for i in (33,34,36,38,39)])
print('along y=100, x=180..200 (GUI: -8.2 at the hole, +1.9 at x=200):',[(round(xs(i),1),round(S2[ey,i],1)) for i in (61,62,64,66,68,99)])
print('GUI path: +2.1 at x=100 falling to -8.0 at the hole edge; python x=100:',round(S2[ey,33],1),'last element before the hole:',round(S2[ey,38],1))
imin=np.unravel_index(np.nanargmin(S2),S2.shape); print('min sigma_x at (%.1f, %.1f)'%(xs(imin[1]),(imin[0]+.5)*b_/ny), 'critical ply there:',crit[imin[0]*nx+imin[1]]+1)
print('fixed ply 1 (0 deg) bottom: sigma_x min %.1f max %.1f'%(np.nanmin(sxb[:,0]),np.nanmax(sxb[:,0])))
print('fixed ply 1 along y=100 near hole:',[round(sxb[ey*nx+i,0],1) for i in (33,36,38,39)])
