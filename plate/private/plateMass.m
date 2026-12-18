function Mm = plateMass(P,g)
% Module: plate (private)  |  used by: plateLoads, plateModal, plateTransient
% global consistent mass matrix: the inertias P.I, a laminate zone's own P.zones(k).I, the mass patches P.mpatch and the point masses
% P.masses (roadmap X105); removed elements carry none. One element matrix per distinct (size, inertia) pair
mesh = g.mesh; gq = [-1 1 1 -1; -1 -1 1 1]/sqrt(3);
Ie = elemInertia(P,zoneI(P,g),mesh.xcE + mesh.hxE.*gq(1,:),mesh.ycE + mesh.hyE.*gq(2,:),ones(g.E,4),4*mesh.hxE(:).*mesh.hyE(:).*g.aE(:),'plateSolve');
[Iu,~,iu] = unique(Ie,'rows'); [ku,~,kk] = unique([mesh.sizeId iu],'rows'); Mall = zeros(400,size(ku,1));
for q = 1:size(ku,1), Me = plateElemMass(mesh.sizes(ku(q,1),1),mesh.sizes(ku(q,1),2),Iu(ku(q,2),:)); Mall(:,q) = Me(:); end
Mm = sparse(g.iK,g.jK,reshape(Mall(:,kk).*g.aE,400*g.E,1),g.nd,g.nd);
Mm = Mm + pointMasses(P,g.nd,@(r) gridPoint(g,P.masses(r,1),P.masses(r,2),'plateSolve:pointMass',r,'Point mass'),'plateSolve');
end
