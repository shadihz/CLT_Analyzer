function [rows,ws] = v_DD(rows)
% DD. Monte Carlo of the plate (roadmap X25, docs/plans/X25.md): plateMonteCarlo against closed forms of the thickness and load
%   scaling, the fast path against the per-sample path, Onkar, Upadhyay, Yadav 2007 (Tables 1, 2) and Singh, Yadav, Iyengar 2001
%   (Table 1, Fig. 1). Tolerances, N and seeds fixed before the first run.
m = matNames(); H = struct('on',false,'T',23,'Tsf',23,'Mc',0,'Tref',23,'degrade',false); F = defaultFail(4); z6 = zeros(6,1);
M = libraryMaterial({m.T300}); L = makeLaminate(M,1,[0 90 90 0],0.25); R = cltAnalyze(M,L,z6,0,H);
P = ssPlateInput(R,L,100,100,8,8); P.press = [1e-3 0 0 100 100]; P.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0];
Pb = P; Pb.analysis = 'buckle'; Pb.nmodes = 1; P.lines(:,4) = P.lines(:,4)*plateSolve(Pb).buck.lambda(1)/1.2;   % buckling factor 1.2 at the mean
w0 = max(abs(plateSolve(P).w(:))); L1 = L; L1.t = 1.1*L.t; R1 = cltAnalyze(M,L1,z6,0,H); P1 = P; P1.ABD = R1.ABD; P1.As = shearStiffness(R1,L1,5/6);
d = abs(max(abs(plateSolve(P1).w(:)))/w0*1.1^3 - 1);                                      % departure from w ~ t^-3 (transverse shear)
t0 = 0.25; s = sqrt(log(1 + 0.05^2)); mu = log(t0) - s^2/2; N = 1000;
Rm = plateMonteCarlo(P,M,L,H,F,struct('kind','thick','plies',1:4,'dist','lognormal','cov',0.05),N,struct('out',{{'w','buckle'}}));
Ew = w0*t0^3*exp(-3*mu + 4.5*s^2); cw = sqrt(exp(9*s^2) - 1);
e1 = max(abs(mean(Rm.w)/Ew - 1)/(3*cw/sqrt(N) + d),abs(std(Rm.w)/mean(Rm.w)/cw - 1)/(3/sqrt(2*N) + d));
rows(end+1,:) = rec('DD1 thin simply supported [0/90]s (a/h = 100, 8 x 8), one lognormal thickness of all plies (cov 5 %, N = 1000): mean and cov of max |w| against w ~ t^-3 (lognormal closed form) within 3 standard errors plus the shear departure (largest error / allowance)',0, ...
    e1,1,sprintf('mean %.5g against %.5g, cov %.4f against %.4f, shear departure %.2e',mean(Rm.w),Ew,std(Rm.w)/mean(Rm.w),cw,d));
pB = 0.5*erfc(-(log(t0*1.2^(-1/3)) - mu)/s/sqrt(2)); seB = sqrt(pB*(1 - pB)/N);
rows(end+1,:) = rec('DD3 the same run, buckling under Nx (factor 1.2 at the mean): P(buckling factor <= 1) against the lognormal closed form of b ~ t^3 within 3 binomial standard errors (error / allowance)',0, ...
    abs(mean(Rm.buck <= 1) - pB)/(3*seB),1,sprintf('pof %.4f against %.4f',mean(Rm.buck <= 1),pB));
Pq = P; Pq.lines = zeros(0,6); Rq = plateSolve(Pq); l1 = plateFailureLoad(Rq,plateRecover(Rq,R,L,F,z6),R,L,F,z6).lambda;   % pressure only (first run: the DD3 edge loads stayed in, setup fixed)
P2 = P; P2.press(1) = P.press(1)*l1/1.15; Pq.press(1) = P2.press(1); N2 = 4000;
R2 = plateMonteCarlo(Pq,M,L,H,F,struct('kind','load','dist','normal','cov',0.1),N2,struct('out',{{'fpf'}}));
p2 = 0.5*erfc((1.15 - 1)/0.1/sqrt(2)); e2 = max(abs(R2.fpf.*R2.X(:,1)/1.15 - 1));
rows(end+1,:) = rec('DD2 only the load scale random (normal, cov 10 %, N = 4000), first-ply factor 1.15 at the mean: fpf = 1.15 / scale per sample (1e-12) and P(fpf <= 1) = 1 - Phi(1.5) within 3 binomial standard errors (error / allowance; 2 if a sample differs)',0, ...
    abs(mean(R2.fpf <= 1) - p2)/(3*sqrt(p2*(1 - p2)/N2)) + 2*(e2 > 1e-12),1,sprintf('pof %.4f against %.4f, per sample %.1e',mean(R2.fpf <= 1),p2,e2));
