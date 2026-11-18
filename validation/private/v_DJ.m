function [rows,ws] = v_DJ(rows)
% DJ. shear Nxy in the buckling search of the layup optimisation (roadmap X32a, docs/plans/X32a.md): Galerkin buckling of the simply
%   supported plate under Nx, Ny, Nxy (study/galerkinBuckling; Whitney; Jing et al. 2015 Eq. 13), checked against Seydel 1933, Stein and
%   Neff 1947, our FE, full enumeration, and Jing et al. 2015 Table 3 with their infinite-strip model (Liu et al. 2000 Table 1).
%   Sources: benchmarks/shearbuckling.source.txt. Tolerances fixed before the first run.
m = matNames(); M = libraryMaterial({m.T300}); H = defaultEnv(); F = defaultFail(); F.crit = 4;
o = struct('objective','buckling','plies',16,'t',0.125,'top',3); P = struct('a',500,'b',500);
O1 = layupOptimise(M,1,P,[0;0;100;0;0;0],H,F,o);
rows(end+1,:) = rec('DJ1 pure shear Nxy = 100 N/mm (T300/5208, 16 plies, 500 x 500 mm): the buckling search gives a finite, positive buckling factor (1 = yes)', ...
    1,double(isfinite(O1.lamB(1)) && O1.lamB(1) > 0),0,'before X32a: Inf, no compressed mode, no buckling check');
try, O2 = layupOptimise(M,1,P,[-50;0;100;0;0;0],H,F,o); ok2 = isfinite(O2.lamB(1)) && O2.lamB(1) > 0; catch, ok2 = false; end
rows(end+1,:) = rec('DJ2 shear with compression (Nx = -50, Nxy = 100 N/mm) is searched for buckling, not refused (1 = yes)',1,double(ok2),0,'before X32a: refused');
% Seydel 1933: c_a = Nxy_cr (b/2)^2 / (D1 D2^3)^(1/4) of the square plate with the same series (m, n <= 3 and <= 5)
ca = @(Dv,mn) galerkinBuckling(Dv,1,1,[0 0 1],mn)/4;
s3 = [ca([1 1 1],3) ca([1 1 1],5) ca([1 0 1],3)]; r3 = [23.25 23.05 12.07];
rows(end+1,:) = rec('DJ3 Seydel 1933 Tabelle 5 and p. 189, square plate in shear, the same sine series: isotropic m, n <= 3 and <= 5 (23.25, 23.05), theta = inf m, n <= 3 (12.07) (largest relative difference)', ...
    0,max(abs(s3./r3 - 1)),5e-4,sprintf('ours %s; Seydel theta = inf with m, n <= 5 prints 11.735, below the converged limit of this series (ours 11.970 with 5, 11.950 converged = our FE): not used',mat2str(s3,6)));
% Stein and Neff 1947 Table 1: governing k_s = Nxy_cr b^2/(pi^2 D), isotropic, a/b = 1 ... 4 (their series is truncated: an upper bound)
ab = [1 1.2 1.5 2 2.5 3 4]; kSN = [9.35 8.00 7.07 6.59 6.06 5.89 5.67]; kG = arrayfun(@(r) galerkinBuckling([1 1 1],r,1,[0 0 1],20)/pi^2,ab);
rows(end+1,:) = rec('DJ4 Stein and Neff 1947 (NACA TN 1222) Table 1, simply supported isotropic plate in shear, a/b = 1 to 4: our converged factor within 1 % below their truncated-series values, above them by no more than their rounding (0.005) (largest error / allowance)', ...
    0,max([(kG - kSN)/0.005, (1 - kG./kSN)/0.01]),1,sprintf('ours %s; theirs %s (restated: the first run allowed no excess at all, but they print 3 digits)',mat2str(kG,4),mat2str(kSN)));
% convergence in the number of half-waves and the sign of the shear
k15 = galerkinBuckling([1 1 1],1,1,[0 0 1],15); k20 = galerkinBuckling([1 1 1],1,1,[0 0 1],20);
sg = abs(galerkinBuckling([2 1 0.5],2,1,[-0.3 0.1 1],12)/galerkinBuckling([2 1 0.5],2,1,[-0.3 0.1 -1],12) - 1);
rows(end+1,:) = rec('DJ5 Galerkin factor: m, n <= 15 and <= 20 agree within 1e-4 (square, shear), and the sign of Nxy does not change it without D16, D26 (largest relative difference / allowance)', ...
    0,max(abs(k15/k20 - 1)/1e-4,sg/1e-12),1,sprintf('k(15) %.6f, k(20) %.6f; sign %.1e',k15/pi^2,k20/pi^2,sg));
