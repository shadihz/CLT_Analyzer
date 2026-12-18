function Res = quadBuckle(PQ,m,T,free,Kf,nk,edof)
% Module: plate (private)  |  used by: plateEigQ
% linear buckling on a general mesh with the static load case of PQ as reference (as plateBuckling): load factors lambda (ascending),
% normalised w shapes per node, extreme prestress N0ext = [min Nx, min Ny, max |Nxy|]; the prestress is taken at the element centres;
% PQ.gravDead (roadmap X105): the weight held, lambda on the other loads (deadSplit)
Res = plateSolveQ(PQ); N0 = quadN0(PQ,Res.U,m,edof);
if max(abs(N0(:))) < 1e-9, error('plateEigQ:prestress','No in-plane prestress: apply in-plane loads (edge line / in-plane patch) before the buckling analysis.'); end
Kgf = quadKgf(m,N0,T,free); Ka = Kf;
if isfield(PQ,'gravDead') && PQ.gravDead   % dead weight (X105): lambda on the other loads only
    Pw = deadWeightCase(PQ); [Kgf,Ka] = deadSplit(Kf,Kgf,quadKgf(m,quadN0(Pw,plateSolveQ(Pw).U,m,edof),T,free),'plateEigQ');
end
[V,mu] = eigPairs(-Kgf,Ka,nk + 4,'largest');
pos = find(mu > 1e-12); [lam,ix] = sort(1./mu(pos)); pos = pos(ix); nb = min(nk,numel(pos));
Phi = zeros(size(T,1),nb); Phi(free,:) = V(:,pos(1:nb)); U = T*Phi; W = U(3:5:end,:);
Res.buck = struct('lambda',lam(1:nb),'W',W./max(abs(W),[],1),'N0ext',[min(N0(:,1)) min(N0(:,2)) max(abs(N0(:,3)))]);
end

function N0 = quadN0(PQ,U,m,edof)
% membrane forces [Nx Ny Nxy] at the element centres of the state U (hygrothermal resultants subtracted)
N0 = plateQuadStrain(edofU(U,edof),m)*PQ.ABD';
if isfield(PQ,'NM') && ~isempty(PQ.NM), N0 = N0 - PQ.NM(:)'; end
N0 = N0(:,1:3);
end

function Kgf = quadKgf(m,N0,T,free)
% geometric stiffness of the prestress N0 on the free DOF (edge frames), symmetric
[~,Kg] = quadMG(m,[],N0); Kgp = T'*Kg*T; Kgf = Kgp(free,free); Kgf = (Kgf + Kgf')/2;
end
