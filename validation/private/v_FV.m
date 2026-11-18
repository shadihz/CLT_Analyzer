function [rows,ws] = v_FV(rows)
% FV. the vectorised failCalc (criteria 1-5, X25) on 4000 random states with mechanical and hygrothermal parts, two materials, against
%   failure indices written out here row by row and against the defining properties of the strength ratio (added after the X28
%   mutation lever: the fast groups did not check SR of criteria 1-2 nor hygrothermal Tsai-Wu)
m = matNames(); M = libraryMaterial({m.T300,m.Egl}); F = defaultFail(4); F.f12 = -0.3; rng(11); n = 4000;
sM = (2*rand(n,3) - 1).*[1500 60 80]; sH = (2*rand(n,3) - 1).*[200 30 20]; sH(rand(n,1) < 0.3,:) = 0; eM = sM/1e4; eH = sH/1e4; mr = randi(2,n,1);
S = [M.Xt(mr) M.Xc(mr) M.Yt(mr) M.Yc(mr) M.S(mr)]; Ev = 1e3*[M.E1(mr) M.E2(mr) M.G12(mr)];
lim = @(x,At,Ac) max([max(x(:,1)./At(:,1),-x(:,1)./Ac(:,1)) max(x(:,2)./At(:,2),-x(:,2)./Ac(:,2)) abs(x(:,3))./At(:,3)],[],2);
fi = {@(s,e) lim(s,S(:,[1 3 5]),S(:,[2 4 5])), @(s,e) lim(e,S(:,[1 3 5])./Ev,S(:,[2 4 5])./Ev), @(s,e) fvTH(s,S), @(s,e) fvTW(s,S,F.f12), @(s,e) fvHashin(s,S)};
e1 = 0; bad = 0;
for c = 1:5
    [FI,SR,md] = failCalc(sM,sH,eM,eH,mr,M,F,c); e1 = max(e1,max(abs(FI./fi{c}(sM + sH,eM + eH) - 1)));
    if c == 5, e1 = e1 + ~isequal(md,fvHashinMode(sM + sH,S)); end      % mode names (added after the mutation lever)
    f0 = fi{c}(sH,eH); fR = fi{c}(SR.*sM + sH,SR.*eM + eH); fb = fi{c}(0.999*SR.*sM + sH,0.999*SR.*eM + eH); in = SR > 0 & isfinite(SR);
    bad = bad + nnz(fR(in) < 1 - 1e-9) + nnz(fb(in) >= 1) + nnz((f0 >= 1) ~= (SR == 0)) + nnz(isinf(SR));
end
rows(end+1,:) = rec('FV1 failCalc criteria 1-5 (max stress, max strain, Tsai-Hill, Tsai-Wu F12* = -0.3, Hashin) on 4000 random mechanical + hygrothermal states, two materials: FI equals the criterion written out row by row, Hashin also the mode name (restated: mode added after the mutation lever) (largest relative difference; 1 if a mode differs)',0, ...
    e1,1e-12,'independent expressions');
rows(end+1,:) = rec('FV2 the same states: at SR the criterion is at least 1 (1e-9; above 1 where it jumps, Hashin fibre tension at a sign change; restated: first written as equal to 1, which the jump breaks) and below 1 at 0.999 SR (the first failure), SR = 0 exactly when the hygrothermal part alone fails, no infinite SR with a non-zero mechanical stress (violations over 5 x 4000 rows)',0, ...
    bad,0,'');
ws = struct();
end
