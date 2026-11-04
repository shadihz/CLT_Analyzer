function s = buildReport(R,L,M,ro)
% Module: report (public)  |  used by: <GUI>
% ro (optional) = [K n] per material: nonlinear in-plane shear (shearLaw, roadmap E3) in the progressive damage, plus the +-45 test block
if nargin < 4, ro = []; end
n = numel(L.t); C = R.cls; H = R.H; Fa = R.fail;
tolA = 1e-6*max(abs(R.A(:))); tolB = 1e-6*R.h*max(abs(R.A(:))); tolD = 1e-6*max(abs(R.D(:)));
cl = @(X,tl) X.*(abs(X) >= tl);
yn = @(b) ternary(b,'YES','no ');
o = {};
o{end+1} = '===========  CLASSICAL LAMINATE THEORY - RESULTS  ===========';
o{end+1} = sprintf('Number of plies   : %d',n);
o{end+1} = sprintf('Total thickness   : %.4f mm   (z from %.4f to %.4f mm)',R.h,R.z(1),R.z(end));
o{end+1} = ['Layup (bottom->top): ' layupString(L,C)];
o{end+1} = '';
o{end+1} = '--- LAMINATE RECOGNITION ----------------------------------------';
o{end+1} = ['>>> ' C.type];
o{end+1} = sprintf('  Symmetric (mirror about mid-plane)      : %s',yn(C.symGeom));
o{end+1} = sprintf('  Antisymmetric (mirror with -theta)      : %s',yn(C.antisym));
o{end+1} = sprintf('  Cross-ply (only 0/90 plies)             : %s',yn(C.crossply));
o{end+1} = sprintf('  Balanced / no ext-shear coupling (A16=A26=0)   : %s',yn(C.A_orth));
o{end+1} = sprintf('  No extension-bending coupling (B = 0)          : %s',yn(C.Bzero));
o{end+1} = sprintf('  No bending-twisting coupling (D16=D26=0)       : %s',yn(C.D_orth));
o{end+1} = sprintf('  Fully orthotropic (A,B,D 16/26 terms all = 0)  : %s',yn(C.orthotropic));
o{end+1} = sprintf('  Specially orthotropic (B=0, A16=A26=D16=D26=0) : %s',yn(C.specialOrtho));
o{end+1} = sprintf('  Quasi-isotropic in-plane                       : %s',yn(C.quasiIso));
o{end+1} = '  (numerical tolerance: 1e-6 relative to the largest matrix entry)';
o{end+1} = '';
o{end+1} = '--- HYGROTHERMAL ENVIRONMENT ------------------------------------';
if H.on
    o{end+1} = sprintf('  ON:  service T = %.1f C,  stress-free Tsf = %.1f C,  dT = %+.1f K',H.T,H.Tsf,H.dT);
    o{end+1} = sprintf('       moisture M = %.2f %% mass',H.Mc);
    if isfield(H,'dTz') && H.dTz ~= 0                       % roadmap E5: steady gradient through the thickness
        o{end+1} = sprintf('       through-thickness temperature: bottom %.1f C, top %.1f C; ply interfaces %s C (%s); degradation at the hottest face', ...
            H.T,H.T + H.dTz,strjoin(compose('%.1f',H.Tz(:)'),' '),ternary(isfield(H,'k3') && ~isempty(H.k3),'conductivities k3','equal conductivity'));
    end
    if isfield(H,'Mprof') && ~isempty(H.Mprof)               % roadmap E5 stage B: Fick diffusion (fickSolve)
        P = H.Mprof; [~,im] = min(abs(P.z)); up = (P.MbarAll - P.MbarAll(1))/(P.Msat - P.MbarAll(1)); i50 = find(up >= 0.5,1);
        o{end+1} = sprintf('       moisture by diffusion: %.1f days, wet face(s) %s; laminate %.3f %% (saturated %.3f %%), wettest %.3f %%, mid-thickness %.3f %%; degradation at the wettest point', ...
            P.t(end)/86400,P.faces,P.Mbar(end),P.Msat,max(P.M(:,end)),P.M(im,end));
        o{end+1} = sprintf('       moisture M above = initial content; half of the uptake %s (Fick, checked against the exact solution of Shen and Springer 1976)', ...
            ternary(isempty(i50),'not reached yet',sprintf('after %.1f days',P.tAll(max(i50,1))/86400)));
    end
    if H.degrade
        o{end+1} = '       matrix-dominated property degradation ON (Chamis, per-material Tg0, see materials)';
    else
        o{end+1} = '       property degradation: OFF (nominal stiffness/strength used)';
    end
    if H.aboveTg
        o{end+1} = '       *** WARNING: service temperature >= wet glass transition temperature ***';
    end
    o{end+1} = sprintf('  Free hygrothermal mid-plane strain eps0_H = [%10.3e %10.3e %10.3e]',R.eps0h);
    o{end+1} = sprintf('  Free hygrothermal curvature     kappa_H   = [%10.3e %10.3e %10.3e] 1/mm',R.kaph);
else
    o{end+1} = '  OFF: dry, nominal properties, no thermal or moisture strains.';
end
o{end+1} = '  Laminate coefficients of thermal expansion (free, per K):';
o{end+1} = sprintf('     alpha_x = %9.3f   alpha_y = %9.3f   alpha_xy = %9.3f   [1e-6/K]',1e6*R.alphaLam);
o{end+1} = sprintf('     thermal curvature per K = [%10.3e %10.3e %10.3e] 1/(mm.K)',R.kapT);
o{end+1} = '  Laminate coefficients of moisture expansion (per unit mass fraction):';
o{end+1} = sprintf('     beta_x  = %9.4f   beta_y  = %9.4f   beta_xy  = %9.4f   [-]',R.betaLam);
o{end+1} = sprintf('     moisture curvature      = [%10.3e %10.3e %10.3e] 1/mm',R.kapC);
o{end+1} = '';
o{end+1} = '--- MATERIALS ----------------------------------------------------';
for i = 1:numel(M.name)
    E1 = M.E1(i); E2 = M.E2(i); G = M.G12(i); n12 = M.nu12(i); n21 = n12*E2/E1; den = 1-n12*n21;
    o{end+1} = sprintf('m%d = %s',i,M.name{i}); %#ok<AGROW>
    if isfield(M,'source') && numel(M.source) >= i && ~isempty(M.source{i}), o{end+1} = ['   source: ' M.source{i}]; end %#ok<AGROW> imported material (roadmap F4)
    o{end+1} = sprintf('   E1=%.3f  E2=%.3f  G12=%.3f GPa   nu12=%.4f  nu21=%.4f',E1,E2,G,n12,n21); %#ok<AGROW>
    o{end+1} = sprintf('   Q11=%.3f  Q22=%.3f  Q12=%.3f  Q66=%.3f GPa  (nominal)',E1/den,E2/den,n12*E2/den,G); %#ok<AGROW>
    o{end+1} = sprintf('   Xt=%g Xc=%g Yt=%g Yc=%g S=%g MPa   a1=%g a2=%g [1e-6/K]  b1=%g b2=%g', ...
        M.Xt(i),M.Xc(i),M.Yt(i),M.Yc(i),M.S(i),1e6*M.a1(i),1e6*M.a2(i),M.b1(i),M.b2(i)); %#ok<AGROW>
    o{end+1} = sprintf('   Tg0 = %g C  (0 = no degradation)',M.Tg0(i)); %#ok<AGROW>
    if R.Me.Ez(i) > 0, o{end+1} = sprintf('   SANDWICH CORE: Ez=%g GPa  G13=%g G23=%g GPa  cell size %g mm (0 = solid)',R.Me.Ez(i),R.Me.G13(i),R.Me.G23(i),R.Me.cell(i)); end %#ok<AGROW>
    if H.on && H.degrade
        o{end+1} = sprintf('   environment-adjusted (retention %.3f, wet Tg %.1f C): E2=%.3f G12=%.3f GPa  Yt=%.1f Yc=%.1f S=%.1f MPa', ...
            H.factor(i),H.Tgw(i),R.Me.E2(i),R.Me.G12(i),R.Me.Yt(i),R.Me.Yc(i),R.Me.S(i)); %#ok<AGROW>
    end
end
o{end+1} = '';
o{end+1} = '--- PLY TABLE  (Qbar in GPa, environment-adjusted) ---------------';
o{end+1} = ' Ply  Mat  theta[deg]   t[mm]   z_bot[mm]  z_top[mm]    Qb11     Qb12     Qb22     Qb16     Qb26     Qb66';
for k = 1:n
    q = R.Qb(:,:,k)/1e3;
    o{end+1} = sprintf(' %3d  m%-2d %9.2f %8.4f %10.4f %10.4f %8.2f %8.2f %8.2f %8.2f %8.2f %8.2f', ...
        k,L.mat(k),L.th(k),L.t(k),R.z(k),R.z(k+1),q(1,1),q(1,2),q(2,2),q(1,3),q(2,3),q(3,3)); %#ok<AGROW>
end
o{end+1} = '';
o{end+1} = '--- A MATRIX  [N/mm]   (extensional stiffness) ---------------------';
o{end+1} = fmtMat(cl(R.A,tolA),'%14.5e');
o{end+1} = '--- B MATRIX  [N]      (extension-bending coupling) ---------------';
o{end+1} = fmtMat(cl(R.B,tolB),'%14.5e');
o{end+1} = '--- D MATRIX  [N.mm]   (bending stiffness) -----------------------';
o{end+1} = fmtMat(cl(R.D,tolD),'%14.5e');
o{end+1} = '--- A/h  [MPa]  (average in-plane stiffness) ---------------------';
o{end+1} = fmtMat(cl(R.A,tolA)/R.h,'%14.5e');
o{end+1} = '';
o{end+1} = '--- EFFECTIVE IN-PLANE (MEMBRANE) CONSTANTS  (from inv(ABD), M = 0) ---';
o{end+1} = sprintf('   Ex = %9.3f GPa    Ey = %9.3f GPa    Gxy = %9.3f GPa',R.Ex/1e3,R.Ey/1e3,R.Gxy/1e3);
o{end+1} = sprintf('   nu_xy = %8.4f     nu_yx = %8.4f',R.nuxy,R.nuyx);
o{end+1} = '--- EFFECTIVE FLEXURAL CONSTANTS  (from inv(ABD), N = 0) ---------------';
o{end+1} = sprintf('   Ex_f = %9.3f GPa  Ey_f = %9.3f GPa  Gxy_f = %9.3f GPa   nu_xy_f = %.4f', ...
    R.Exf/1e3,R.Eyf/1e3,R.Gxyf/1e3,R.nuxyf);
o{end+1} = '';
o{end+1} = '--- RESPONSE (mechanical + hygrothermal) -------------------------';
o{end+1} = sprintf('   Mid-plane strains  eps0  = [%11.4e %11.4e %11.4e]  (ex, ey, gxy)',R.eps0);
o{end+1} = sprintf('   Curvatures         kappa = [%11.4e %11.4e %11.4e]  [1/mm]',R.kap);
o{end+1} = '   (ply stresses: see tab "Ply strains & stresses")';
o{end+1} = '';
o{end+1} = '--- FAILURE ANALYSIS (first-ply failure, plane stress) ------------';
o{end+1} = ' Criterion          max FI    min SR   critical ply/surface   mode';
for c = 1:6
    [mx,rw] = max(Fa.FI(:,c)); [mn,rs] = min(Fa.SR(:,c));
    if isinf(mn), rr = rw; else, rr = rs; end
    o{end+1} = sprintf(' %-16s %8.3f %9.3f   L%-2d (%-6s)  %s   [%s]', ...
        Fa.names{c},mx,mn,R.layer(rr),R.surf{rr},Fa.mode{rr,c},ternary(mx>=1,'FAILED','safe')); %#ok<AGROW>
end
o{end+1} = ' FI >= 1: ply failed.  SR = factor on the applied MECHANICAL load at first-ply';
o{end+1} = ' failure (hygrothermal load kept constant): SR < 1 failed, SR = 0 failed by the';
o{end+1} = ' environment alone, SR = Inf no mechanical load applied.  Max-stress/strain FI are';
o{end+1} = ' linear ratios, Tsai-Hill/Tsai-Wu FI are quadratic -> compare criteria via SR.';
o{end+1} = ' Mechanism-based = scenarios of the tab "Loads & environment" (linearised indices, FI = 1/SR).';
o{end+1} = '';
if ~isempty(ro), o = [o shearTest45(R,M,ro)]; end
if any(R.loads ~= 0) && ~any(R.Me.Ez(L.mat) > 0)
    o{end+1} = '--- PROGRESSIVE DAMAGE (ply discount, loads scaled together) ------';
    o{end+1} = ' Criterion     first ply      knee    ultimate   (factors on the applied load)';
    Fp = defaultFail(); Fp.f12 = Fa.f12;
    for c = [4 5]
        Pd = progressiveFailure(M,L,R.loads,R.H,Fp,c,struct('ro',ro));
        o{end+1} = sprintf(' %-12s %9.3f %9.3f %11.3f',Fa.names{c},Pd.fpf,Pd.knee,Pd.ult); %#ok<AGROW>
    end
    o{end+1} = ' Hashin case, in order: load factor, ply, state, stiffness left along the load path:';
    stN = {'cracked','broken'};
    for k = 1:size(Pd.events,1)
        o{end+1} = sprintf('   %9.3f  L%-2d %-8s %6.3f',Pd.events(k,1),Pd.events(k,2),stN{Pd.events(k,3)},Pd.events(k,4)); %#ok<AGROW>
    end
    o{end+1} = [' Cracked: E2, G12 x 0.01. Broken: E1, E2, G12 x 0.01. ' ternary(isempty(ro),'Linear between failures','Nonlinear in-plane shear of the intact plies (Ramberg-Osgood) between failures') '; see the trust notes below.'];
    o{end+1} = '';
end
sfr = failSandwich(R,L,transpose(R.sigG(:,1)),transpose(R.sigG(:,2)),0,0,transpose(R.sigG(:,3)));
if sfr.on
    o{end+1} = '--- SANDWICH FAILURE MODES (membrane and bending loads only, elastic estimates) ---';
    o{end+1} = sprintf(' Core thickness %.3f mm, distance between face centres %.3f mm.',sfr.tc,sfr.d);
    for q = 1:numel(sfr.name), o{end+1} = sprintf(' %-40s FI = %8.3f   [%s]',sfr.name{q},sfr.FI(q),ternary(sfr.FI(q) >= 1,'FAILED','safe')); end %#ok<AGROW>
    o{end+1} = ' Core shear and crushing need transverse load: see the plate analysis. Ply criteria above do not apply to the core.';
    for q = 1:numel(sfr.note), o{end+1} = [' NOTE: ' sfr.note{q}]; end %#ok<AGROW>
    o{end+1} = '';
end
o{end+1} = '--- FAILURE SCENARIOS (mechanisms, worst ply) ---------------------';
mnm = mechNames();
for mm = [1 2 3 4 5 7]
    if Fa.mechOn(mm)
        [mx,pk] = max(Fa.mechPly(:,mm));
        o{end+1} = sprintf(' %-32s max FI = %7.3f  (ply %d, %g deg)  %s',mnm{mm},mx,pk,L.th(pk),ternary(mx>=1,'FAILED','safe')); %#ok<AGROW>
    else
        o{end+1} = sprintf(' %-32s off',mnm{mm}); %#ok<AGROW>
    end
end
o{end+1} = ' Delamination is evaluated in the plate analysis (needs interlaminar stresses).';
o{end+1} = '';
evR = resultEvidence(R,L); o = [o evR.lines];
s = strjoin(o,newline);
end
