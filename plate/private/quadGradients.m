function Res = quadGradients(Res,m)
% Module: plate (private)  |  used by: plateSolveQ
% gradient operators for the interlaminar recovery (computed once) in Res.mesh.Gq; left out when the mesh is too small to fit them
% (e.g. 1 x 1, roadmap X77): the solution stands, plateRecover refuses
try
    [Gx,Gy] = plateQuadGradient(m); Res.mesh.Gq = struct('x',Gx,'y',Gy);
catch ME
    if ~strcmp(ME.identifier,'plateQuadGradient:degenerate'), rethrow(ME); end
end
end
