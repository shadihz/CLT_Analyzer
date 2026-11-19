function [st,ratio] = secantStep(c,Fs,ratio)
% Module: plate (private)  |  used by: plateSecant
% secant fixed point at the load Fs (roadmap E9): build the stiffness from the ply ratios, solve, take the new ratios from the
% element strains, until they change by less than 1e-10 (as cltSecant; at most 200 passes). c: P, g, md, fixed, free, map, mpc,
% amode, T, rp. st: K, Kf, uv, ks, mpc, Uf, e6, iter, ok (the state belongs to the returned ratio)
P = c.P; g = c.g; st.ok = false;
for it = 1:200
    st.K = plateStiffnessE(P,g,secantABD(c.T,ratio)); dK = full(diag(st.K));
    [Kf,st.uv,st.ks] = plateStab(P,c.amode,c.fixed,dK,g,c.map,st.K(c.free,c.free));
    [st.Kf,st.mpc] = plateMpc(c.mpc,c.fixed,dK,c.map,Kf);
    st.Uf = plateStaticSolve(P,g,c.md,st.K,st.Kf,Fs,c.free,c.map);
    U = zeros(numel(c.fixed),1); U(c.free) = st.Uf; st.e6 = plateElemStrain(edofU(U,g.edof),g.mesh);
    r1 = plySecant(c.T,c.rp,st.e6); st.iter = it;
    if max(abs(r1 - ratio),[],'all') < 1e-10, st.ok = true; return; end
    ratio = r1;
end
end
