#!/usr/bin/env python3
"""Independent Python copy of the plate finite element (Mindlin / MITC4, rectangular mesh, 5 DOF per node).
Purpose: verify an EXPECTED value before it is written into runValidation.m (the assistant has no MATLAB).
Run `python3 devtools/fe_port.py` to reproduce the reference numbers quoted in docs/PROJECT_CONTEXT.md.
Units mm, N, MPa. Shear stiffness: G13 = G, G23 = E/2.8, kappa = 5/6 (same as shearStiffness.m)."""
import numpy as np

def shp(xi, et, hx, hy):
    xn = np.array([-1, 1, 1, -1.]); en = np.array([-1, -1, 1, 1.])
    return .25*(1+xn*xi)*(1+en*et), .25*xn*(1+en*et)/hx, .25*en*(1+xn*xi)/hy

def sfull(xi, et, hx, hy):
    N, Nx, Ny = shp(xi, et, hx, hy); B = np.zeros((2, 20))
    for i in range(4):
        c = 5*i; B[0, c+2] = Nx[i]; B[0, c+3] = N[i]; B[1, c+2] = Ny[i]; B[1, c+4] = N[i]
    return B

def Bmat(xi, et, hx, hy):
    """membrane+bending B (6x20) and MITC4 assumed shear B (2x20)"""
    _, Nx, Ny = shp(xi, et, hx, hy); B = np.zeros((6, 20))
    for i in range(4):
        c = 5*i
        B[0, c] = Nx[i]; B[1, c+1] = Ny[i]; B[2, c] = Ny[i]; B[2, c+1] = Nx[i]
        B[3, c+3] = Nx[i]; B[4, c+4] = Ny[i]; B[5, c+3] = Ny[i]; B[5, c+4] = Nx[i]
    a = sfull(0, -1, hx, hy); c_ = sfull(0, 1, hx, hy); d = sfull(-1, 0, hx, hy); b = sfull(1, 0, hx, hy)
    Bs = np.vstack([.5*(1-et)*a[0] + .5*(1+et)*c_[0], .5*(1-xi)*d[1] + .5*(1+xi)*b[1]])
    return B, Bs

def build(nu, n, a, h, E=70e3):
    """isotropic plate: ABD, element stiffness (square elements a/n), D11, dx"""
    A = E*h/(1-nu**2)*np.array([[1, nu, 0], [nu, 1, 0], [0, 0, (1-nu)/2]])
    D = E*h**3/12/(1-nu**2)*np.array([[1, nu, 0], [nu, 1, 0], [0, 0, (1-nu)/2]])
    ABD = np.block([[A, np.zeros((3, 3))], [np.zeros((3, 3)), D]]); G = E/2/(1+nu)
    As = np.array([[G, 0], [0, E/2.8]])*h*5/6
    dx = a/n; hx = dx/2; g = 1/np.sqrt(3); Ke = np.zeros((20, 20))
    for xi in (-g, g):
        for et in (-g, g):
            B, Bs = Bmat(xi, et, hx, hx); Ke += (B.T@ABD@B + Bs.T@As@Bs)*hx*hx
    return ABD, Ke, D[0, 0], dx

def assemble(Ke, n, active=None):
    nn = (n+1)**2; K = np.zeros((5*nn, 5*nn))
    for ey in range(n):
        for ex in range(n):
            if active is not None and not active[ex+ey*n]: continue
            n1 = ex+ey*(n+1); nd = [n1, n1+1, n1+1+n+1, n1+n+1]
            ed = np.concatenate([5*m+np.arange(5) for m in nd]); K[np.ix_(ed, ed)] += Ke
    return K

def solve(K, F, fixed, nn, stab=True):
    fixed = sorted(set(fixed)); free = [k for k in range(5*nn) if k not in fixed]
    Kf = K[np.ix_(free, free)]
    if stab: Kf = Kf + 1e-9*np.mean(np.diag(K)[0::5])*np.diag([1.0 if (k % 5) < 2 else 0 for k in free])
    U = np.zeros(5*nn); U[free] = np.linalg.solve(Kf, F[free]); return U

