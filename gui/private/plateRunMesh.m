function Res = plateRunMesh(P)
% PLATERUNMESH  the solver of the chosen mesh: free outline, four-sided plate, exact hole / notch mesh, rectangular grid (old GUI
% plateRun).
% Module: gui (private)  |  used by: plateStatic, plateEigen
if P.triOn, Res = plateSolveTri(P); elseif P.quadOn, Res = plateSolveSkew(P); elseif P.mapOn, Res = plateSolveHole(P); else, Res = plateSolve(P); end
end
