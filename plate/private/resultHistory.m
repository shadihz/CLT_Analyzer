function [lam,e6h,rh] = resultHistory(Res)
% Module: plate (private)  |  used by: plateFailureLoad
% load history of a nonlinear result: load factors, centroid strains per step and (nonlinear shear) the secant ratios per step
rh = {}; if isfield(Res,'secant'), rh = Res.secant.hist.ratio; end   % large deflection with nonlinear shear (X43): one ratio set per step
if isfield(Res,'nl'), lam = Res.nl.lambda(2:end); e6h = Res.nl.e6hist; return; end
lam = Res.secant.hist.lambda; e6h = Res.secant.hist.e6hist;
end