rv4 = [struct('kind','mat','mat',1,'prop','Xt','dist','normal','cov',0.05) struct('kind','load','mat',[],'prop','','dist','normal','cov',0.1)];
o4 = struct('out',{{'w','fpf','fi','buckle'}}); Ra = plateMonteCarlo(P2,M,L,H,F,rv4,60,o4); o4.path = 'sample'; Rb = plateMonteCarlo(P2,M,L,H,F,rv4,60,o4);
e4 = max([max(abs(Ra.w./Rb.w - 1)) max(abs(Ra.fpf./Rb.fpf - 1)) max(abs(Ra.fi./Rb.fi - 1)) max(abs(Ra.buck./Rb.buck - 1))]);
rows(end+1,:) = rec('DD4 strength and load scale random (Xt and load, 60 samples, same seed): the fast path equals the per-sample path in w, fpf, the largest index and the buckling factor (largest relative difference; 1 if the paths are not the ones named)',0, ...
    e4 + ~(strcmp(Ra.path,'fast') && strcmp(Rb.path,'per sample')),1e-10,sprintf('%s / %s',Ra.path,Rb.path));
o5 = o4; o5.path = 'auto'; tic; plateMonteCarlo(P2,M,L,H,F,rv4,1000,o5); tA = toc; tic; plateMonteCarlo(P2,M,L,H,F,rv4,1000,o4); tB = toc;
rows(end+1,:) = rec('DD5 the fast path is at least 20 times faster than the per-sample path on the inputs of DD4 with 1000 samples (restated twice: first written for 60 samples, 9 times, then 200 samples, 12 times; the fast path has a fixed cost of two solves and one recovery, a full sample about 8 ms, so the ratio grows with N; failCalc vectorised meanwhile) (1 if not)',0,double(tB/tA < 20),0,sprintf('%.3f s against %.3f s (%.0f times)',tA,tB,tB/tA));
rv6 = [struct('kind','mat','mat',1,'prop','E1','dist','normal','cov',0.05) struct('kind','mat','mat',1,'prop','Xt','dist','normal','cov',0.05)];
o6 = struct('out',{{'w'}},'corr',[1 0.7; 0.7 1]); R6 = plateMonteCarlo(P,M,L,H,F,rv6,200,o6); c6 = corrcoef(R6.X);
o6.corr = eye(2); Ri = plateMonteCarlo(P,M,L,H,F,rv6,30,o6); R0 = plateMonteCarlo(P,M,L,H,F,rv6,30,struct('out',{{'w'}}));
rows(end+1,:) = rec('DD6 E1 and Xt correlated 0.7 through the plate (N = 200): sample correlation 0.7 within 4 (1 - rho^2) / sqrt(N), and the identity matrix repeats the independent run exactly (error / allowance; 2 if not identical)',0, ...
    abs(c6(1,2) - 0.7)/(4*0.51/sqrt(200)) + 2*~isequal(Ri.w,R0.w),1,sprintf('correlation %.3f',c6(1,2)));
PT = P; PT.outline = [0 0; 100 0; 100 100; 0 100]; PT.tri = [100/8 1]; PT.cut = zeros(0,6); PT.lines = zeros(0,6);
R7 = plateMonteCarlo(PT,M,L,H,F,struct('kind','thick','plies',1:4,'dist','lognormal','cov',0.05),5,struct('out',{{'w'}},'solve',@plateSolveTri)); e7 = 0;
for k = 1:5
    Lk = L; Lk.t(:) = R7.X(k,1); Rk = cltAnalyze(M,Lk,z6,0,H); Pk = PT; Pk.ABD = Rk.ABD; Pk.As = shearStiffness(Rk,Lk,5/6); Pk.I = plateInertia(Rk,Lk,M);
    e7 = max(e7,abs(max(abs(plateSolveTri(Pk).w(:)))/R7.w(k) - 1));
end
rows(end+1,:) = rec('DD7 the free outline (triangles, h = a/8) through opt.solve: max |w| of 5 samples with a random thickness equals plateSolveTri at that thickness (largest relative difference)',0,e7,1e-10,'general meshes');
bad = {{P,M,L,H,F,rv4,10,struct('out',{{'stress'}})},{rmfield(P,'lines'),M,L,H,F,rv4,10,struct('out',{{'buckle'}})}, ...
    {P,setfield(M,'rho',0),L,H,F,rv4,10,struct('out',{{'freq'}})},{P,M,L,H,F,rv4,0,struct()},{P,M,L,H,F,struct('kind','xyz','dist','normal','cov',0.1),10,struct()}}; %#ok<SFLD>
id8 = {'plateMonteCarlo:out','plateMonteCarlo:buckle','plateMonteCarlo:mass','plateMonteCarlo:N','monteCarlo:rv'}; ok8 = 0;
for k = 1:5, try, plateMonteCarlo(bad{k}{:}); catch ME, ok8 = ok8 + strcmp(ME.identifier,id8{k}); end, end
rows(end+1,:) = rec('DD8 refused: an unknown output, buckling without an in-plane load, frequencies without mass, N < 1, an unknown random kind (cases refused)',5,ok8,0,'');
R12 = plateMonteCarlo(P,M,L,H,F,struct('kind','thick','plies',1:4,'dist','lognormal','cov',0.05),200,struct('out',{{'w'}},'progress',@(f) true));
rows(end+1,:) = rec('DD11 a progress function that asks to stop (as the GUI''s Cancel) ends the run at its first call (50 samples) and keeps the samples done (1 if not; in place of the planned G130: a GUI test cannot press Cancel)',0, ...
    ~(R12.N == 50 && numel(R12.w) == 50 && size(R12.X,1) == 50 && all(isfinite(R12.w))),0,sprintf('%d samples kept',R12.N));
