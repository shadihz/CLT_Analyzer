function D0 = imperfDof(mesh,Ue)
% Module: plate (private)  |  used by: plateNLAssemble, plateNLAssembleQ, plateNLStrain, plateNLStrainQ
% element DOF vectors of the initial imperfection (mesh.D0, roadmap X79), zeros of the size of Ue without one
D0 = zeros(size(Ue)); if isfield(mesh,'D0'), D0 = mesh.D0; end
end
