function [R,lam] = stackEval(p,G,loads,F,plate,mn)
% Module: study (private)  |  used by: stackSearch, gaRun (through stackSearch)
% worst first-ply ratio R and buckling factor lam (NaN without a plate) of every design (rows of G: angle indices into p.ang, ply 1
% at the bottom) under the load cases loads (6 x K, moments included) (roadmap X34): full ABD (B included), ply-surface stresses at
% the bottom and top of each ply, one stacked failCalc per batch of designs; buckling by galerkinBuckling with D* = D - B A^-1 B
% (simply supported, D16 = D26 left out)
[nd,N] = size(G); K = size(loads,2); t = p.t; z = (-N/2:N/2)*t; R = zeros(nd,1); lam = NaN(nd,1); ns = 2*N*K;
Qb9 = reshape(p.Qb,9,[]); w = [t*ones(1,N); diff(z.^2)/2; diff(z.^3)/3]'; zs = reshape([z(1:end-1); z(2:end)],1,[]);
QT = zeros(3,3,numel(p.ang)); for a = 1:numel(p.ang), QT(:,:,a) = p.Q*p.Te(:,:,a); end
for c0 = 1:500:nd
    ds = c0:min(nd,c0 + 499); sM = zeros(ns*numel(ds),3); eM = sM;
    for i = 1:numel(ds)
        g = G(ds(i),:); ABD = Qb9(:,g)*w; A = reshape(ABD(:,1),3,3); B = reshape(ABD(:,2),3,3); D = reshape(ABD(:,3),3,3);
        e = [A B; B D]\loads; gs = reshape([g; g],1,[]); r0 = (i-1)*ns;
        for k = 1:K
            exy = e(1:3,k) + e(4:6,k)*zs;
            for j = 1:2*N, r = r0 + (k-1)*2*N + j; eM(r,:) = (p.Te(:,:,gs(j))*exy(:,j))'; sM(r,:) = (QT(:,:,gs(j))*exy(:,j))'; end
        end
        if ~isempty(plate), lam(ds(i)) = stackBuck(A,B,D,plate,loads,mn); end
    end
    [~,SR] = failCalc(sM,0*sM,eM,0*eM,repmat(p.mrow,size(sM,1),1),p.Me,F,F.crit); R(ds) = min(reshape(SR,ns,[]),[],1)';
end
end
