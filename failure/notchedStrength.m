function ns = notchedStrength(R,s0,d,W,d0,a0)
% NOTCHEDSTRENGTH  open-hole tensile strength along x by the Whitney-Nuismer point-stress and average-stress criteria (roadmap E1).
%   ns = notchedStrength(R,s0,d,W,d0,a0)  R = cltAnalyze result (effective Ex, Ey, Gxy, nuxy), s0 = unnotched laminate strength [MPa], d = hole diameter, W = width [mm] (Inf = infinite plate),
%   d0, a0 = characteristic distances [mm]: fitted to tests, they are not material constants.  ns.KT infinite-plate Kt (Lekhnitskii), ns.PSC, ns.ASC gross-section strengths [MPa], ns.KTW Kt with the
%   finite-width factor, ns.fw factor (Tan, as given by Deghboudj et al., U.P.B. Sci. Bull. D 78(4) 2016, eqs 2-3).  Criteria: Nuismer and Whitney, ASTM STP 593 (1975) eqs 1, 3, 5, 8. Published d0 = 1 mm, a0 = 3.8 mm.
% Module: failure (public)  |  used by: <GUI>, validation
Rh = d/2; ns.KT = 1 + sqrt(2*(sqrt(R.Ex/R.Ey) - R.nuxy) + R.Ex/R.Gxy); kt = ns.KT - 3;
x1 = Rh/(Rh + d0); ns.PSC = s0*2/(2 + x1^2 + 3*x1^4 - kt*(5*x1^6 - 7*x1^8));
x2 = Rh/(Rh + a0); ns.ASC = s0*2*(1 - x2)/(2 - x2^2 - x2^4 + kt*(x2^6 - x2^8));
ns.fw = 1;
if isfinite(W)
    r = d/W; q = 3*(1 - r)/(2 + (1 - r)^3); M2 = (sqrt(1 - 8*(q - 1)) - 1)/(2*r^2);
    ns.fw = q + 0.5*(r*sqrt(M2))^6*kt*(1 - (r*sqrt(M2))^2);        % K_infinite/K_finite
end
ns.KTW = ns.KT/ns.fw; ns.PSC = ns.PSC*ns.fw; ns.ASC = ns.ASC*ns.fw;
end
