function pr = modelPlateSolve(m,kind)
% MODELPLATESOLVE  plate analysis of a GUI model: kind 'static', 'transient', 'modal', 'buckle' or 'convergence' (plan W2b S4a:
% replaces the old GUI's solvePlate, runTransient, runModal, runBuckling, runConvergence). Reads only the model.
%   pr: kind, P (solver input), mi (mesh advisor / refinement), Res, Rec, lin, resLin, ff (first-ply load), eig (modes),
%   cv (convergence study) and tt; fields an analysis does not produce are [].
% Module: gui (public)  |  used by: plateSolveCb, validation
[P,mi] = modelPlateInput(m); r = m.res;
pr = struct('kind',kind,'P',P,'mi',mi,'Res',[],'Rec',[],'lin',[],'resLin',[],'ff',[],'eig',[],'cv',[],'tt',0,'sig',[],'zone',[]);
switch kind
    case {'static','transient'}, pr = plateStatic(pr,m);
    case {'modal','buckle'},     pr = plateEigen(pr,m);
    case 'convergence'
        if ~isempty(P.zones), error('The mesh-convergence study does not take laminate zones (X33) yet.'); end
        Pc = P; Pc.analysis = 'static';
        if P.mapOn, pr.cv = plateHoleConvergence(Pc,[1 2 4],r.R,r.L,r.F); else, pr.cv = plateConvergence(Pc,[1 2 4],r.R,r.L,r.F); end
        pr.tt = pr.cv.tt;
    otherwise, error('modelPlateSolve: unknown analysis ''%s''.',kind);
end
end
