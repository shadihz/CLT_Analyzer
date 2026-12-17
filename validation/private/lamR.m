function r = lamR(M,ang,frac,N,F,h)
% LAMR  first-ply strength ratio of a homogenized laminate under in-plane loads (Minak DD slide 6, LamSearch DD section 7.2).
%   Plies at ang (deg) with thickness fractions frac of the total thickness h (mm), stacked symmetric so that every ply carries the
%   mid-plane strain; N: one load case per row [Nx Ny Nxy] (N/mm). r: ratio per load case for criterion F.crit (failCalc, 1-5).
%   Validation helper of plan DD (group EG).
ok = frac > 0; ang = ang(ok); t = frac(ok)*h/2;
L = makeLaminate(M,1,[ang fliplr(ang)],[t fliplr(t)]); H = defaultEnv(); s = cell(1,3); e = s;
for j = 1:3, R = cltAnalyze(M,L,[(1:3)' == j; 0; 0; 0],0,H); s{j} = R.sigM; e{j} = R.epsM; end
k = size(N,1); n = size(s{1},1); sM = zeros(k*n,3); eM = sM;
for i = 1:k
    w = (i-1)*n + (1:n); sM(w,:) = N(i,1)*s{1} + N(i,2)*s{2} + N(i,3)*s{3}; eM(w,:) = N(i,1)*e{1} + N(i,2)*e{2} + N(i,3)*e{3};
end
[~,SR] = failCalc(sM,0*sM,eM,0*eM,repmat(R.mrow,k,1),R.Me,F,F.crit);
r = min(reshape(SR,n,k),[],1)';
end
