function r = resultantRatio(M,L,N6,F)
% RESULTANTRATIO  first-ply strength ratio of laminate L under resultants N6 (one row [Nx Ny Nxy Mx My Mxy] per case, N/mm and N):
%   ply stresses superposed from the six unit resultants (cltAnalyze, no hygrothermal state), one stacked failCalc for criterion
%   F.crit 1-5. r: ratio per row (roadmap X33: DD search, plate laminate zones).
% Module: failure (public)  |  used by: firstPlyRatio, plateZoneFailure
H = defaultEnv(); s = cell(1,6); e = s;
for j = 1:6, R = cltAnalyze(M,L,double((1:6)' == j),0,H); s{j} = R.sigM; e{j} = R.epsM; end
k = size(N6,1); n = size(s{1},1); sM = zeros(k*n,3); eM = sM;
for i = 1:k
    w = (i-1)*n + (1:n);
    for j = find(N6(i,:)), sM(w,:) = sM(w,:) + N6(i,j)*s{j}; eM(w,:) = eM(w,:) + N6(i,j)*e{j}; end
end
[~,SR] = failCalc(sM,0*sM,eM,0*eM,repmat(R.mrow,k,1),R.Me,F,F.crit);
r = min(reshape(SR,n,k),[],1)';
end
