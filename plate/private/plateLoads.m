function [F,Fw] = plateLoads(P,g)
% Module: plate (private)  |  used by: plateSolve
% load vector: pressure, in-plane patches [qx qy x1 y1 x2 y2] (force per area), edge lines, point loads, hygrothermal resultants,
% weight Fw of the plate and its masses under P.grav (roadmap X105; part of F)
F = pressureLoads(zeros(g.nd,1),P.press,g);
for r = 1:size(P.ipatch,1)
    q = P.ipatch(r,:);
    F = patchLoad(F,g,q(3:6),1,q(1)); F = patchLoad(F,g,q(3:6),2,q(2));
end
F = edgeLoads(F,P.lines,g);
F = pointForces(F,P.pts,g);
F = hygroLoad(F,P.NM,g);
Fw = weightLoad(P,g.nd,@() plateMass(P,g),'plateSolve'); F = F + Fw;
end
