function [r,dr] = secantSlope(T,rp,e6)
% Module: plate (private)  |  used by: plateNLAssemble
% ply secant ratios r = Gs/G (E x n, plySecant) and their slopes dr / d gamma for the consistent tangent (roadmap X43): with
% tau = Gs gamma, Gt = d tau / d gamma = Gs + gamma dGs / d gamma, so dr / d gamma = (Gt - Gs) / (G gamma); Ramberg-Osgood
% gamma = tau/G + (tau/K)^n gives Gt = 1 / (1/G + n/K (tau/K)^(n-1)). 0 at gamma = 0 and for plies without a law.
[r,gam] = plySecant(T,rp,e6); dr = zeros(size(r));
for k = find(all(isfinite(rp),2) & rp(:,1) > 0)'
    G = T.Ge(k); K = rp(k,1); n = rp(k,2); tau = r(:,k)*G.*abs(gam(:,k));
    Gt = 1./(1/G + n/K*(tau/K).^(n - 1)); nz = gam(:,k) ~= 0;
    dr(nz,k) = (Gt(nz) - r(nz,k)*G)./(G*gam(nz,k));
end
end
