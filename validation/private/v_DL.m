function [rows,ws] = v_DL(rows)
% DL. reliability of centrally loaded clamped composite plates (roadmap X28c, docs/plans/X28c.md): S.C. Lin 2000 (Probab. Eng. Mech. 15,
%   327-338) Tables 1-4 and 7; plate size 100 x 100 mm from Kam, Lai, Liao 1996 (AIAA J. 34, p. 1706). Sources: benchmarks/lin2000.source.txt.
%   Tolerances fixed in the plan before the first run. Plane-stress criteria: Lin's R, T do not enter (12 random inputs instead of 14).
%   Dropped after the first run (user decision 2026-11-19, ROADMAP X77): DL3 and the reliabilities of DL6 (Lin's beta method), DL5
%   (measured COV): our first-order COV is 4-9 % above Lin's.
mu = [138.41 9.24 4.52 1.02 1.02 0.32 0.15 1537.2 1722.1 44.40 213.95 102.42]; cv = [3.6 4.3 5.5 5.5 5.5 5.9 1.2 2.2 2.2 4.2 6.2 5.9]/100;
lay = {[45*ones(1,6) -45*ones(1,6)],[45 -45 -45 45*ones(1,9)]}; grp = {1:6,7,8:12}; z6 = zeros(6,1); H = defaultEnv(); H.on = false;
c4 = {[3.94 2.29 4.14 6.15; 3.95 2.33 4.01 6.09],[4.39 2.32 4.00 6.38; 4.47 2.38 3.79 6.33]}; s3 = [6.03 5.87; 5.80 5.57];  % Tables 4, 3: rows TW, TH
cov1 = zeros(2,2,4); r2 = zeros(2,2); lam0 = zeros(2,2); e1 = 0; e2 = 0; th = cell(1,2);
for k = 1:2
    th{k} = [lay{k} fliplr(lay{k})]; f = @(x) dlLam(x,th{k},14,false,[4 3]); l0 = f(mu); lam0(k,:) = l0; g = zeros(12,2);
    for i = 1:12, d = zeros(1,12); d(i) = cv(i)*mu(i); g(i,:) = (f(mu + d) - f(mu - d))/2; end     % load change per standard deviation
    for j = 1:3, cov1(k,:,j) = 100*sqrt(sum(g(grp{j},:).^2,1))./l0; end
    cov1(k,:,4) = 100*sqrt(sum(g.^2,1))./l0;
    m2 = mu; m2(10) = 42.70; c2 = cv; c2(10) = 0.062; l2 = f(m2); g2 = zeros(5,2);                  % Table 3 statistics of Yt
    for i = 8:12, d = zeros(1,12); d(i) = c2(i)*m2(i); g2(i-7,:) = (f(m2 + d) - f(m2 - d))/2; end
    r2(k,:) = (100*sqrt(sum(g2.^2,1))./l2)./reshape(cov1(k,:,3),1,2);
    e1 = max(e1,max(max(abs(reshape(cov1(k,:,:),2,4)./c4{k} - 1)./[0.15 0.15 0.15 0.10])));
    e2 = max(e2,max(abs(r2(k,:)./(s3(k,:)./c4{k}(:,3)') - 1))/0.10);
end
rows(end+1,:) = rec('DL1 Lin 2000 Table 4: COV of the first-ply failure load of the clamped [45_6/-45_6]s and [45/-45_2/45_9]s plates (centre point load, Tsai-Wu and Tsai-Hill) from materials, thickness, strengths and all inputs, first order: within 15 % (all inputs 10 %) of Lin''s (largest error / allowance)', ...
    0,e1,1,sprintf('ours TW %s / %s, TH %s / %s %%; means (not checked, point load: ROADMAP X76) ours TW %s N, Lin 1302.6 / 2097.0 N, measured 1296.3 / 2091.6 N', ...
    mat2str(round(reshape(cov1(1,1,:),1,4),2)),mat2str(round(reshape(cov1(2,1,:),1,4),2)),mat2str(round(reshape(cov1(1,2,:),1,4),2)),mat2str(round(reshape(cov1(2,2,:),1,4),2)),mat2str(round(lam0(:,1)',1))));
rows(end+1,:) = rec('DL2 Lin Tables 3 and 4: strength part of the COV with Yt 42.70 MPa / 6.2 % against 44.40 / 4.2 %, ratio within 10 % of Lin''s (largest error / allowance)', ...
    0,e2,1,sprintf('ours %s, Lin %s',mat2str(round(r2,3)),mat2str(round(s3./[c4{1}(:,3)'; c4{2}(:,3)'],3))));
% DL6 Table 7: mean uniform-load first-ply failure load (Lin's mean read back from his normal beta-method reliabilities, z linear in the load)
c = polyfit([17400 18400 19400],-sqrt(2)*erfcinv(2*[.9945 .9446 .7542]),1); mL = -c(2)/c(1); mO = dlLam(mu,th{2},14,true,4);
rows(end+1,:) = rec('DL6 Lin Table 7 ([45/-45_2/45_9]s, uniform load): our mean Tsai-Wu first-ply failure load on a 14 x 14 mesh (element centres at Lin''s Gauss-point distance from the clamped edge; restated from 32 x 32, the edge value does not converge) within 10 % of the mean read back from Table 7 (relative difference)', ...
    0,abs(mO/mL - 1),0.10,sprintf('ours %.0f N, Lin %.0f N',mO,mL));
% DL4 FORM / SORM against Monte Carlo of the same model ([45/-45_2/45_9]s, point load near pf 0.1, normal inputs)
F4 = defaultFail(4); [l0,M,L,P] = dlLam(mu,th{2},14,false,4); P.pts(5) = l0*(1 - 1.28*cov1(2,1,4)/100); rv = dlRv('normal',cv); N = 4000;
Rr = reliability(M,L,z6,H,F4,rv,struct('plate',P)); Mc = plateMonteCarlo(P,M,L,H,F4,rv,N,struct('out',{{'fpf'}})); p = mean(Mc.fpf <= 1); se = sqrt(p*(1 - p)/N);
rows(end+1,:) = rec('DL4 [45/-45_2/45_9]s, point load near pf 0.1, 12 normal inputs: FORM and SORM probabilities within 3 standard errors of plateMonteCarlo (N = 4000) of the same model (largest error / allowance)', ...
    0,max(abs([Rr.pfForm Rr.pfSorm] - p))/(3*se),1,sprintf('FORM %.4f, SORM %.4f, Monte Carlo %.4f +- %.4f, %d evaluations',Rr.pfForm,Rr.pfSorm,p,se,Rr.nEval));
ws = struct();
end
