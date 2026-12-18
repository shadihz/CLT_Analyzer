function Fw = weightLoad(P,nd,massFn,id)
% Module: plate (private)  |  used by: plateLoads, plateQuadAssemble
% weight load (roadmap X105): the consistent mass matrix massFn() times the gravity field P.grav = [gx gy gz] [mm/s2] on u, v, w of
% every node, the exact consistent body force (with the moment I1 g of an unsymmetric laminate); zeros without P.grav
Fw = zeros(nd,1); if ~isfield(P,'grav') || ~any(P.grav), return; end
if ~isfield(P,'I') || ~(P.I(1) > 0), error([id ':mass'],'Gravity needs the mass per area of the laminate (I0 > 0): give the densities (rho, kg/m3) of the materials.'); end
Fw = massFn()*kron(ones(nd/5,1),[P.grav(:); 0; 0]);
end
