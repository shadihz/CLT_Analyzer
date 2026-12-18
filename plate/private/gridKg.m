function Kgf = gridKg(g,N0,free)
% Module: plate (private)  |  used by: plateBuckling
% geometric stiffness of the prestress N0 on the free DOF
mesh = g.mesh; nu_ = g.nu_; GxxA = zeros(400,nu_); GyyA = GxxA; GxyA = GxxA;
for q_ = 1:nu_, [g1_,g2_,g3_] = plateGeomUnit(mesh.sizes(q_,1),mesh.sizes(q_,2)); GxxA(:,q_) = g1_(:); GyyA(:,q_) = g2_(:); GxyA(:,q_) = g3_(:); end
vv = N0(:,1).*GxxA(:,mesh.sizeId)' + N0(:,2).*GyyA(:,mesh.sizeId)' + N0(:,3).*GxyA(:,mesh.sizeId)';
Kg = sparse(g.iK,g.jK,reshape(vv',400*g.E,1),g.nd,g.nd); Kgf = Kg(free,free);
end
