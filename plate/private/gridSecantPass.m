function st = gridSecantPass(c,ABDe,Fs)
% Module: plate (private)  |  used by: plateSecant
% one linear pass of nonlinear in-plane shear on the rectangular grid (roadmap E9): stiffness of the element ABD, springs,
% constraint penalties, solve at the load Fs, centre strains. c: P, g, md, fixed, free, map, mpc, amode. st: K, uv, ks, Kf, mpc, Uf, e6
P = c.P; g = c.g;
st.K = plateStiffnessE(P,g,ABDe); dK = full(diag(st.K));
[Kf,st.uv,st.ks] = plateStab(P,c.amode,c.fixed,dK,g,c.map,st.K(c.free,c.free));
[st.Kf,st.mpc] = plateMpc(c.mpc,c.fixed,dK,c.map,Kf);
st.Uf = plateStaticSolve(P,g,c.md,st.K,st.Kf,Fs,c.free,c.map,zeros(size(Fs)),Fs);   % no prescribed displacement on the secant path (X96)
U = zeros(numel(c.fixed),1); U(c.free) = st.Uf; st.e6 = plateElemStrain(edofU(U,g.edof),g.mesh);
end