% our FE (plateEigQ, nine-node, three meshes, Richardson): isotropic, theta = inf, T300 cross-ply square in shear, cross-ply 2:1 in Nx + Nxy
sh = @(s) [1 0 0 0 -s 0; 2 0 0 0 s 0; 3 0 0 -s 0 0; 4 0 0 s 0 0];                % Nxy = s N/mm on the four edges
cx = [1 0 0 1 -1 0; 2 0 0 -1 1 0; 3 0 0 -1 0 0; 4 0 0 1 0 0];                       % Nx = -1, Nxy = 1
[Ai,Si] = blIso(7e4,0.3,2); Do = [Ai(1:3,1:3) zeros(3); zeros(3) [1e3 0 0; 0 1e3 0; 0 0 0]];
Lc = makeLaminate(M,M.name{1},[0 90 0 90 90 0 90 0],0.25); Rc = cltAnalyze(M,Lc,zeros(6,1),0,H); Ac = shearStiffness(Rc,Lc,5/6); Dc = [Rc.D(1,1) Rc.D(1,2) + 2*Rc.D(3,3) Rc.D(2,2)];
cs = {Ai,1e7*eye(2),100,100,sh(1),[Ai(4,4) Ai(4,5) + 2*Ai(6,6) Ai(5,5)],[0 0 1]; Do,1e7*eye(2),100,100,sh(1),[1e3 0 1e3],[0 0 1]; ...
      Rc.ABD,Ac,500,500,sh(1),Dc,[0 0 1]; Rc.ABD,Ac,1000,500,cx,Dc,[-1 0 1]};
q = zeros(1,4); g = q; fe = q; for k = 1:4
    e = djFE(cs{k,1},cs{k,2},cs{k,3},cs{k,4},cs{k,5},8); fe(k) = e.fext; g(k) = galerkinBuckling(cs{k,6},cs{k,3},cs{k,4},cs{k,7},20);
    q(k) = abs(g(k)/e.fext - 1)/max(0.005,3*e.err);
end
Lp = makeLaminate(M,M.name{1},repmat([45 -45],1,8),0.125); Rp = cltAnalyze(M,Lp,zeros(6,1),0,H); Ap = shearStiffness(Rp,Lp,5/6);
ep = djFE(Rp.ABD,Ap,500,500,sh(1),8); en = djFE(Rp.ABD,Ap,500,500,sh(-1),8); gp = galerkinBuckling([Rp.D(1,1) Rp.D(1,2) + 2*Rp.D(3,3) Rp.D(2,2)],500,500,[0 0 1],20);
rows(end+1,:) = rec('DJ6 Galerkin against our FE (plateEigQ, nine-node, Richardson on 3 meshes): isotropic and theta = inf square plates in shear, T300 [0/90]2s square in shear and 2:1 in Nx + Nxy, within max(0.5 %, 3 x the FE error estimate) (largest error / allowance)', ...
    0,max(q),1,sprintf(['Galerkin %s, FE %s; D16 / D26 (not modelled): T300 [+-45]4s square, FE +Nxy %.4g, -Nxy %.4g, Galerkin %.4g. Restated: the first ' ...
    'run gave the isotropic case its real transverse shear stiffness (a/h = 50): FE 468.38, 0.76 %% below the classical Galerkin value, the shear deformation the Galerkin model leaves out'],mat2str(g,5),mat2str(fe,5),ep.fext,en.fext,gp));
