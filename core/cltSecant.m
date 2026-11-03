function R = cltSecant(M,L,loads,H,ro)
% CLTSECANT  laminate analysis with nonlinear in-plane shear: each ply takes the secant shear modulus of its own strain (roadmap E3).
%   R = cltSecant(M,L,loads,H,ro)   as cltAnalyze (phi = 0), plus ro = [K n] per material row of M (shearLaw; NaN = linear).
%   The ply shear strain is the mean of its bottom and top surface (membrane loads); the secant moduli are iterated to convergence
%   at THIS load, so a load path is a series of calls. R is the cltAnalyze result with the converged stiffness, plus
%   R.G12ratio (n x 1) secant / initial modulus per ply and R.iter.
% Module: core (public)  |  used by: progressiveFailure, buildReport, <validation>
n = numel(L.t); Mp = M; fn = fieldnames(M); nm = numel(M.E1);              % one material row per ply, as progressiveFailure
for f = 1:numel(fn)
    v = M.(fn{f}); if numel(v) == nm, v = v(L.mat(:)); Mp.(fn{f}) = v(:); end
end
Lp = L; Lp.mat = (1:n)'; rp = ro(L.mat(:),:); on = all(isfinite(rp),2) & rp(:,1) > 0;
G0 = Mp.G12; Mk = Mp; ratio = ones(n,1);
for it = 1:200
    R = cltAnalyze(Mk,Lp,loads,0,H);
    if ~any(on), break; end
    gam = (R.epsM(1:2:end,3) + R.epsM(2:2:end,3))/2; Ge = R.Me.G12./(Mk.G12./G0)*1e3;   % initial modulus with the environment [MPa]
    r1 = ratio;
    for k = find(on)', [~,Gs] = shearLaw(gam(k),Ge(k),rp(k,:)); r1(k) = Gs/Ge(k); end
    if max(abs(r1 - ratio)) < 1e-10, break; end
    ratio = r1; Mk.G12 = G0.*ratio;
end
R.G12ratio = ratio; R.iter = it;
end
