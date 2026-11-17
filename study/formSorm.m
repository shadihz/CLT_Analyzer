function R = formSorm(g,n,opt)
% FORMSORM  first- and second-order reliability of a limit state in standard normal space (roadmap X28).
%   R = formSorm(g,n,opt)  g: function handle of u (1 x n), failure where g(u) <= 0.
%   FORM: HL-RF iteration (Hasofer-Lind, Rackwitz-Fiessler) with central finite-difference gradients and step halving on the merit
%   0.5 |u|^2 + c |g| (improved HL-RF); converged when the design point moves less than tol and |g| < tol |g(0)|.
%   SORM: Hessian by finite differences at the design point, projected on the tangent plane; main curvatures kappa (positive when the
%   failure domain curves away from the origin); Breitung pf = Phi(-beta) prod (1 + beta kappa)^(-1/2), and the Hohenbichler-Rackwitz
%   variant with phi(beta) / Phi(-beta) in place of beta (pfSormHR). beta is signed: negative when the mean point fails.
%   opt: tol (1e-6), maxit (100), h (gradient step, 1e-4), hh (Hessian step, 1e-3).
%   R: beta, pfForm, pfSorm, pfSormHR, u (design point), alpha (unit normal towards failure; alpha.^2 are the importance factors),
%   kappa, gStar (g(u*) / |g(0)|), iterations, nEval, converged, message.
% Module: study (public)  |  used by: <GUI>, reliability, validation
%   Steps (study/private): fsSearch (fsGrad, fsStep), fsCurv.
if nargin < 3, opt = struct(); end
o = struct('tol',1e-6,'maxit',100,'h',1e-4,'hh',1e-3); for f = fieldnames(o)', if isfield(opt,f{1}), o.(f{1}) = opt.(f{1}); end, end
S = fsSearch(g,n,o); nE = S.nE; kap = zeros(1,0);
if S.conv && n > 1, [kap,ne] = fsCurv(g,S.u,S.dg,o.hh); nE = nE + ne; end
beta = sign(S.g0)*norm(S.u); pf = 0.5*erfc(beta/sqrt(2)); psi = exp(-beta^2/2)/sqrt(2*pi)/pf;   % pf = Phi(-beta)
pfS = pf*prod(1 + beta*kap)^(-1/2); if any(1 + beta*kap <= 0), pfS = NaN; end
R = struct('beta',beta,'pfForm',pf,'pfSorm',pfS,'pfSormHR',pf*prod(1 + psi*kap)^(-1/2),'u',S.u,'alpha',-S.dg/norm(S.dg), ...
    'kappa',kap,'gStar',S.gu/S.sc,'iterations',S.it,'nEval',nE,'converged',S.conv,'message',S.msg);
end
