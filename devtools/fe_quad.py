#!/usr/bin/env python3
"""Independent Python model for roadmap B2 / B3: general quadrilateral Mindlin plate element (isoparametric MITC4, same 5 DOF
layout [u v w bx by] and sign conventions as the MATLAB code: shear = w,x + bx, w,y + by) and mesh generators (structured
rectangle, O-grid around a circular hole). Units mm, N, MPa. Used to verify the numerics before the MATLAB port."""
import numpy as np, scipy.sparse as sp, scipy.sparse.linalg as spl
GP = 1/np.sqrt(3); XN = np.array([-1, 1, 1, -1.]); EN = np.array([-1, -1, 1, 1.])

def shape(xi, et):
    return .25*(1+XN*xi)*(1+EN*et), .25*XN*(1+EN*et), .25*EN*(1+XN*xi)

def jac(xy, xi, et):
    N, Nxi, Net = shape(xi, et)
    return N, Nxi, Net, np.array([[Nxi@xy[:, 0], Nxi@xy[:, 1]], [Net@xy[:, 0], Net@xy[:, 1]]])

def elem_B(xy, xi, et):
    N, Nxi, Net, J = jac(xy, xi, et); detJ = np.linalg.det(J); Ji = np.linalg.inv(J)
    Nx = Ji[0, 0]*Nxi + Ji[0, 1]*Net; Ny = Ji[1, 0]*Nxi + Ji[1, 1]*Net
    B = np.zeros((6, 20))
    for i in range(4):
        c = 5*i
        B[0, c] = Nx[i]; B[1, c+1] = Ny[i]; B[2, c] = Ny[i]; B[2, c+1] = Nx[i]
        B[3, c+3] = Nx[i]; B[4, c+4] = Ny[i]; B[5, c+3] = Ny[i]; B[5, c+4] = Nx[i]
    def cov(xp, ep, which):
        Np, Nxip, Netp, Jp = jac(xy, xp, ep); r = np.zeros(20)
        for i in range(4):
            c = 5*i
            if which == 0: r[c+2] = Nxip[i]; r[c+3] = Jp[0, 0]*Np[i]; r[c+4] = Jp[0, 1]*Np[i]
            else:          r[c+2] = Netp[i]; r[c+3] = Jp[1, 0]*Np[i]; r[c+4] = Jp[1, 1]*Np[i]
        return r
    gxi = .5*(1-et)*cov(0, -1, 0) + .5*(1+et)*cov(0, 1, 0)       # MITC4 tying points C(0,-1), A(0,1)
    get = .5*(1-xi)*cov(-1, 0, 1) + .5*(1+xi)*cov(1, 0, 1)       # B(-1,0), D(1,0)
    Bs = Ji @ np.vstack([gxi, get])                               # [gx; gy] = J^-1 [g_xi; g_eta]
    return B, Bs, detJ

def elem_K(xy, ABD, As):
    K = np.zeros((20, 20))
    for xi in (-GP, GP):
        for et in (-GP, GP):
            B, Bs, dJ = elem_B(xy, xi, et); K += dJ*(B.T@ABD@B + Bs.T@As@Bs)
    return K

def elem_F(xy, q):
    f = np.zeros(20)
    for xi in (-GP, GP):
        for et in (-GP, GP):
            N, _, _, J = jac(xy, xi, et); dJ = np.linalg.det(J)
            for i in range(4): f[5*i+2] += q*N[i]*dJ
    return f

def assemble(X, quads, ABD, As, q):
    nn = len(X); rows = []; cols = []; vals = []; F = np.zeros(5*nn)
    for e in quads:
        xy = X[e]; K = elem_K(xy, ABD, As); ed = np.concatenate([5*n+np.arange(5) for n in e])
        I, J = np.meshgrid(ed, ed, indexing='ij'); rows.append(I.ravel()); cols.append(J.ravel()); vals.append(K.ravel())
        F[ed] += elem_F(xy, q)
    K = sp.csr_matrix((np.concatenate(vals), (np.concatenate(rows), np.concatenate(cols))), shape=(5*nn, 5*nn))
    return K, F

def solve(K, F, fixed):
    free = np.array(sorted(set(range(len(F))) - set(fixed))); U = np.zeros(len(F))
    U[free] = spl.spsolve(K[free][:, free].tocsc(), F[free]); return U

