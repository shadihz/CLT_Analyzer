function buck = plateBuckling(P,g,U,Kf,free)
% Module: plate (private)  |  used by: plateSolve
% linear buckling with the static load case U as reference: load factors lambda (ascending), normalised w mode shapes, extreme
% prestress N0ext = [min Nx, min Ny, max |Nxy|]
nx = g.nx; ny = g.ny; nd = g.nd; mesh = g.mesh; nu_ = g.nu_;
e6 = plateElemStrain(edofU(U,g.edof),mesh); r6 = e6*P.ABD' - P.NM(:)';
if hasZones(P), A = zoneABD(P,g); r6 = sum(reshape(A,[],6,6).*permute(e6,[1 3 2]),3); end   % laminate zones (X33): each element's ABD
N0 = r6(:,1:3); N0(~g.active,:) = 0;
if max(abs(N0(:))) < 1e-9
    error('No in-plane prestress: apply in-plane loads (edge line / in-plane patch) before the buckling analysis.');
end
GxxA = zeros(400,nu_); GyyA = GxxA; GxyA = GxxA;
for q_ = 1:nu_, [g1_,g2_,g3_] = plateGeomUnit(mesh.sizes(q_,1),mesh.sizes(q_,2)); GxxA(:,q_) = g1_(:); GyyA(:,q_) = g2_(:); GxyA(:,q_) = g3_(:); end
vv = N0(:,1).*GxxA(:,mesh.sizeId)' + N0(:,2).*GyyA(:,mesh.sizeId)' + N0(:,3).*GxyA(:,mesh.sizeId)';
Kg = sparse(g.iK,g.jK,reshape(vv',400*g.E,1),nd,nd); Kgf = Kg(free,free);
nmk = max(1,min(P.nmodes,numel(free)-12));
[V,mu] = eigPairs(-Kgf,Kf,nmk+4,'largest');
pos = find(mu > 1e-12); lamb = 1./mu(pos); [lamb,ix] = sort(lamb); pos = pos(ix);
nb = min(nmk,numel(pos)); Wb = zeros(nx+1,ny+1,nb);
for q = 1:nb
    phi = zeros(nd,1); phi(free) = V(:,pos(q)); wv = phi(3:5:end);
    Wq = reshape(wv/max(abs(wv)),nx+1,ny+1); Wq(g.orphM) = NaN; Wb(:,:,q) = Wq;
end
buck = struct('lambda',lamb(1:nb),'W',Wb,'N0ext',[min(N0(:,1)) min(N0(:,2)) max(abs(N0(:,3)))]);
end
