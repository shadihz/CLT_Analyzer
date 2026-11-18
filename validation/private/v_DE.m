function [rows,ws] = v_DE(rows)
% DE. reliability by FORM / SORM (roadmap X28, docs/plans/X28.md): formSorm against closed forms and Hohenbichler et al. 1987, reliability
%   on the laminate and the plate against monteCarlo / plateMonteCarlo. Tolerances, N and seeds fixed before the first run.
m = matNames(); H = struct('on',false,'T',23,'Tsf',23,'Mc',0,'Tref',23,'degrade',false); F1 = defaultFail(1); z6 = zeros(6,1);
Phi = @(x) 0.5*erfc(-x/sqrt(2));
M = libraryMaterial({m.T300}); L1 = makeLaminate(M,1,0,1); mR = M.Xt; mS = 1000; ld = [mS;0;0;0;0;0];
rvN = [struct('kind','mat','mat',1,'prop','Xt','comp',[],'dist','normal','cov',0.08) struct('kind','load','mat',[],'prop','','comp',1,'dist','normal','cov',0.10)];
bN = (mR - mS)/hypot(0.08*mR,0.10*mS); RN = reliability(M,L1,ld,H,F1,rvN,struct());
rows(end+1,:) = rec('DE1 0 deg ply (1 mm) under Nx, Xt and Nx normal (cov 8 %, 10 %): FORM beta and SORM probability against the exact linear limit state R - S (largest relative error)',0, ...
    max([abs(RN.beta/bN - 1) abs(RN.pfSorm/Phi(-bN) - 1)]),1e-6,sprintf('beta %.6f against %.6f',RN.beta,bN));
rvL = rvN; rvL(1).dist = 'lognormal'; rvL(2).dist = 'lognormal'; sR = sqrt(log(1 + 0.08^2)); sS = sqrt(log(1 + 0.1^2));
bL = ((log(mR) - sR^2/2) - (log(mS) - sS^2/2))/hypot(sR,sS); RL = reliability(M,L1,ld,H,F1,rvL,struct());
rows(end+1,:) = rec('DE2 the same with lognormal Xt and Nx: beta against ln(medR / medS) / sqrt(sR^2 + sS^2) (relative error)',bL,RL.beta,1e-6,'exact');
RC = reliability(M,L1,ld,H,F1,rvN,struct('corr',[1 0.5; 0.5 1])); bC = (mR - mS)/sqrt((0.08*mR)^2 + (0.1*mS)^2 - 2*0.5*0.08*mR*0.1*mS);
rows(end+1,:) = rec('DE5 the normal pair of DE1 correlated 0.5 (Gaussian copula as the Monte Carlo): beta against (muR - muS) / sqrt(sR^2 + sS^2 - 2 rho sR sS) (relative error)',bC,RC.beta,1e-6,'exact');
k = 0.2; RP = formSorm(@(u) 3 - u(3) + k/2*(u(1)^2 + u(2)^2),3,struct());
rows(end+1,:) = rec('DE4 SORM on the paraboloid g = 3 - u3 + 0.1 (u1^2 + u2^2): both curvatures 0.2 (1e-4), pfSorm = Breitung Phi(-3) / (1 + 0.6) (1e-4), pfForm = Phi(-3) (1e-6) (largest error / allowance)',0, ...
    max([max(abs(RP.kappa - k))/1e-4 abs(RP.pfSorm/(Phi(-3)/1.6) - 1)/1e-4 abs(RP.pfForm/Phi(-3) - 1)/1e-6]),1,sprintf('kappa %s',mat2str(RP.kappa,6)));
% Der Kiureghian, Lin, Hwang 1987, Example 1 (benchmarks/form.source.txt; Hohenbichler et al. 1987 p. 280 does not reproduce: noted there)
mu9 = [120 120 120 120 50 40]; sd9 = [12 12 12 12 15 12]; s9 = sqrt(log(1 + (sd9./mu9).^2)); m9 = log(mu9) - s9.^2/2; a9 = [1 2 2 1 -5 -5];
R9 = formSorm(@(u) a9*exp(m9 + s9.*u)',6,struct()); rng(9); X9 = exp(m9 + s9.*randn(1e6,6)); p9 = mean(X9*a9' <= 0);
se9 = hypot(sqrt(p9*(1 - p9)/1e6),sqrt(1.21e-2*(1 - 1.21e-2)/1e5));
e9 = max([abs(R9.pfForm/(0.78*1.21e-2) - 1)/0.015 abs(R9.pfSorm/(0.992*1.21e-2) - 1)/0.015 abs(p9 - 1.21e-2)/(3*se9)]);
rows(end+1,:) = rec('DE9 Der Kiureghian, Lin, Hwang 1987 Example 1 (one-bay frame, six lognormal variables): FORM = pf (1 - 22 %), Breitung (curvature-fitted) = pf (1 - 0.8 %) with pf = 1.21e-2, each within 1.5 %; our Monte Carlo (1e6) within 3 standard errors of 1.21e-2 (largest error / allowance)',0, ...
    e9,1,sprintf('FORM %.4g, Breitung %.4g, Monte Carlo %.4g; beta %.4f',R9.pfForm,R9.pfSorm,p9,R9.beta));
