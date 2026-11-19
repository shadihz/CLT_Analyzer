function c = secantLaw(Psec)
% Module: plate (private)  |  used by: secantPath, nlSecant, plateStaticSolve, quadSolve
% nonlinear in-plane shear (roadmap E9) of P.sec (R, L, ro): T = secantTerms (ABD parts per ply) and rp = the law [K n] of every ply
c = struct('T',secantTerms(Psec.R,Psec.L),'rp',Psec.ro(Psec.L.mat(:),:));
end
