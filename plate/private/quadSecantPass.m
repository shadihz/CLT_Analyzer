function st = quadSecantPass(c,ABDe,lam)
% Module: plate (private)  |  used by: quadSecant
% one linear pass of nonlinear in-plane shear on a general mesh (roadmap X44): stiffness of the element ABD (plateQuadAssemble,
% every element type), edge frames, springs, solve at load factor lam (load lam Fp, prescribed displacement lam U0, X99; edge
% frames), centre strains (plateQuadStrain). c: PQ, Fp, U0, free, edof, T, useT, nn, nd. st: K, Kp, e6
PQ = c.PQ; PQ.ABDe = ABDe; st.K = plateQuadAssemble(PQ); st.Kp = st.K;
if c.useT, st.Kp = c.T'*st.K*c.T; end
Kf = quadStab(PQ,st.K,st.Kp(c.free,c.free),c.free,c.nn);
Up = lam*c.U0; Up(c.free) = Kf\(lam*c.Fp(c.free) - st.Kp(c.free,:)*Up); st.e6 = plateQuadStrain(edofU(c.T*Up,c.edof),PQ.mesh);
end
