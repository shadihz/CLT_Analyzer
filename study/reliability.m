function R = reliability(M,L,loads,H,F,rv,opt)
% RELIABILITY  FORM / SORM reliability of the laminate or the plate (roadmap X28): probability that the first-ply load factor (or
% the plate's buckling factor) falls to 1 or below, with the random inputs of monteCarlo / plateMonteCarlo.
%   R = reliability(M,L,loads,H,F,rv,opt)  rv as for monteCarlo (laminate: kind 'load' with comp replaces that load component) or,
%   with opt.plate = P, as for plateMonteCarlo (kind 'load' = one scale factor on all plate loads). The standard normal vector maps to
%   the inputs through the same Gaussian copula as the sampling (opt.corr), so FORM and Monte Carlo describe the same model.
%   opt: plate (plate input; laminate when absent), out ('fpf' default | 'buckle', plate only), solve, kappa (as plateMonteCarlo),
%   corr, and the options of formSorm.
%   R: the formSorm result plus x (design point in the units of the inputs) and names.
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): relInputs, relLaminate (laminate) or relPlate (plate, pmcOne), formSorm.
if nargin < 7, opt = struct(); end
if isempty(rv), error('reliability:rv','At least one random input is needed.'); end
out = 'fpf'; if isfield(opt,'out'), out = opt.out; end
isP = isfield(opt,'plate');
if ~(any(strcmp(out,{'fpf','buckle'})) && (isP || strcmp(out,'fpf'))), error('reliability:out','Output must be fpf, or buckle on the plate.'); end
[dist,par,names,Lc] = relInputs(rv,M,L,loads,isP,opt);
x = @(u) mcScores(u*Lc,dist,par);
if isP
    o = pmcOptions(opt,opt.plate,M,1); o.out = {out};
    lam = @(xx) relPlate(opt.plate,M,L,H,F,rv,xx,o);
else
    lam = @(xx) relLaminate(M,L,loads,H,F,rv,xx);
end
R = formSorm(@(u) lam(x(u)) - 1,numel(rv),opt);
R.x = x(R.u); R.names = names;
end
