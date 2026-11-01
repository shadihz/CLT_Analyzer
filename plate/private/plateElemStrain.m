function e6 = plateElemStrain(Ue,m)
% Module: plate (private)  |  used by: plateSolve, plateRecover
% generalised strains [eps0 kappa] at the element centroids; Ue = element DOF vectors (E x 20), m = plateMesh output.
% The strain-displacement matrix depends on the element size, so it is evaluated once per distinct size.
e6 = zeros(m.E,6);
for q = 1:size(m.sizes,1)
    idx = (m.sizeId == q);
    B = plateB(0,0,m.sizes(q,1)/2,m.sizes(q,2)/2);
    e6(idx,:) = Ue(idx,:)*B';
end
end
