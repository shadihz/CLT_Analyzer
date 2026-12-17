function K = plateStiffness(P,g,isR)
% Module: plate (private)  |  used by: plateSolve
% global stiffness (FSDT, or RZT with psix, psiy per node after the 5*nn DOF); removed elements carry none
if hasZones(P), [A,S] = zoneABD(P,g); K = plateStiffnessE(P,g,A,S); return; end   % laminate zones (X33): one ABD, As per element
mesh = g.mesh; nu_ = g.nu_; E = g.E; nd = g.nd; aE = g.aE; edof = g.edof;
Kall = zeros(400,nu_);                                    % one element matrix per distinct element size
for q_ = 1:nu_, Ku_ = plateElemStiff(mesh.sizes(q_,1),mesh.sizes(q_,2),P.ABD,P.As); Kall(:,q_) = Ku_(:); end
K = sparse(g.iK,g.jK,reshape(Kall(:,mesh.sizeId).*aE,400*E,1),nd,nd);
if isR
    Kz = zeros(784,nu_); for q_ = 1:nu_, Ku_ = rztElemStiff(mesh.sizes(q_,1),mesh.sizes(q_,2),P.rzt.C,P.rzt.S); Kz(:,q_) = Ku_(:); end
    edofZ = [edof zeros(E,8)]; for i = 1:4, edofZ(:,20 + 2*(i-1) + (1:2)) = nd + 2*(g.nodes(:,i)-1) + (1:2); end
    K = sparse(reshape(kron(edofZ,ones(28,1))',784*E,1),reshape(kron(edofZ,ones(1,28))',784*E,1),reshape(Kz(:,mesh.sizeId).*aE,784*E,1),nd + 2*g.nn,nd + 2*g.nn);
end
end
