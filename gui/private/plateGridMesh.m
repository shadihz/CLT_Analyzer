function [P,mi] = plateGridMesh(P,p,mi)
% PLATEGRIDMESH  mesh advisor on the rectangular grid: node lines from the scenario, then refined to the error target (old GUI
% gridMeshAdvice).
% Module: gui (private)  |  used by: modelPlateInput
[P.xs,P.ys,mi.why] = plateMeshAdvice(P,p.gr);
if strcmp(p.mesh,'error')
    [Pa,ad] = plateMeshAdapt(P,p.target/100); mi.adapt = ad;
    P.xs = Pa.xs; P.ys = Pa.ys; P.nx = numel(P.xs) - 1; P.ny = numel(P.ys) - 1;
end
end
