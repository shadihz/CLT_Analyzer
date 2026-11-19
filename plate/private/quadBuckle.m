function Res = quadBuckle(PQ,m,T,free,Kf,nk,edof)
% Module: plate (private)  |  used by: plateEigQ
% linear buckling on a general mesh with the static load case of PQ as reference (as plateBuckling): load factors lambda (ascending),
% normalised w shapes per node, extreme prestress N0ext = [min Nx, min Ny, max |Nxy|]; the prestress is taken at the element centres
Res = plateSolveQ(PQ); N0 = plateQuadStrain(edofU(Res.U,edof),m)*PQ.ABD';
if isfield(PQ,'NM') && ~isempty(PQ.NM), N0 = N0 - PQ.NM(:)'; end
N0 = N0(:,1:3);
if max(abs(N0(:))) < 1e-9, error('plateEigQ:prestress','No in-plane prestress: apply in-plane loads (edge line / in-plane patch) before the buckling analysis.'); end
[~,Kg] = quadMG(m,[],N0); Kgp = T'*Kg*T; Kgf = Kgp(free,free);
[V,mu] = eigPairs(-(Kgf + Kgf')/2,Kf,nk + 4,'largest');
pos = find(mu > 1e-12); [lam,ix] = sort(1./mu(pos)); pos = pos(ix); nb = min(nk,numel(pos));
Phi = zeros(size(T,1),nb); Phi(free,:) = V(:,pos(1:nb)); U = T*Phi; W = U(3:5:end,:);
Res.buck = struct('lambda',lam(1:nb),'W',W./max(abs(W),[],1),'N0ext',[min(N0(:,1)) min(N0(:,2)) max(abs(N0(:,3)))]);
end
