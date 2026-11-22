function [vg,F] = glTerms(d,G1,G2,on)
% Module: plate (private)  |  used by: plateNLAssemble, plateNLAssembleQ, plateNLStrain, plateNLStrainQ, nlShearTangent
% Green-Lagrange in-plane terms of the membrane strain (roadmap X86, P.nlin.green): vg = 1/2 [u,x^2 + v,x^2, u,y^2 + v,y^2,
% 2 (u,x u,y + v,x v,y)] (E x 3) and F(k), k = u, v: slopes tx = a,x, ty = a,y (E x 1) and their rows G1, G2. The rows are those of w
% (G1 / G2: w,x / w,y at DOF 3 of each node, 1 x ne or E x ne) moved to DOF 1 (u) and 2 (v). on = false: vg = 0 and F empty, so
% the von Karman solve is unchanged bit for bit.
vg = 0; F = struct('tx',{},'ty',{},'G1',{},'G2',{});
if ~on, return; end
for s = [-2 -1]
    H1 = circshift(G1,s,2); H2 = circshift(G2,s,2); tx = sum(d.*H1,2); ty = sum(d.*H2,2);
    vg = vg + 0.5*[tx.^2, ty.^2, 2*tx.*ty]; F(end+1) = struct('tx',tx,'ty',ty,'G1',H1,'G2',H2); %#ok<AGROW>
end
end
