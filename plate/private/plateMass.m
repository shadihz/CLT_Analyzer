function Mm = plateMass(P,g)
% Module: plate (private)  |  used by: plateSolve, plateModal, plateTransient
% global consistent mass matrix (inertias P.I); removed elements carry none
Mall = zeros(400,g.nu_);
for q_ = 1:g.nu_, Mu_ = plateElemMass(g.mesh.sizes(q_,1),g.mesh.sizes(q_,2),P.I); Mall(:,q_) = Mu_(:); end
Mm = sparse(g.iK,g.jK,reshape(Mall(:,g.mesh.sizeId).*g.aE,400*g.E,1),g.nd,g.nd);
end
