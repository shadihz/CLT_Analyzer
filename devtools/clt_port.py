#!/usr/bin/env python3
"""Independent Python copy of laminate theory + first-ply failure criteria (max stress, max strain, Tsai-Hill,
Tsai-Wu, Hashin) + Nx-Ny failure envelope, for T300/5208 [0/45/-45/90]s. Use it to verify an expected value
BEFORE it goes into runValidation.m. Units MPa, mm. Run: python3 devtools/clt_port.py"""
import numpy as np

# material (GPa->MPa); same data as the library row 'T300/5208 carbon/epoxy'
E1, E2, G12, n12 = 181e3, 10.3e3, 7.17e3, 0.28
Xt, Xc, Yt, Yc, S = 1500, 1500, 40, 246, 68

def T(c, s):  return np.array([[c*c, s*s, 2*c*s], [s*s, c*c, -2*c*s], [-c*s, c*s, c*c-s*s]])      # stress, global->ply
def Te(c, s): return np.array([[c*c, s*s, c*s], [s*s, c*c, -c*s], [-2*c*s, 2*c*s, c*c-s*s]])      # strain (engineering shear)

def laminate(th, t):
    n = len(th); h = n*t; z = -h/2 + np.arange(n+1)*t
    n21 = n12*E2/E1; den = 1-n12*n21
    Q = np.array([[E1/den, n12*E2/den, 0], [n12*E2/den, E2/den, 0], [0, 0, G12]])
    A = np.zeros((3, 3)); B = A.copy(); D = A.copy(); Qb = []; Tm = []; Tev = []
    for k, a in enumerate(th):
        c, s = np.cos(np.radians(a)), np.sin(np.radians(a)); tk, tek = T(c, s), Te(c, s)
        qb = np.linalg.solve(tk, Q)@tek; qb = (qb+qb.T)/2; Qb.append(qb); Tm.append(tk); Tev.append(tek)
        A += qb*(z[k+1]-z[k]); B += qb*(z[k+1]**2-z[k]**2)/2; D += qb*(z[k+1]**3-z[k]**3)/3
    return dict(n=n, h=h, z=z, ABD=np.block([[A, B], [B, D]]), Qb=Qb, Tm=Tm, Te=Tev)

def ply_states(lam, load):
    """stresses (ply axes) and strains at bottom and top of every ply for a load [N;M] (no hygrothermal part)"""
    sol = np.linalg.solve(lam['ABD'], load); e0, kap = sol[:3], sol[3:]; sig = []; eps = []
    for k in range(lam['n']):
        for zz in (lam['z'][k], lam['z'][k+1]):
            e = e0 + zz*kap; sig.append(lam['Tm'][k]@(lam['Qb'][k]@e)); eps.append(lam['Te'][k]@e)
    return np.array(sig), np.array(eps)

def quadSR(a, b, c):
    if c >= 0: return 0.0
    if abs(a) < 1e-30: return -c/b if b > 0 else np.inf
    d = b*b-4*a*c
    if d < 0: return np.inf
    r = [x for x in ((-b+np.sqrt(d))/(2*a), (-b-np.sqrt(d))/(2*a)) if x > 0]
    return min(r) if r else np.inf

def SRrow(sm, em, crit):
    """strength ratio of one ply surface (sm stress, em strain in ply axes, mechanical load only)"""
    qf = lambda P, p: quadSR(sm@P@sm, p@sm, -1.0)
    if crit in (1, 2):
        x, lim = (sm, [(Xt, Xc), (Yt, Yc), (S, S)]) if crit == 1 else (em, [(Xt/E1, Xc/E1), (Yt/E2, Yc/E2), (S/G12, S/G12)])
        R = [(At/x[j] if x[j] > 0 else Ac/-x[j]) for j, (At, Ac) in enumerate(lim) if x[j] != 0]
        return min(R) if R else np.inf
    if crit == 3:
        X = Xt if sm[0] >= 0 else Xc; Y = Yt if sm[1] >= 0 else Yc
        return qf(np.array([[1/X**2, -1/(2*X**2), 0], [-1/(2*X**2), 1/Y**2, 0], [0, 0, 1/S**2]]), np.zeros(3))
    if crit == 4:
        F1 = 1/Xt-1/Xc; F2 = 1/Yt-1/Yc; F11 = 1/(Xt*Xc); F22 = 1/(Yt*Yc); F66 = 1/S**2; F12 = -0.5*np.sqrt(F11*F22)
        return qf(np.array([[F11, F12, 0], [F12, F22, 0], [0, 0, F66]]), np.array([F1, F2, 0]))
    Pf = np.diag([1/Xt**2, 0, 1/S**2]) if sm[0] >= 0 else np.diag([1/Xc**2, 0, 0])
    if sm[1] >= 0: Pm = np.diag([0, 1/Yt**2, 1/S**2]); pm = np.zeros(3)
    else:
        S23 = Yc/(2*np.tan(np.radians(53))); Pm = np.diag([0, 1/(2*S23)**2, 1/S**2]); pm = np.array([0, ((Yc/(2*S23))**2-1)/Yc, 0])
    return min(qf(Pf, np.zeros(3)), qf(Pm, pm))

if __name__ == '__main__':
    lam = laminate([0, 45, -45, 90, 90, -45, 45, 0], 0.125)
    s1, e1 = ply_states(lam, np.array([1, 0, 0, 0, 0, 0.])); s2, e2 = ply_states(lam, np.array([0, 1, 0, 0, 0, 0.]))
    names = ['max stress', 'max strain', 'Tsai-Hill', 'Tsai-Wu', 'Hashin']
    for crit, nm in enumerate(names, 1):
        sr = []
        for psi in range(0, 360, 4):
            c, s = np.cos(np.radians(psi)), np.sin(np.radians(psi))
            sr.append(min(SRrow(c*s1[r]+s*s2[r], c*e1[r]+s*e2[r], crit) for r in range(len(s1))))
        sr = np.array(sr); print(f'{nm:11s} envelope radius: min {sr.min():8.2f}  max {sr[np.isfinite(sr)].max():9.2f} N/mm   (Nx = +1 direction: {sr[0]:.2f})')
