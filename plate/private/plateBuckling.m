function buck = plateBuckling(P,g,U,Kf,free)
% Module: plate (private)  |  used by: plateSolve
% linear buckling with the static load case U as reference: load factors lambda (ascending), normalised w mode shapes, extreme
% prestress N0ext = [min Nx, min Ny, max |Nxy|]. P.gravDead (roadmap X105): the weight is held, lambda acts on the other loads (deadSplit)
nx = g.nx; ny = g.ny; nd = g.nd;
N0 = gridPrestress(P,g,U);
if max(abs(N0(:))) < 1e-9
    error('No in-plane prestress: apply in-plane loads (edge line / in-plane patch) before the buckling analysis.');
end
Kgf = gridKg(g,N0,free); Ka = Kf;
if isfield(P,'gravDead') && P.gravDead
    Pw = deadWeightCase(P); [Kgf,Ka] = deadSplit(Kf,Kgf,gridKg(g,gridPrestress(Pw,g,plateSolve(Pw).U),free),'plateSolve');
end
nmk = max(1,min(P.nmodes,numel(free)-12));
[V,mu] = eigPairs(-Kgf,Ka,nmk+4,'largest');
pos = find(mu > 1e-12); lamb = 1./mu(pos); [lamb,ix] = sort(lamb); pos = pos(ix);
nb = min(nmk,numel(pos)); Wb = zeros(nx+1,ny+1,nb);
for q = 1:nb
    phi = zeros(nd,1); phi(free) = V(:,pos(q)); wv = phi(3:5:end);
    Wq = reshape(wv/max(abs(wv)),nx+1,ny+1); Wq(g.orphM) = NaN; Wb(:,:,q) = Wq;
end
buck = struct('lambda',lamb(1:nb),'W',Wb,'N0ext',[min(N0(:,1)) min(N0(:,2)) max(abs(N0(:,3)))]);
end
