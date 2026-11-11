function [eta,st] = pkState(Mp,Lp,loads,H,lam,eta,o)
% Module: failure (private)  |  used by: puckDamage
% state of the laminate at load factor lam with Puck's self-controlled degradation (Puck and Schuermann 1998, Section 7.2): a ply
% whose inter-fibre effort exceeds 1 gets its factors divided by that effort until it is back on the fracture limit; mode A lowers
% E2, nu12 (eta(:,1)) and G12 (eta(:,2)) together, modes B and C (cracks closed) only G12. st: f0 largest effort on entry, fE, mode,
% th per ply (its more loaded surface), ff fibre effort, gam largest ply shear strain, eps0 laminate strain, wedge (a mode C ply on
% the fracture limit with a fracture angle of 45 deg or more: friction 1/3, Puck and Schuermann 2002 Eq. 4)
n = size(eta,1); kk = repelem((1:n)',2); Mi = Mp; col = @(x) x(:);        % a single ply returns its strengths as a row
for it = 1:80
    Mi.E2 = Mp.E2.*eta(:,1); Mi.nu12 = Mp.nu12.*eta(:,1); Mi.G12 = Mp.G12.*eta(:,2);
    R = cltAnalyze(Mi,Lp,loads,0,H); sg = lam*R.sigMm + R.sigMh;
    [f,md,th] = puckIFF(sg(:,2),sg(:,3),col(R.Me.Yt(kk)),col(R.Me.Yc(kk)),col(R.Me.S(kk)),o.p);
    [fk,j] = max(reshape(f,2,n),[],1); r = (0:n - 1)*2 + j; fk = fk(:); md = md(r); md = md(:);
    if it == 1, st.f0 = max(fk); end
    ov = fk > 1 + 1e-3 & eta(:,2) > o.etaMin;
    if ~any(ov), break; end
    eta(ov,2) = max(eta(ov,2)./fk(ov),o.etaMin); a = ov & md == 1;
    eta(a,1) = max(eta(a,1)./fk(a),o.etaMin);
end
X = col(R.Me.Xt(kk)); c = sg(:,1) < 0; X(c) = R.Me.Xc(kk(c));
st.fE = fk'; st.mode = md'; st.th = reshape(th(r),1,n); st.ff = max(abs(sg(:,1))./X);
st.gam = max(abs(lam*R.epsMm(:,3) + R.epsMh(:,3))); st.eps0 = lam*R.eps0m + R.eps0h;
st.wedge = any(st.mode == 3 & st.fE >= 1 - 2e-3 & st.th >= 45);
end
