function Y = pmcFast(P,M,L,H,R0,F,rv,X,isStr,isLd,o)
% Module: study (private)  |  used by: plateMonteCarlo
% fast path (only strengths and the load scale random, linear): one solve at the current values; w and the buckling factor scale
% with the load, the ply stresses of every element times the load scale are evaluated with the sampled strengths in one stacked
% failCalc (one material row per sample, mcMaterialRows); columns as pmcOne
N = size(X,1); s = ones(N,1); if any(isLd), s = X(:,isLd); end
y0 = pmcOne(P,M,L,H,F,rv([]),[],setfield(o,'out',setdiff(o.out,{'fpf','fi'}))); %#ok<SFLD>
Y = [y0(1)*abs(s) NaN(N,2) y0(4)./s repmat(y0(5),N,1)];
if ~any(ismember({'fpf','fi'},o.out)), return; end
P0 = P; P0.ABD = R0.ABD; P0.As = shearStiffness(R0,L,o.kappa,plateSpan(P)); P0.analysis = 'static'; Res = o.solve(P0);
Rec = plateRecover(Res,R0,L,F,P0.NM); E = size(Rec.sg1,1);
sM = [Rec.sg1(:) Rec.sg2(:) Rec.st12(:)]; eM = [Rec.ep1(:) Rec.ep2(:) Rec.gp12(:)]; ok = all(isfinite(sM),2);   % rows: element, ply surface
mr = kron(R0.mrow(:),ones(E,1)); sM = sM(ok,:); eM = eM(ok,:); mr = mr(ok); nR = numel(mr);
sc = kron(s,ones(nR,1)); mrow = kron((0:N-1)'*numel(M.name),ones(nR,1)) + repmat(mr,N,1);
MeA = mcMaterialRows(repmat({R0.Me},N,1),M,X,rv,isStr,false);
[FI,SR] = failCalc(repmat(sM,N,1).*sc,zeros(N*nR,3),repmat(eM,N,1).*sc,zeros(N*nR,3),mrow,MeA,F,F.crit);
Y(:,2) = min(reshape(SR,nR,N),[],1)'; Y(:,3) = max(reshape(FI,nR,N),[],1)';
end
