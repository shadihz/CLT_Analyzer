function [rows,ws] = v_BA(rows)
% BA. Monte Carlo of the laminate (roadmap F2 stage B); Philippidis, Lekou 1998 and Frangopol, Recek 2003 (benchmarks/montecarlo.source.txt)
fx_ = fixture('AL'); ML = fx_.ML;
fx_ = fixture('AZ'); FZ = fx_.FZ; HZ = fx_.HZ;
fx_ = fixture('B'); k = fx_.k;
wbA = [875.862 529.441 7.379 30.008 21.241]; wbB = [20.500 15.619 5.660 4.246 8.960]; prA = {'Xt','Xc','Yt','Yc','S'};   % Philippidis Table 1 (Weibull scale, shape)
wbM = [853.175 511.905 6.823 27.294 20.111]; wbV = [2665.296 1621.580 1.947 52.633 7.199];                                 % ... mean, variance
MPh = libraryMaterial('E-glass/epoxy'); MPh.name = {'ph'}; for kB = 1:5, MPh.(prA{kB}) = wbM(kB); end
rvW = struct('kind','mat','mat',1,'prop',prA,'dist','weibull','mean',num2cell(wbM),'cov',num2cell(sqrt(wbV)./wbM));
RB1 = monteCarlo(MPh,makeLaminate(MPh,'ph',15,1),[1;0;0;0;0;0],HZ,FZ,rvW,10,struct('seed',1)); eB1 = max(abs([RB1.par(:,1)'./wbA - 1, RB1.par(:,2)'./wbB - 1]));
rows(end+1,:) = rec('BA1 Weibull scale and shape from the mean and CoV = Philippidis, Lekou Table 1 (five strengths, max relative error)',0,eB1,1e-3,'Gamma-function moments');
rvX = struct('kind','mat','mat',1,'prop','Xt','dist','weibull','scale',wbA(1),'shape',wbB(1)); NB = 20000;
RB2 = monteCarlo(MPh,makeLaminate(MPh,'ph',0,1),[1;0;0;0;0;0],HZ,FZ,rvX,NB,struct('seed',2)); sB = sort(RB2.lam);
ksB = max(abs((1:NB)'/NB - (1 - exp(-(sB/wbA(1)).^wbB(1)))));
rows(end+1,:) = rec('BA2 0 deg ply, Weibull Xt: the failure stress follows the Weibull distribution of Xt (Kolmogorov-Smirnov distance, limit 1.63/sqrt(N) at 99 %)',0,ksB,1.63/sqrt(NB),sprintf('N = %d',NB));
MFr = libraryMaterial('E-glass/epoxy'); MFr.name = {'fr'}; MFr.E1 = 55; MFr.E2 = 18; MFr.G12 = 8; MFr.nu12 = 0.25; MFr.Xt = 1500; MFr.Xc = 1250; MFr.Yt = 50; MFr.Yc = 200; MFr.S = 100;   % Frangopol, Recek Fig. 10
LFr = makeLaminate(MFr,'fr',[90 0],[3 3]); PB = progressiveFailure(MFr,LFr,[1;0;0;0;0;0],HZ,FZ,FZ.crit); NmB = PB.fpf/1.25; sgB = sqrt(log(1 + 0.2^2));
RB3 = monteCarlo(MFr,LFr,[NmB;0;0;0;0;0],HZ,FZ,struct('kind','load','comp',1,'dist','lognormal','cov',0.2),NB,struct('seed',3));
pB3 = 1 - 0.5*erfc(-(log(PB.fpf) - (log(NmB) - sgB^2/2))/sgB/sqrt(2)); eB3 = max(abs(RB3.lam.*RB3.X(:,1)/PB.fpf - 1));
rows(end+1,:) = rec('BA3 lognormal Nx only: lambda N = the deterministic first-ply load in every sample, and the probability of failure = the lognormal closed form (error / 3 binomial sigma)',0, ...
    max(eB3/1e-10,abs(RB3.pof - pB3)/(3*sqrt(pB3*(1 - pB3)/NB))),1,sprintf('POF %.4f, closed form %.4f',RB3.pof,pB3));
LB4 = makeLaminate(ML,ML.name{1},[0 45 -45 90 90 -45 45 0],0.125); PB4 = progressiveFailure(ML,LB4,[100;0;0;0;0;0],HZ,FZ,FZ.crit);
rv0 = struct('kind',{'mat','load'},'mat',1,'prop','Xt','comp',1,'dist',{'weibull','lognormal'},'cov',0); rv0E = [rv0 struct('kind','mat','mat',1,'prop','E1','comp',1,'dist','normal','cov',0)];
RB4 = monteCarlo(ML,LB4,[100;0;0;0;0;0],HZ,FZ,rv0,20,struct('seed',4)); RB4e = monteCarlo(ML,LB4,[100;0;0;0;0;0],HZ,FZ,rv0E,20,struct('seed',4,'ult',true));
rows(end+1,:) = rec('BA4 every CoV = 0: every sample = the deterministic first-ply (and ultimate) load factor, fast and per-sample paths (max relative difference)',0, ...
    max(abs([RB4.lam/PB4.fpf; RB4e.lam/PB4.fpf; RB4e.ult/PB4.ult] - 1)),1e-9,'');
rvS = struct('kind',{'mat','load'},'mat',1,'prop','Xt','comp',1,'dist',{'weibull','lognormal'},'cov',{0.08,0.15});
RB5a = monteCarlo(ML,LB4,[100;0;0;0;0;0],HZ,FZ,rvS,200,struct('seed',5)); RB5b = monteCarlo(ML,LB4,[100;0;0;0;0;0],HZ,FZ,rvS,200,struct('seed',5)); RB5c = monteCarlo(ML,LB4,[100;0;0;0;0;0],HZ,FZ,rvS,200,struct('seed',6));
rows(end+1,:) = rec('BA5 the same seed repeats the run exactly, another seed does not (1 = yes)',1,double(isequal(RB5a.lam,RB5b.lam) && ~isequal(RB5a.lam,RB5c.lam)),0,'private random stream');
RB5e = monteCarlo(ML,LB4,[100;0;0;0;0;0],HZ,FZ,[rvS struct('kind','mat','mat',1,'prop','E1','comp',1,'dist','normal','cov',0)],200,struct('seed',5));
rows(end+1,:) = rec('BA6 vectorised path (random strength and load) = per-sample path (a zero-CoV modulus forces it) (max relative difference)',0,max(abs(RB5e.lam./RB5a.lam - 1)),1e-9,'');
rkB = [29 1;46 2;61 3;76 4;89 5;103 6;154 10;298 22;660 54]; rkA = [299 1;473 2;628 3;1049 6];   % CMH-17-1H Tables 8.5.12, 8.5.13
okR = arrayfun(@(k) basisRank(rkB(k,1),0.1,0.95) == rkB(k,2) && basisRank(rkB(k,1) - 1,0.1,0.95) == rkB(k,2) - 1,1:size(rkB,1));
okR = [okR arrayfun(@(k) basisRank(rkA(k,1),0.01,0.95) == rkA(k,2) && basisRank(rkA(k,1) - 1,0.01,0.95) == rkA(k,2) - 1,1:size(rkA,1))];
rows(end+1,:) = rec('BA7 nonparametric basis ranks = CMH-17 Tables 8.5.12 (B) and 8.5.13 (A): rank and the smallest n for it (wrong entries)',0,nnz(~okR),0,'exact binomial: B needs n >= 29, A n >= 299');
thB = [15 20 30 45 60]; rdB = [59.5 39.2 22.2 12.2 9.0]; mdB = zeros(1,5);                                                    % medians read from Figs 4 (MC), 5, 6 (EDW)
for kB = 1:5
    RB8 = monteCarlo(MPh,makeLaminate(MPh,'ph',thB(kB),1),[1;0;0;0;0;0],HZ,FZ,struct('kind','mat','mat',1,'prop',prA,'dist','weibull','scale',num2cell(wbA),'shape',num2cell(wbB)),NB,struct('seed',7));
    mdB(kB) = median(RB8.lam); if kB == 1, sB8 = sort(RB8.lam); q9B = sB8(round(0.9*NB)); p5B = mean(RB8.lam <= 50); end
end
eB8 = [mdB./rdB - 1, q9B/69.5 - 1, p5B - 0.15];
rows(end+1,:) = rec('BA8 Philippidis, Lekou off-axis coupons (Tsai-Hahn, Weibull strengths): median failure stress at 15/20/30/45/60 deg, 15 deg 90 % stress and POF at 50 MPa (max relative error)',0,max(abs(eB8)),0.05, ...
    sprintf('medians %s MPa against %s read; 45 deg: the EDW curve reads 4 %% low, their ROS curve on ours',mat2str(round(mdB,1)),mat2str(rdB)));
rB9 = [0.0131 0.0180 0.0226 0.0193 0.0161 0.0126 0.0138 0.0292 0.0302 0.0118 0.0029 0.0006 0]; tB9 = 3*[1/300 1/60 1/30 1/6 0.2 0.25 1/3 0.5 1 4/3 5/3 2 10]; pB9 = zeros(size(tB9));   % Fig. 14
rvF = struct('kind','load','comp',{1,2},'dist','lognormal','cov',0.2);
for kB = 1:numel(tB9), RB9 = monteCarlo(MFr,makeLaminate(MFr,'fr',[90 0],[tB9(kB) 3]),[200;100;0;0;0;0],HZ,FZ,rvF,50000,struct('seed',8)); pB9(kB) = RB9.pof; end
rows(end+1,:) = rec('BA9 Frangopol, Recek Fig. 14: two-layer [90/0] plate, lognormal Nx and Ny (means 200, 100 N/mm, CoV 20 %), probability of failure against t1/t2 (max difference)',0,max(abs(pB9 - rB9)),0.004, ...
    sprintf('ours %s; their 50,000-sample curve read at 250 dpi',mat2str(round(pB9,4))));
RB10 = monteCarlo(ML,makeLaminate(ML,ML.name{1},0,1),[100;0;0;0;0;0],HZ,FZ,[struct('kind','mat','mat',1,'prop','Xt','dist','normal','cov',0.08) struct('kind','mat','mat',1,'prop','E2','dist','normal','cov',0.1)],2000,struct('seed',9));
rows(end+1,:) = rec('BA10 drivers: 0 deg ply under Nx, the first-ply load follows Xt, not E2 (1 = yes)',1,double(RB10.drivers(1) > 0.99 && abs(RB10.drivers(2)) < 0.1),0,mat2str(round(RB10.drivers,3)));
bB = {struct('kind','mat','mat',1,'prop','Xt','dist','normal','cov',-0.1),struct('kind','mat','mat',1,'prop','Xt','dist','foo','cov',0.1), ...
    struct('kind','mat','mat',1,'prop','Xt','dist','weibull','scale',100,'shape',0),struct('kind','bar','dist','normal','cov',0.1)}; okB = 0;
for kB = 1:4, try, monteCarlo(ML,LB4,[100;0;0;0;0;0],HZ,FZ,bB{kB},10); catch ME, okB = okB + strcmp(ME.identifier,'monteCarlo:rv'); end, end
rows(end+1,:) = rec('BA11 wrong random inputs are refused: negative CoV, unknown distribution, Weibull shape 0, unknown kind (refused)',4,okB,0,'');
ws = struct();
end