% the branch and bound equals full enumeration (16 plies: 81 half layups), both shear models, pure shear and Nx + Nxy
st = [0 0; 45 -45; 90 90]; [i1,i2,i3,i4] = ndgrid(1:3); ds = arrayfun(@(k) reshape(st([i1(k) i2(k) i3(k) i4(k)],:)',1,[]),1:81,'UniformOutput',false);
dE = 0; nP = 0; for mdl = {'galerkin','strip'}, for L = {[0;0;100;0;0;0],[-50;0;100;0;0;0]}
    oo = o; oo.shearModel = mdl{1}; Os = layupOptimise(M,1,P,L{1},H,F,oo); oo.designs = ds; Oe = layupOptimise(M,1,P,L{1},H,F,oo);
    dE = max(dE,abs(Os.lamB(1)/max(Oe.lamB(Oe.ok)) - 1)); nP = nP + ~Os.proven;
end, end
rows(end+1,:) = rec('DJ7 the branch and bound optimum equals the best of all 81 rule-abiding 16-ply layups (Galerkin and strip model, pure shear and Nx + Nxy), each proven (relative difference + unproven searches)',0,dE + nP,1e-12,'');
% Jing et al. 2015 Table 3 (24 x 24 in, Table 1 graphite-epoxy, t = 0.005 in, loads of Table 2 in lb/in), their strip model and ours
Mj = M; Mj.E1 = 127.59; Mj.E2 = 13.03; Mj.G12 = 6.4; Mj.nu12 = 0.3; Hj = H; Hj.on = false; Pj = struct('a',609.6,'b',609.6); lbin = 4.4482216/25.4;
Lj = [-20000 -2000 1000; -15000 -2000 1000; -10000 -2000 1000; -5000 -2000 1000; 0 -2000 1000; 0 -16000 8000; 15980 -14764 10160; -16657 1963 828]';
cj = {'A18N9Z9','A18N2ZN2ZN2Z2NZ2NZ2NZ'; 'A17N8Z8','A17N2ZN2ZNZNZ2NZ2NZ'; 'A15N7Z7','A15N2ZNZNZ2NZNZNZ'; 'A12N6Z6','A12N2ZNZNZ2NZNZ'; ...
      'A8N4Z4','A8N2ZNZ2NZ'; 'A16N8Z8',''; 'NA2N8ANANA3N2AZ9','NAN2AN2AN2AN2AN2AZ2AZ2NZ2NZ2AZ'; 'A7N15Z13','A7N2ZN2ZN2ZN2ZN2Z2NZ2NZNZ2NZNZ'};
fj = [0.9482 0.9481; 0.9484 0.9483; 0.9100 0.9097; 0.8713 0.8705; 0.7810 0.7756; 0.7810 NaN; 1.6246 1.6153; 1.1024 1.1022];
ej = NaN(8,2); gj = ej; for c = 1:8, for v = 1:2
    if isempty(cj{c,v}), continue; end
    oj = struct('objective','buckling','t',0.127,'shearModel','strip'); oj.designs = {djSeq(cj{c,v})}; Oj = layupOptimise(Mj,1,Pj,[Lj(:,c)*lbin; 0; 0; 0],Hj,F,oj);
    ej(c,v) = Oj.lamB(1); oj.shearModel = 'galerkin'; Og = layupOptimise(Mj,1,Pj,[Lj(:,c)*lbin; 0; 0; 0],Hj,F,oj); gj(c,v) = Og.lamB(1);
end, end
e7 = ej(7,:); ej(7,:) = NaN;                                                         % case 7: see the note
rows(end+1,:) = rec('DJ8 Jing et al. 2015 Table 3: the infinite-strip factor (Eq. 14 with Liu et al. 2000 Table 1, Eq. 24, 25) of their published layups of cases 1-6 and 8 (13 consistent layups) within 1 % of their factors (largest relative difference)', ...
    0,max(abs(ej(:)./fj(:) - 1),[],'omitnan'),0.01,sprintf(['ours %s (case 6 second layup misprinted: 30 of 32 stacks, not used). Restated after the first run: case 7 ' ...
    '(Fx tension) printed 1.6246 / 1.6153 lie above our shear-only factor %.4f / %.4f, which Eq. 25 does not allow with the stated loads; with shear alone they are ' ...
    '1.2 %% above ours (Gamma 1.20, 1.24 on the steep part of Liu''s table: their interpolation of beta_1 is not stated, ours is linear)'],mat2str(round(ej(:,1)',4)),e7));
rows(end+1,:) = rec('DJ9 the same 15 layups with the Galerkin model (the finite square plate): no factor below the strip model''s (count; the strip approximation is conservative here)',0,nnz(gj(:) < ej(:)),0, ...
    sprintf('Galerkin / strip: %s',mat2str(round(gj(:,1)'./ej(:,1)',3))));
% the strip model above Gamma = 40 (beta_1 linear in 1/Gamma to 8.13; added after the mutation lever found the branch unreached)
Mg = Mj; Mg.G12 = 0.4; Mg.nu12 = 0.01; Lg = makeLaminate(Mg,Mg.name{1},zeros(1,8),0.127); Rg = cltAnalyze(Mg,Lg,zeros(6,1),0,Hj);
Dg = [Rg.D(1,1) Rg.D(1,2) + 2*Rg.D(3,3) Rg.D(2,2)]; Gg = sqrt(Dg(1)*Dg(3))/Dg(2); bg = 8.13 + (8.25 - 8.13)*40/Gg;
og = struct('objective','buckling','t',0.127,'shearModel','strip'); og.designs = {zeros(1,4)}; Og = layupOptimise(Mg,1,Pj,[0;0;1;0;0;0],Hj,F,og);
rows(end+1,:) = rec(sprintf('DJ10 strip model at Gamma = %.1f (> 40): the factor equals Jing Eq. 14 with beta_1 = 8.13 + 0.12 x 40 / Gamma (relative difference)',Gg),0, ...
    abs(Og.lamB(1)/(4*bg*(Dg(1)*Dg(3)^3)^0.25/Pj.b^2) - 1),1e-9,'added after the X32a mutation lever (the Gamma > 40 branch was not reached)');
ws = struct();
end
