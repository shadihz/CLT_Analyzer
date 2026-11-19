function ff = plateFailurePoints(Res,R,L,F,NM,pts)
% PLATEFAILUREPOINTS  first-ply failure load factor of a nine-node result from the ply stresses at chosen natural points of every
% element (roadmap X77): the idealisation of Kam (Gauss points and nodes) and of Reddy (Gauss points), where plateFailureLoad uses the
% element centres.
%   ff = plateFailurePoints(Res,R,L,F,NM)       the 2 x 2 Gauss points (+-1/sqrt(3)) and the nine nodes of every element
%   ff = plateFailurePoints(Res,R,L,F,NM,pts)   pts: k x 2 natural coordinates (e.g. [0 0]: the element centres)
%   Linear result: the smallest strength ratio. Large-deflection result: the largest failure index of every stored load step (strains
%   with the von Karman term from Res.nl.Uhist) and the crossing FI = 1 as in plateFailureLoad.
%   ff: lambda, method ('strength ratio' | 'load history'), FIfull, lamHist, FIhist, exact (as plateFailureLoad)
% Module: plate (public)  |  used by: validation
if ~isfield(Res,'mesh') || ~isfield(Res.mesh,'type') || ~strcmp(Res.mesh.type,'quad9')
    error('plateFailurePoints:mesh','Nine-node results only (plateSolveQ / plateSolveSkew / plateSolveHole with order 9).');
end
if isfield(Res,'secant'), error('plateFailurePoints:secant','Nonlinear in-plane shear results are not supported: use plateFailureLoad.'); end
if nargin < 6, g = 1/sqrt(3); pts = [-g -g; g -g; g g; -g g; -1 -1; 1 -1; 1 1; -1 1; 0 -1; 1 0; 0 1; -1 0; 0 0]; end
ff = struct('lambda',NaN,'method','strength ratio','FIfull',NaN,'lamHist',[],'FIhist',[],'exact',true);
if ~isfield(Res,'nl')
    [ff.FIfull,ff.lambda] = q9PointFail(Res,Res.U,R,L,F,NM,pts,false);
    return
end
lam = Res.nl.lambda(2:end); FI = zeros(1,numel(lam));
for k = 1:numel(lam), FI(k) = q9PointFail(Res,Res.nl.Uhist{k},R,L,F,NM,pts,true); end
ff.method = 'load history'; ff.lamHist = lam; ff.FIhist = FI; ff.FIfull = FI(end);
[ff.lambda,ff.exact] = historyCrossing(lam,FI);
end
