function F = hygroLoad(F,NM,g)
% Module: plate (private)  |  used by: plateLoads
% equivalent nodal forces of the hygrothermal resultants NM (6 x 1), 2 x 2 Gauss points per element size
if ~any(NM ~= 0), return; end
gq = 1/sqrt(3); mesh = g.mesh; nu_ = g.nu_;
fe = zeros(20,nu_);
for xi = [-gq gq]
    for et = [-gq gq]
        for q_ = 1:nu_, hxq = mesh.sizes(q_,1)/2; hyq = mesh.sizes(q_,2)/2; Bmb = plateB(xi,et,hxq,hyq); fe(:,q_) = fe(:,q_) + Bmb'*NM(:)*hxq*hyq; end
    end
end
for i = 1:20, F = F + accumarray(g.edof(:,i),fe(i,mesh.sizeId)'.*g.aE',[g.nd 1]); end
end
