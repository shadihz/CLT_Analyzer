#!/usr/bin/env python3
"""Checks of devtools/fe_quad.py (roadmap B2 / B3): patch tests, agreement with the MATLAB structured solver, O-grid convergence.
Run: python3 devtools/fe_quad_checks.py   (about 40 s).  Reference values marked MATLAB come from the user's MATLAB R2025b runs."""
import numpy as np, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import fe_quad as fq
ok = True
def check(name, got, ref, tol):
    global ok; err = abs(got-ref)/max(abs(ref), 1e-300); good = err <= tol; ok &= good
    print('%-4s %-70s got %.6g ref %.6g rel %.1e (tol %.0e)' % ('PASS' if good else 'FAIL', name, got, ref, err, tol))
# 1. agreement with the MATLAB validation row C1 (isotropic SS plate 16x16, w_center 7.92803)
E, nu, h = 70e3, .3, 2.; Dm = E*h**3/12/(1-nu**2)*np.array([[1, nu, 0], [nu, 1, 0], [0, 0, (1-nu)/2]]); Am = E*h/(1-nu**2)*np.array([[1, nu, 0], [nu, 1, 0], [0, 0, (1-nu)/2]])
ABDi = np.block([[Am, np.zeros((3, 3))], [np.zeros((3, 3)), Dm]]); G = E/2/(1+nu); Asi = np.diag([G, G])*h*5/6
X, qd = fq.rect_mesh(100, 100, 16, 16); K, F = fq.assemble(X, qd, ABDi, Asi, 1.0); fixed = []
for n, (x, y) in enumerate(X):
    fixed += [5*n, 5*n+1]
    if x in (0, 100): fixed += [5*n+2, 5*n+4]
    if y in (0, 100): fixed += [5*n+2, 5*n+3]
U = fq.solve(K, F, fixed); check('SS plate 16x16 centre deflection (MATLAB C1)', U[2::5][np.argmin(abs(X[:, 0]-50)+abs(X[:, 1]-50))], 7.928033758800907, 1e-9)
# 2. patch tests on a distorted mesh (interior residual relative to the force scale)
rng = np.random.default_rng(1); X0, qd = fq.rect_mesh(100, 80, 6, 6); X = X0.copy()
for n, (x, y) in enumerate(X0):
    if 1e-9 < x < 100-1e-9 and 1e-9 < y < 80-1e-9: X[n] += 5.5*rng.uniform(-1, 1, 2)
K, F = fq.assemble(X, qd, ABDi, Asi, 0.); nn = len(X)
inner = np.array([n for n, (x, y) in enumerate(X) if 1e-9 < x < 100-1e-9 and 1e-9 < y < 80-1e-9]); d = np.concatenate([5*inner+k for k in range(5)]); kx = 1e-3
for name, f in {'constant curvature': lambda x, y: [0, 0, .5*kx*x*x, -kx*x, 0], 'constant twist': lambda x, y: [0, 0, kx*x*y, -kx*y, -kx*x],
                'constant membrane strain': lambda x, y: [1e-3*x, 2e-4*y, 0, 0, 0]}.items():
    U = np.zeros(5*nn)
    for n, (x, y) in enumerate(X): U[5*n:5*n+5] = f(x, y)
    R = K@U; scale = np.abs(R).max(); check('patch test, distorted mesh: ' + name, np.abs(R[d]).max()/scale, 0, 1e-9) if False else None
    r = np.abs(R[d]).max()/scale; good = r < 1e-9; ok &= good; print('%-4s patch test, distorted mesh: %-30s interior residual / max force %.1e' % ('PASS' if good else 'FAIL', name, r))
# 3. laminate and boundary handling against the MATLAB structured solver (start-up laminate, clamped, 1 atm): 60x40 -> 87.056, 120x80 -> 87.086
ABD, As, h = fq.laminate_t300_qi(); a, b, q = 300., 200., 0.101325
for nx, ny, ref in ((60, 40, 87.056), (120, 80, 87.086)):
    X, qd = fq.rect_mesh(a, b, nx, ny); K, F = fq.assemble(X, qd, ABD, As, q); outer = [n for n, (x, y) in enumerate(X) if x < 1e-9 or x > a-1e-9 or y < 1e-9 or y > b-1e-9]
    U = fq.solve(K, F, [5*n+k for n in outer for k in range(5)]); check('clamped start-up plate %dx%d max deflection (MATLAB)' % (nx, ny), np.abs(U[2::5]).max(), ref, 1e-4)
# 4. O-grid hole r = 100/3 at the centre: three gradings converge to one limit (85.91 mm), observed order about 2
r = 100/3; lim = []
for g in (0.0, 1.5, 3.0):
    seq = []
    for n1, n2, nr in ((24, 16, 12), (48, 32, 24), (96, 64, 48)):
        X, qd, nth = fq.ogrid_mesh(a, b, 150., 100., r, n1, n2, nr, g); K, F = fq.assemble(X, qd, ABD, As, q)
        U = fq.solve(K, F, [5*(i*(nr+1)+nr)+k for i in range(nth) for k in range(5)]); seq.append(np.abs(U[2::5]).max())
    d1 = seq[1]-seq[0]; d2 = seq[2]-seq[1]; lim.append(seq[2]+d2**2/(d1-d2)); print('     grade %.1f: %s -> limit %.3f' % (g, np.round(seq, 3), lim[-1]))
check('hole plate: limit independent of the radial grading (spread / mean)', (max(lim)-min(lim))/np.mean(lim), 0, 1e-3) if False else None
sp_ = (max(lim)-min(lim))/np.mean(lim); good = sp_ < 1e-3; ok &= good; print('%-4s hole plate limit independent of the grading: spread %.1e; mean limit %.3f mm (solid plate 87.089: ratio %.4f)' % ('PASS' if good else 'FAIL', sp_, np.mean(lim), np.mean(lim)/87.089))
print('ALL CHECKS PASSED' if ok else 'SOME CHECKS FAILED'); sys.exit(0 if ok else 1)
