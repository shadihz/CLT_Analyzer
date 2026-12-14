function [R,K,U] = nlResidual(Ut,lam,U0,free,Kc,Ff,fint)
% Module: plate (private)  |  used by: plateNLSolve
% residual R = lam Ff - Kc Ut - fint(U) on the free DOF, the tangent K = KT(free,free) + Kc and the full vector U (free part Ut,
% prescribed displacement lam U0, X96) of the large-deflection solve at load factor lam; fint(U) = [internal force, tangent]
U = lam*U0; U(free) = Ut; [fi,KT] = fint(U);
R = lam*Ff - Kc*Ut - fi(free); K = KT(free,free) + Kc;
end
