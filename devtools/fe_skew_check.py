# Independent check of the B2 quadrilateral plate (MATLAB plateSkewMesh + plateSolveQ with inclined hard-SS edges).
# Parallelogram corners (0,0)(100,0)(130,60)(30,60), 16x12, isotropic h=2, q=0.01: MATLAB max|w| = 0.02065372307 (user's R2025b); this script reproduces it to 10 digits.
# Run: python3 devtools/fe_skew_check.py  (needs devtools/fe_quad.py; constraints solved by null space, not by the MATLAB frame transformation)
import numpy as np, sys
import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import fe_quad as fq
E,nu,h=70e3,.3,2.; f=lambda c:c*np.array([[1,nu,0],[nu,1,0],[0,0,(1-nu)/2]])
A=f(E*h/(1-nu**2)); D=f(E*h**3/12/(1-nu**2)); ABD=np.block([[A,np.zeros((3,3))],[np.zeros((3,3)),D]]); G=E/2/(1+nu); As=np.diag([G,G])*h*5/6
C=np.array([[0,0],[100,0],[130,60],[30,60.]]); nx,ny=16,12
X=[];
for j in range(ny+1):
    for i in range(nx+1):
        s,t=i/nx,j/ny; X.append((1-s)*(1-t)*C[0]+s*(1-t)*C[1]+s*t*C[2]+(1-s)*t*C[3])
X=np.array(X); id=lambda i,j:i+j*(nx+1)
qd=np.array([[id(i,j),id(i+1,j),id(i+1,j+1),id(i,j+1)] for j in range(ny) for i in range(nx)])
K,F=fq.assemble(X,qd,ABD,As,0.01)
nn=len(X); rows=[]
def onseg(p,a,b): 
    d=b-a; t=np.dot(p-a,d)/np.dot(d,d); return -1e-9<=t<=1+1e-9 and np.linalg.norm(p-(a+t*d))<1e-7
for n,p in enumerate(X):
    for a,b in ((0,1),(1,2),(3,2),(0,3)):
        if onseg(p,C[a],C[b]):
            tg=(C[b]-C[a])/np.linalg.norm(C[b]-C[a]); r=np.zeros(5*nn); r[5*n+2]=1; rows.append(r)
            r=np.zeros(5*nn); r[5*n+3]=tg[0]; r[5*n+4]=tg[1]; rows.append(r)
Cm=np.array(rows)
free=np.array([k for k in range(5*nn) if k%5>=2]); Kf=K[np.ix_(free,free)]; Cf=Cm[:,free]
# remove duplicate rows (corner nodes): least-squares KKT with rank-revealing
u,s,vt=np.linalg.svd(Cf,full_matrices=False); r=(s>1e-9).sum(); N=np.linalg.svd(Cf)[2][r:].T   # nullspace
Uf=N@np.linalg.solve(N.T@Kf@N,N.T@F[free])
print('python max|w| = %.10g'%np.abs(Uf[0::3]).max())
