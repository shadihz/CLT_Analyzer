function e6 = plateQuadStrain(Ue,m)
% Module: plate (private)  |  used by: plateRecover
% generalised strains [eps0 kappa] at the element centres (natural point 0,0) of a quadrilateral mesh; Ue = element DOF vectors (E x 20),
% m = plateQuadMesh output.
e6 = zeros(m.E,6);
for e = 1:m.E
    B = plateQuadB(m.X(m.quads(e,:),:),0,0);
    e6(e,:) = (B*Ue(e,:)')';
end
end
