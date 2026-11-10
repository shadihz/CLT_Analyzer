function e6 = plateQ9Strain(m,e,ue)
% PLATEQ9STRAIN  generalised strains [eps0; kappa] (6 x 1) at the centre of element e of a 9-node mesh (roadmap B5); ue = its 45 DOF.
% Module: plate (public)  |  used by: plateQuadStrain, validation
e6 = plateQ9B(m.X(m.elems(e,:),:),0,0)*ue(:);
end
