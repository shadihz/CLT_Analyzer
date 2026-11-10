function e6 = plateT3Strain(m,e,ue)
% PLATET3STRAIN  generalised strains [eps0; kappa] (6 x 1, constant) of element e of a triangle mesh (roadmap B4); ue = its 15 DOF.
% Module: plate (public)  |  used by: plateQuadStrain, validation
e6 = plateT3B(m.X(m.elems(e,:),:),1/3,1/3)*ue(:);
end