% Onkar, Upadhyay, Yadav 2007, Section 7.1 (benchmarks/onkar2007.source.txt)
M9 = libraryMaterial({m.T300}); v9 = {'E1',132.5;'E2',10.8;'G12',5.7;'G13',5.7;'G23',3.4;'nu12',0.24;'Xt',1515;'Xc',1697;'Yt',43.8;'Yc',43.8;'S',86.9};
for k = 1:size(v9,1), M9.(v9{k,1}) = v9{k,2}; end
L9 = makeLaminate(M9,1,[0 90 90 0],0.125); R9 = cltAnalyze(M9,L9,z6,0,H); P9 = ssPlateInput(R9,L9,50,50,12,12); P9.press = [0.07 0 0 50 50];
Res9 = plateSolve(P9); qf = 0.07*plateFailureLoad(Res9,plateRecover(Res9,R9,L9,F,z6),R9,L9,F,z6).lambda;
rows(end+1,:) = rec('DD9a Onkar et al. 2007 Table 1: [0/90/90/0] T300/5208, 50 x 50 mm, b/h = 100, simply supported, Tsai-Wu (F12* = -0.5): first-ply failure pressure at the mean values against the closed form 0.07306 MPa (relative error)',0.07306, ...
    qf,0.02,'their layer-wise SFEM 0.07292');
P9.press(1) = qf; nm9 = {'E1','E2','nu12','G12','G13','G23'}; c9 = [0.04 0.08]; ref9 = [0.1299 0.2599]; g9 = c9;
for j = 1:2
    rv9 = cellfun(@(p) struct('kind','mat','mat',1,'prop',p,'dist','normal','cov',c9(j)),nm9,'UniformOutput',false); rv9 = [rv9{:} struct('kind','load','mat',[],'prop','','dist','normal','cov',c9(j))];
    R9m = plateMonteCarlo(P9,M9,L9,H,F,rv9,600,struct('out',{{'fi'}})); g9(j) = std(R9m.fi)/mean(R9m.fi);
end
rows(end+1,:) = rec('DD9b Onkar et al. 2007 Table 2: moduli and load random (normal, cov 0.04 and 0.08, N = 600) at the mean failure pressure: cov of the largest Tsai-Wu index within 10 % of 0.1299 and 0.2599 (largest relative error; their nu23 is no input here)',0, ...
    max(abs(g9./ref9 - 1)),0.10,sprintf('ours %s',mat2str(round(g9,4))));
% Singh, Yadav, Iyengar 2001, Material-1 (benchmarks/singh2001.source.txt)
M10 = M; v10 = {'E1',257.5;'E2',10.3;'G12',5.15;'G13',5.15;'G23',2.06;'nu12',0.25}; for k = 1:6, M10.(v10{k,1}) = v10{k,2}; end
L10 = makeLaminate(M10,1,[0 90 90 0],0.25); R10 = cltAnalyze(M10,L10,z6,0,H); P10 = ssPlateInput(R10,L10,100,100,16,16);
P10.analysis = 'modal'; P10.nmodes = 1; P10.I = plateInertia(R10,L10,M10); f10 = plateSolve(P10).modal.f(1);
om = 2*pi*f10*100^2/1*sqrt(P10.I(1)/(1*10.3e3));
rows(end+1,:) = rec('DD10a Singh et al. 2001 Table 1(b): [0/90/90/0], Material-1, a/h = 100, simply supported: fundamental omega a^2 sqrt(rho/E22)/h (16 x 16) against 15.17055 (relative error)',15.17055,om,0.01,'their HSDT');
L11 = makeLaminate(M10,1,[0 90 90 0],0.25); P11 = ssPlateInput(R10,L11,10,10,12,12); P11.analysis = 'modal'; P11.nmodes = 1;
rv11 = cellfun(@(p) struct('kind','mat','mat',1,'prop',p,'dist','normal','cov',0.1),{'E1','E2','G12','G13','G23','nu12'},'UniformOutput',false); rv11 = [rv11{:}];
R11 = plateMonteCarlo(P11,M10,L11,H,F,rv11,600,struct('out',{{'freq'}})); g11 = std(R11.freq.^2)/mean(R11.freq.^2);
rows(end+1,:) = rec('DD10b Singh et al. 2001 Fig. 7(a): the same laminate at a/h = 10, all six properties normal with cov 0.1 (N = 600): cov of omega1^2 within 10 % of 0.058 (restated: first written against Fig. 1, 0.052, which is E11 alone; relative error)',0.058,g11,0.10,'Fig. 7(a) read to +-0.002');
ws = struct();
end