rng(10); [Q,~] = qr(randn(3)); gR = @(u) 3 - u*Q(:,3) + k/2*((u*Q(:,1))^2 + (u*Q(:,2))^2); RR = formSorm(gR,3,struct()); R1 = formSorm(gR,3,struct('maxit',1));
rows(end+1,:) = rec('DE10 the paraboloid of DE4 in rotated coordinates (Hessian with off-diagonal terms; added after the mutation lever): curvatures 0.2 (1e-4) and beta 3 (1e-6); opt.maxit = 1 is respected (not converged) (largest error / allowance; 2 if the option is ignored)',0, ...
    max(max(abs(RR.kappa - k))/1e-4,abs(RR.beta - 3)/1e-6) + 2*R1.converged,1,sprintf('kappa %s',mat2str(RR.kappa,6)));
ok7 = 0; try, reliability(M,L1,ld,H,F1,rvN([]),struct()); catch ME, ok7 = ok7 + strcmp(ME.identifier,'reliability:rv'); end
try, reliability(M,L1,ld,H,F1,rvN,struct('out','stress')); catch ME, ok7 = ok7 + strcmp(ME.identifier,'reliability:out'); end
Rn = formSorm(@(u) 1 + u(1)^2,1,struct()); ok7 = ok7 + (~Rn.converged && ~isempty(Rn.message));
Rm1 = formSorm(@(u) -1 - u(1),1,struct()); ok7 = ok7 + (abs(Rm1.beta + 1) < 1e-6 && abs(Rm1.pfForm - Phi(1)) < 1e-6);
rows(end+1,:) = rec('DE7 no random input and an unknown output are refused; a limit state that never fails is reported (converged false, message); failing at the mean gives beta = -1 and pf = Phi(1) (cases)',4,ok7,0,'');
% laminate against Monte Carlo
L3 = makeLaminate(M,1,[0 90 90 0],0.25); F4 = defaultFail(4); R0 = cltAnalyze(M,L3,ld,0,H); [~,S0] = failCalc(R0.sigMm,R0.sigMh,R0.epsMm,R0.epsMh,R0.mrow,R0.Me,F4,4);
ld3 = ld*min(S0)/1.3; rv3 = [struct('kind','mat','mat',1,'prop','Xt','comp',[],'dist','weibull','cov',0.08) struct('kind','mat','mat',1,'prop','Yt','comp',[],'dist','weibull','cov',0.10) ...
    struct('kind','load','mat',[],'prop','','comp',1,'dist','lognormal','cov',0.10)];
R3 = reliability(M,L3,ld3,H,F4,rv3,struct()); N3 = 200000; Mc3 = monteCarlo(M,L3,ld3,H,F4,rv3,N3,struct()); p3 = Mc3.pof;
rows(end+1,:) = rec('DE3 [0/90]s, Tsai-Wu, Weibull Xt and Yt, lognormal Nx (factor 1.3 at the mean): pfSorm against monteCarlo (N = 200000) within 3 standard errors plus 10 % of pf (error / allowance)',0, ...
    abs(R3.pfSorm - p3)/(3*sqrt(p3*(1 - p3)/N3) + 0.1*p3),1,sprintf('FORM %.4g, SORM %.4g, Monte Carlo %.4g; %d evaluations',R3.pfForm,R3.pfSorm,p3,R3.nEval));
% plate against plateMonteCarlo
P = ssPlateInput(R0,L3,100,100,8,8); P.press = [1e-3 0 0 100 100]; Rp = plateSolve(P); Rr = plateRecover(Rp,R0,L3,F4,z6);
P.press(1) = P.press(1)*plateFailureLoad(Rp,Rr,R0,L3,F4,z6).lambda/1.25;
rv6 = [struct('kind','mat','mat',1,'prop','Yt','comp',[],'plies',[],'dist','lognormal','cov',0.10) struct('kind','thick','mat',[],'prop','','comp',[],'plies',1:4,'dist','lognormal','cov',0.05) ...
    struct('kind','load','mat',[],'prop','','comp',[],'plies',[],'dist','lognormal','cov',0.10)];
R6 = reliability(M,L3,z6,H,F4,rv6,struct('plate',P)); N6 = 4000; Mc6 = plateMonteCarlo(P,M,L3,H,F4,rv6,N6,struct('out',{{'fpf'}})); p6 = mean(Mc6.fpf <= 1);
rows(end+1,:) = rec('DE6 simply supported [0/90]s plate under pressure (factor 1.25 at the mean), lognormal Yt, thickness and load: pfSorm against plateMonteCarlo (N = 4000) within 3 standard errors plus 10 %, and FORM / SORM with fewer than 1/20 of the evaluations (error / allowance; 2 if more evaluations)',0, ...
    abs(R6.pfSorm - p6)/(3*sqrt(p6*(1 - p6)/N6) + 0.1*p6) + 2*(R6.nEval > N6/20),1,sprintf('FORM %.4g, SORM %.4g, Monte Carlo %.4g; %d evaluations',R6.pfForm,R6.pfSorm,p6,R6.nEval));
e8 = max([abs(sum(R3.alpha.^2) - 1) abs(sum(R6.alpha.^2) - 1)])/1e-9 + max(abs([R3.gStar R6.gStar]))/1e-6;
rows(end+1,:) = rec('DE8 importance factors alpha^2 sum to 1 (1e-9) and the design point lies on the limit state, |g(u*)| / |g(0)| < 1e-6, in DE3 and DE6 (sum of error / allowance)',0,e8,1,'');
ws = struct();
end
