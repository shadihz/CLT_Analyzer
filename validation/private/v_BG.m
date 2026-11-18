function [rows,ws] = v_BG(rows)
% BG. correlated random inputs in the Monte Carlo, Gaussian copula (roadmap F4 stage B, X27)
fx_ = fixture('AL'); ML = fx_.ML;
fx_ = fixture('AZ'); FZ = fx_.FZ; HZ = fx_.HZ;
LG = makeLaminate(ML,ML.name{1},0,1); NG = 1e5; PhiG = @(z) 0.5*erfc(-z/sqrt(2));
rvG = struct('kind',{'mat','load'},'mat',1,'prop','Xt','comp',1,'dist','normal','cov',{0.08,0.15}); eG1 = zeros(1,2); rhG = [0 0.7]; pG1 = eG1;
for kG = 1:2
    RG1 = monteCarlo(ML,LG,[1200;0;0;0;0;0],HZ,FZ,rvG,NG,struct('seed',11,'corr',[1 rhG(kG); rhG(kG) 1]));
    sR = 0.08*ML.Xt; sS = 0.15*1200; pG1(kG) = PhiG(-(ML.Xt - 1200)/sqrt(sR^2 + sS^2 - 2*rhG(kG)*sR*sS));
    eG1(kG) = abs(RG1.pof - pG1(kG))/(3*sqrt(pG1(kG)*(1 - pG1(kG))/NG));
end
rows(end+1,:) = rec('BG1 0 deg ply, normal Xt and normal Nx correlated (rho 0 and 0.7): probability of failure = the closed form Phi(-(muR - muS)/sqrt(sR^2 + sS^2 - 2 rho sR sS)) (error / 3 binomial sigma)',0,max(eG1),1, ...
    sprintf('closed form %.4f (rho 0), %.4f (rho 0.7)',pG1));
rvG2 = struct('kind',{'mat','load'},'mat',1,'prop','Xt','comp',1,'dist',{'weibull','lognormal'},'cov',{0.08,0.2});
RG2 = monteCarlo(ML,LG,[1200;0;0;0;0;0],HZ,FZ,rvG2,NG,struct('seed',12,'corr',[1 0.8; 0.8 1]));
x1 = sort(RG2.X(:,1)); x2 = sort(RG2.X(:,2)); eCd = ((1:NG)' - 0.5)/NG;
ksG = max([abs(1 - exp(-(x1/RG2.par(1,1)).^RG2.par(1,2)) - eCd); abs(PhiG((log(x2) - RG2.par(2,1))/RG2.par(2,2)) - eCd)]);
[~,i1] = sort(RG2.X(:,1)); [~,i2] = sort(RG2.X(:,2)); r1 = zeros(NG,1); r2 = r1; r1(i1) = 1:NG; r2(i2) = 1:NG; cG = corrcoef(r1,r2); spG = cG(1,2);
rows(end+1,:) = rec('BG2 Weibull Xt and lognormal Nx correlated 0.8: each keeps its distribution (Kolmogorov-Smirnov, limit 1.63/sqrt(N)) and the rank correlation = (6/pi) asin(rho/2) (error / limit)',0, ...
    max(ksG/(1.63/sqrt(NG)),abs(spG - 6/pi*asin(0.4))/(4/sqrt(NG))),1,sprintf('Spearman %.4f, Gaussian copula %.4f',spG,6/pi*asin(0.4)));
rvG3 = struct('kind','mat','mat',1,'prop',{'E1','Xt'},'dist','normal','cov',{0.05,0.08});
RG3 = monteCarlo(ML,LG,[1200;0;0;0;0;0],HZ,FZ,rvG3,3000,struct('seed',13,'corr',[1 0.6; 0.6 1])); cG = corrcoef(RG3.X); eG3 = max(abs(RG3.lam.*1200./RG3.X(:,2) - 1));
rows(end+1,:) = rec('BG3 per-sample path (random E1 with Xt, rho 0.6): sample correlation = 0.6 (limit 4 (1 - rho^2)/sqrt(N)) and lambda = Xt h / Nx in every sample (error / limit)',0, ...
    max(abs(cG(1,2) - 0.6)/(4*0.64/sqrt(3000)),eG3/1e-9),1,sprintf('correlation %.4f',cG(1,2)));
RG4a = monteCarlo(ML,LG,[1200;0;0;0;0;0],HZ,FZ,rvG,500,struct('seed',14)); RG4b = monteCarlo(ML,LG,[1200;0;0;0;0;0],HZ,FZ,rvG,500,struct('seed',14,'corr',eye(2)));
rows(end+1,:) = rec('BG4 an identity correlation matrix gives exactly the independent run (1 = yes)',1,double(isequal(RG4a.X,RG4b.X)),0,'older runs repeat');
rvG5 = struct('kind',{'mat','mat','load'},'mat',1,'prop',{'Xt','Yt',''},'comp',1,'dist','normal','cov',0.1);
bG = {eye(2), [1 0.5 0; 0.4 1 0; 0 0 1], [1 0 0; 0 0.9 0; 0 0 1], [1 1.2 0; 1.2 1 0; 0 0 1], [1 0.9 -0.9; 0.9 1 0.9; -0.9 0.9 1]}; okG = 0;
for kG = 1:numel(bG), try, monteCarlo(ML,LG,[1200;0;0;0;0;0],HZ,FZ,rvG5,10,struct('corr',bG{kG})); catch ME, okG = okG + strcmp(ME.identifier,'monteCarlo:corr'); end, end
rows(end+1,:) = rec('BG5 wrong correlation matrices are refused: wrong size, not symmetric, diagonal not 1, |rho| > 1, not positive definite (refused)',5,okG,0,'');
ws = struct();
end
