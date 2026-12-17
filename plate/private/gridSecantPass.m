function st = gridSecantPass(c,ABDe,lam)
% Module: plate (private)  |  used by: plateSecant
% one linear pass of nonlinear in-plane shear on the rectangular grid (roadmap E9): stiffness of the element ABD, springs,
% constraint penalties, solve at load factor lam (load lam F, prescribed displacement lam U0 with its penalty loads, X99), centre
% strains. c: P, g, md, F, U0, fixed, free, map, mpc, amode. st: K, uv, ks, Kf, mpc, Uf, e6
P = c.P; g = c.g;
st.K = plateStiffnessE(P,g,ABDe); dK = full(diag(st.K));
[Kf,st.uv,st.ks] = plateStab(P,c.amode,c.fixed,dK,g,c.map,st.K(c.free,c.free));
[st.Kf,st.mpc] = plateMpc(c.mpc,c.fixed,dK,c.map,Kf); [Fm,st.mpc] = mpcPrescribed(c.F,st.mpc,P.cons);   % penalty of this pass
st.Uf = plateStaticSolve(P,g,c.md,st.K,st.Kf,lam*c.F,c.free,c.map,lam*c.U0,lam*Fm);
U = lam*c.U0; U(c.free) = st.Uf; st.e6 = plateElemStrain(edofU(U,g.edof),g.mesh);
end
