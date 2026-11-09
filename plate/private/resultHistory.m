function [lam,e6h,rh] = resultHistory(Res)
% Module: plate (private)  |  used by: plateFailureLoad
% load history of a nonlinear result: load factors, centroid strains per step and (nonlinear shear) the secant ratios per step
if isfield(Res,'nl'), lam = Res.nl.lambda(2:end); e6h = Res.nl.e6hist; rh = {}; return; end
h = Res.secant.hist; lam = h.lambda; e6h = h.e6hist; rh = h.ratio;
end
