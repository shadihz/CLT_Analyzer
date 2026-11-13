function Res = plateModal(P,g,Kf,free)
% Module: plate (private)  |  used by: plateSolve
% free vibration: the lowest P.nmodes natural frequencies above the rigid-mode limit of modalKeep (shifted eigenproblem), normalised mode shapes (bending
% shows w, in-plane shows |u,v|), number of rigid-body modes
nx = g.nx; ny = g.ny; nd = g.nd;
Mm = plateMass(P,g); Mf = Mm(free,free);
nmk = max(1,min(P.nmodes,numel(free)-12)); sh = 1;
[V,d] = eigPairs(Kf + sh*Mf,Mf,nmk+8,'smallest');
lam = d - sh; fq = sqrt(max(lam,0))/(2*pi);
keep = modalKeep(fq); nrig = numel(fq) - numel(keep);
keep = keep(1:min(nmk,numel(keep)));
W = zeros(nx+1,ny+1,numel(keep)); typ = cell(1,numel(keep));
for q = 1:numel(keep)
    phi = zeros(nd,1); phi(free) = V(:,keep(q));
    wv = phi(3:5:end); ip = hypot(phi(1:5:end),phi(2:5:end));
    if norm(wv) >= norm(ip)
        typ{q} = 'bending'; W(:,:,q) = reshape(wv/max(abs(wv)),nx+1,ny+1);
    else
        typ{q} = 'in-plane'; W(:,:,q) = reshape(ip/max(ip),nx+1,ny+1);
    end
end
for q = 1:numel(keep), Wq = W(:,:,q); Wq(g.orphM) = NaN; W(:,:,q) = Wq; end
Res.a = g.a; Res.b = g.b; Res.nx = nx; Res.ny = ny; Res.nd = nd; Res.X = g.X; Res.Y = g.Y; Res.mesh = g.mesh;
Res.modal = struct('f',fq(keep),'W',W,'type',{typ},'nrigid',nrig);
end
