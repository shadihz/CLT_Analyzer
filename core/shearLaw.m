function [tau,Gs] = shearLaw(gam,G,ro)
% SHEARLAW  nonlinear in-plane shear of a ply, Ramberg-Osgood: gamma = tau/G + (tau/K)^n (roadmap E3).
%   [tau,Gs] = shearLaw(gam,G,ro)   gam engineering shear strain (any size, sign kept), G initial shear modulus [MPa],
%   ro = [K n] (K [MPa]); K = Inf or NaN gives the linear law tau = G*gam.  Gs = tau/gam, the secant modulus (G at gam = 0).
% Module: core (public)  |  used by: cltSecant, buildReport, <validation>
g = abs(gam); tau = G*g;
if all(isfinite(ro)) && ro(1) > 0
    K = ro(1); n = ro(2);
    for it = 1:100                                        % Newton from the linear side: f is convex and increasing, so it converges monotonically
        f = tau/G + (tau/K).^n - g; df = 1/G + n/K*(tau/K).^(n - 1);
        d = f./df; tau = tau - d;
        if max(abs(d)) <= 1e-14*max(max(tau),eps), break; end
    end
end
Gs = G*ones(size(g)); nz = g > 0; Gs(nz) = tau(nz)./g(nz);
tau = sign(gam).*tau;
end