def rect_mesh(a, b, nx, ny):
    xs = np.linspace(0, a, nx+1); ys = np.linspace(0, b, ny+1)
    X = np.array([[x, y] for y in ys for x in xs]); q = []
    for j in range(ny):
        for i in range(nx):
            n1 = i + j*(nx+1); q.append([n1, n1+1, n1+1+nx+1, n1+nx+1])
    return X, np.array(q)

def ogrid_mesh(a, b, cx, cy, r, n1, n2, nr, grade=0.0):
    """Rectangle a x b with a circular hole (cx, cy, r): polar-to-rectangle mapping. n1 elements along each x-side sector
    (bottom, top), n2 along each y-side sector (left, right); nr radial layers; grade > 0 clusters radial layers at the hole."""
    corners = np.array([[a, 0], [a, b], [0, b], [0, 0]], float); ang = np.arctan2(corners[:, 1]-cy, corners[:, 0]-cx)  # BR, TR, TL, BL
    ang = np.mod(ang, 2*np.pi); start = ang[3]                          # BL corner angle, then CCW: BL -> BR -> TR -> TL -> BL
    seq = [ang[3], ang[0], ang[1], ang[2], ang[3]+2*np.pi]
    seq = [seq[0]] + [np.mod(s-seq[0], 2*np.pi)+seq[0] if k < 4 else s for k, s in enumerate(seq[1:], 1)]
    counts = [n1, n2, n1, n2]; th = []
    for k in range(4):
        t = np.linspace(seq[k], seq[k+1], counts[k], endpoint=False); th.extend(t)
    th = np.array(th); nth = len(th)
    d = np.stack([np.cos(th), np.sin(th)], 1)
    with np.errstate(divide='ignore'):
        tx = np.where(d[:, 0] > 1e-14, (a-cx)/d[:, 0], np.where(d[:, 0] < -1e-14, (0-cx)/d[:, 0], np.inf))
        ty = np.where(d[:, 1] > 1e-14, (b-cy)/d[:, 1], np.where(d[:, 1] < -1e-14, (0-cy)/d[:, 1], np.inf))
    rho = np.minimum(tx, ty)
    j = np.arange(nr+1)/nr; s = j if grade == 0 else (np.exp(grade*j)-1)/(np.exp(grade)-1)
    X = np.zeros((nth*(nr+1), 2))
    for i in range(nth):
        for jj in range(nr+1):
            X[i*(nr+1)+jj] = [cx, cy] + (r + s[jj]*(rho[i]-r))*d[i]
    quads = []
    for i in range(nth):
        i2 = (i+1) % nth
        for jj in range(nr):
            quads.append([i*(nr+1)+jj, i*(nr+1)+jj+1, i2*(nr+1)+jj+1, i2*(nr+1)+jj])      # counter-clockwise
    return X, np.array(quads), nth

def laminate_t300_qi(t=0.125, ang=(0, 45, -45, 90, 90, -45, 45, 0)):
    E1, E2, G12, n12 = 181e3, 10.3e3, 7.17e3, 0.28; G13 = G12; G23 = 3.679e3
    n = len(ang); h = n*t; z = -h/2 + t*np.arange(n+1); n21 = n12*E2/E1; d = 1-n12*n21
    Q = np.array([[E1/d, n12*E2/d, 0], [n12*E2/d, E2/d, 0], [0, 0, G12]])
    def Tm(c, s): return np.array([[c*c, s*s, 2*c*s], [s*s, c*c, -2*c*s], [-c*s, c*s, c*c-s*s]])
    Qb = []
    for a_ in ang:
        c, s = np.cos(np.radians(a_)), np.sin(np.radians(a_)); Ti = np.linalg.inv(Tm(c, s)); Rm = np.diag([1, 1, 2.])
        Qb.append(Ti@Q@Rm@Tm(c, s)@np.linalg.inv(Rm))
    A = sum(Qb[k]*t for k in range(n)); D = sum(Qb[k]*(z[k+1]**3-z[k]**3)/3 for k in range(n))
    ABD = np.block([[A, np.zeros((3, 3))], [np.zeros((3, 3)), D]]); As = np.zeros((2, 2))
    for a_ in ang:
        c, s = np.cos(np.radians(a_)), np.sin(np.radians(a_)); q55 = G13*c*c+G23*s*s; q44 = G23*c*c+G13*s*s; q45 = (G13-G23)*c*s
        As += 5/6*t*np.array([[q55, q45], [q45, q44]])
    return ABD, As, h
