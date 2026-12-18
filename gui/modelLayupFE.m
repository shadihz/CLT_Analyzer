function v = modelLayupFE(m,full)
% MODELLAYUPFE  one layup on the plate model of Analysis > Plate (roadmap X32b): plies full (bottom to top) of the optimisation's
% material and ply t, the laminate loads m.loads as uniform edge loads (Nx on x = 0, a; Ny on y = 0, b; Nxy on all four edges; the
% plate's own loads are not used), the plate's supports, cutouts, laminate zones, mesh, and its self-weight and masses when on
% (X105: the weight follows the layup's densities and thickness). v = [buckling factor, first-ply factor]
% divided by the safety factor (Inf: the loads cannot buckle the plate). Pure.
% Module: gui (public)  |  used by: loRerank, validation
n = numel(full); m.layers = [repmat(m.mats(m.lo.mat,1),n,1) num2cell(full(:)) repmat({m.lo.t},n,1)];
[m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
m.plate.p = 0; m.plate.pointLoads = cell(0,7); m.plate.distLoads = loEdgeLoads(m.loads);
pr = modelPlateSolve(m,'static'); f = min(pr.ff.lambda); if ~isempty(pr.zone), f = min(pr.zone.ff); end
v = [loFEBuck(m) f]/m.lo.sf;
end
