function [Res,nx,ny] = convSolveQ(P,mp,m)
% Module: plate (private)  |  used by: plateHoleConvergence
% one level (factor m) of the convergence study on a general mesh: free outline (element size h / m), four-sided plate
% (map = [nx ny] * m) or mapped hole / notch mesh (sectors and layers * m)
if isfield(P,'triOn') && P.triOn
    P.tri(1) = P.tri(1)/m; Res = plateSolveTri(P); nx = Res.mesh.E; ny = 1;
elseif isfield(P,'quadOn') && P.quadOn
    P.map = mp(1:2)*m; Res = plateSolveSkew(P); nx = P.map(1); ny = P.map(2);
else
    P.map = [mp(1:3)*m mp(4)]; Res = plateSolveHole(P); nx = Res.mesh.E/P.map(3); ny = P.map(3);
end
end
