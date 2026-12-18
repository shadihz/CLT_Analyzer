function Res = quadRun(PQ,P)
% Module: plate (private)  |  used by: plateSolveSkew, plateSolveHole, plateSolveTri
% the run of a general-mesh wrapper (roadmap X58): P.analysis 'modal' or 'buckle' goes to plateEigQ (linear: P.nlin is not used, as
% on the rectangular grid), everything else to plateSolveQ; then the fields the GUI reads from a plateSolve result
m = PQ.mesh;
if isfield(P,'analysis') && any(strcmp(P.analysis,{'modal','buckle'}))
    PQ.analysis = P.analysis; for f = {'I','nmodes','grav','masses','mpatch','gravDead'}, if isfield(P,f{1}), PQ.(f{1}) = P.(f{1}); end, end
    Res = plateEigQ(PQ);
else
    for f = {'nlin','analysis','trans','I','sec','grav','masses','mpatch'}, if isfield(P,f{1}), PQ.(f{1}) = P.(f{1}); end, end   % large deflection (P.nlin.on), transient response, nonlinear in-plane shear (X44)
    Res = plateSolveQ(PQ);
end
if isfield(Res,'sumReact'), Res.sumReact = Res.sumReact(1:3); end   % force reactions only, like plateSolve (a modal result has none)
Res.nx = m.E; Res.ny = 1; Res.springF = [0 0]; Res.hole = [];
Res.quality = struct('minAngle',m.minAngle,'maxAngle',m.maxAngle,'minJ',m.minJ);
end