def ss_fixed(n, nn):
    fx = []
    for j in range(n+1):
        for i in range(n+1):
            m = i+j*(n+1)
            if i in (0, n): fx += [5*m+2, 5*m+4]
            if j in (0, n): fx += [5*m+2, 5*m+3]
    return fx

if __name__ == '__main__':
    a, h, n, q, nu = 100., 2., 16, 1., 0.3
    ABD, Ke, D, dx = build(nu, n, a, h); K = assemble(Ke, n); nn = (n+1)**2
    Fq = np.zeros(5*nn)
    for ey in range(n):
        for ex in range(n):
            n1 = ex+ey*(n+1)
            for m in [n1, n1+1, n1+1+n+1, n1+n+1]: Fq[5*m+2] += q*dx*dx/4
    ctr = 5*((n//2)+(n//2)*(n+1))
    U = solve(K, Fq, ss_fixed(n, nn), nn); w = U[ctr+2]
    print(f'SS plate, uniform pressure: w_c = {w:.4f}   thin-plate 0.00406 q a^4/D = {0.00406*q*a**4/D:.4f}   (MATLAB C1: 7.9287)')
    fx = []
    for j in range(n+1):
        for i in range(n+1):
            m = i+j*(n+1)
            if i in (0, n) or j in (0, n): fx += [5*m+2, 5*m+3, 5*m+4]
    w = solve(K, Fq, fx, nn)[ctr+2]; print(f'clamped plate: w_c = {w:.4f}   thin-plate 0.00126 q a^4/D = {0.00126*q*a**4/D:.4f}   (MATLAB C6: 2.4804)')
    Fp = np.zeros(5*nn); Fp[ctr+2] = 1000.
    w = solve(K, Fp, ss_fixed(n, nn), nn)[ctr+2]; print(f'point load 1000 N: w_c = {w:.4f}   thin-plate 0.01160 P a^2/D = {0.01160*1000*a**2/D:.4f}   (MATLAB C7: 2.274)')
    # cutout by element masking: right half removed == directly built 50 x 100 plate
    nx, ny = 16, 16
    def plate_masked(cut_x):
        active = np.array([((ex+.5)*dx <= cut_x) for ey in range(ny) for ex in range(nx)])
        Km = assemble(Ke, n, active); F = np.zeros(5*nn); used = np.zeros(nn, bool); fixed = []
        for ey in range(ny):
            for ex in range(nx):
                if not active[ex+ey*nx]: continue
                n1 = ex+ey*(nx+1); nd = [n1, n1+1, n1+1+nx+1, n1+nx+1]; used[nd] = True
                for m in nd: F[5*m+2] += q*dx*dx/4
        for j in range(ny+1):
            for i in range(nx+1):
                m = i+j*(nx+1)
                if not used[m]: fixed += [5*m+k for k in range(5)]; continue
                if abs(i*dx) < 1e-9 or abs(i*dx-cut_x) < 1e-9: fixed += [5*m+2, 5*m+4]
                if j in (0, ny): fixed += [5*m+2, 5*m+3]
        return solve(Km, F, fixed, nn)
    U1 = plate_masked(50.)
    ABD2, Ke2, _, _ = build(nu, 16, 100., h); n2 = 8
    K2 = np.zeros((5*9*17, 5*9*17)); F2 = np.zeros(5*9*17)
    for ey in range(16):
        for ex in range(8):
            n1 = ex+ey*9; nd = [n1, n1+1, n1+1+9, n1+9]; ed = np.concatenate([5*m+np.arange(5) for m in nd]); K2[np.ix_(ed, ed)] += Ke2
            for m in nd: F2[5*m+2] += q*dx*dx/4
    fx2 = []
    for j in range(17):
        for i in range(9):
            m = i+j*9
            if i in (0, 8): fx2 += [5*m+2, 5*m+4]
            if j in (0, 16): fx2 += [5*m+2, 5*m+3]
    U2 = solve(K2, F2, fx2, 9*17)
    print(f'cutout x>50 vs direct 50x100 plate: w(25,50) = {U1[5*(4+8*17)+2]:.6f} vs {U2[5*(4+8*9)+2]:.6f}   (MATLAB H1 identical)')
