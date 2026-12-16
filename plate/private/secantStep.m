function [st,ratio] = secantStep(c,lam,ratio)
% Module: plate (private)  |  used by: secantPath
% secant fixed point at the load factor lam (roadmap E9): one linear pass c.solve(ABD of the ratios, lam) of the mesh, new ratios from its
% centre strains, until they change by less than 1e-10 (as cltSecant; at most 200 passes). c: T, rp (secantLaw), solve.
% st: the pass state plus iter, ok (the state belongs to the returned ratio)
for it = 1:200
    st = c.solve(secantABD(c.T,ratio),lam); st.iter = it; st.ok = false;
    r1 = plySecant(c.T,c.rp,st.e6);
    if max(abs(r1 - ratio),[],'all') < 1e-10, st.ok = true; return; end
    ratio = r1;
end
end
