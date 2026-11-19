function [rows,ws] = v_BI(rows)
% BI. nonlinear in-plane shear in the plate solver (roadmap E9): every element takes the secant ply shear moduli of its own strains.
% Closed forms of Hahn 1973 (J. Compos. Mater. 7, 257, eqs. 9-18: +-45 under sigma_x and cross-ply under tau_xy follow the lamina
% shear law exactly), cltSecant in uniform states, and an independently integrated simply supported strip (benchmarks/plateshear.source.txt)
ML = libraryMaterial('T300/5208 carbon/epoxy'); HI = defaultEnv(); FI4 = defaultFail(4); roI = [100 5]; GI = ML.G12*1e3;
gLaw = @(tau) tau/GI + (tau/roI(1)).^roI(2);                         % lamina law gamma(tau)
LA = makeLaminate(ML,ML.name{1},[45 -45 -45 45],0.25); RA = cltAnalyze(ML,LA,zeros(6,1),0,HI); hA = RA.h;
Nx = 60; P1 = biPlate(RA,LA,200,100,8,4,roI); P1.lines = [1 0 0 -Nx 0 0; 2 0 0 Nx 0 0]; S1 = plateSolve(P1);
C1 = cltSecant(ML,LA,[Nx;0;0;0;0;0],HI,roI); e1 = S1.secant.e6;
eI1 = max([max(abs(S1.secant.ratio - C1.G12ratio(:)'),[],'all'), max(abs(e1(:,1) - e1(:,2))/gLaw(Nx/hA/2) - 1), max(abs(e1(:,1:3) - C1.eps0(:)'),[],'all')/max(abs(C1.eps0))]);
rows(end+1,:) = rec('BI1 [+-45]s plate under Nx (ASTM D3518 as a plate): every element has the cltSecant ply moduli and strains, and ex - ey = gamma12(tau = sigma_x/2) of the lamina law (Hahn 1973 eq. 17; max relative error)',0,eI1,1e-8,'roadmap E9');
LB = makeLaminate(ML,ML.name{1},[0 90 90 0],0.25); RB = cltAnalyze(ML,LB,zeros(6,1),0,HI); Nxy = 20;
P2 = biPlate(RB,LB,200,100,8,4,roI); P2.lines = [1 0 0 0 -Nxy 0; 2 0 0 0 Nxy 0; 3 0 0 -Nxy 0 0; 4 0 0 Nxy 0 0]; S2 = plateSolve(P2);
C2 = cltSecant(ML,LB,[0;0;Nxy;0;0;0],HI,roI);
eI2 = max([max(abs(S2.secant.ratio - C2.G12ratio(:)'),[],'all'), max(abs(abs(S2.secant.e6(:,3))/gLaw(Nxy/RB.h) - 1))]);
rows(end+1,:) = rec('BI2 cross-ply plate under Nxy: cltSecant ply moduli in every element and gamma_xy = gamma12(tau = Nxy/h) of the lamina law (Hahn 1973 eq. 10; max relative error)',0,eI2,1e-8,'roadmap E9');
Mx = 8; P3 = biPlate(RA,LA,200,100,8,4,roI); yI = linspace(0,100,5); wI = [0.5 1 1 1 0.5]*25;
P3.pts = [zeros(5,1) yI(:) zeros(5,3) -Mx*wI(:) zeros(5,1); 200*ones(5,1) yI(:) zeros(5,3) Mx*wI(:) zeros(5,1)]; S3 = plateSolve(P3);
C3 = cltSecant(ML,LA,[0;0;0;Mx;0;0],HI,roI);
eI3 = max(abs(S3.secant.ratio - C3.G12ratio(:)'),[],'all') + double(min(S3.secant.ratio,[],'all') > 0.999);
rows(end+1,:) = rec('BI3 [+-45]s plate under a uniform edge moment Mx (free edges): the cltSecant ply moduli of the bending state in every element, with real softening (max error)',0,eI3,1e-8,'roadmap E9');
P4 = P1; P4.sec.ro = [0 0]; S4 = plateSolve(P4); S4l = plateSolve(rmfield(P1,'sec'));
ML2 = libraryMaterial({ML.name{1},getfield(matNames(),'Egl')}); L2 = makeLaminate(ML2,ML2.name([1 2 2 1]),[45 -45 -45 45],0.25); %#ok<GFLD>
R2 = cltAnalyze(ML2,L2,zeros(6,1),0,HI); P5 = biPlate(R2,L2,200,100,8,4,[roI; NaN NaN]); P5.lines = P1.lines; S5 = plateSolve(P5);
eI4 = max(abs(S4.w(:) - S4l.w(:)))/max(abs(S4l.w(:)) + eps) + max(abs(S4.u(:) - S4l.u(:)))/max(abs(S4l.u(:))) + max(abs(S5.secant.ratio(:,[2 3]) - 1),[],'all') + double(all(S5.secant.ratio(:,1) == 1));
rows(end+1,:) = rec('BI4 K = 0 everywhere gives the linear plate; in a mixed laminate the plies without a law stay linear while the others soften (error)',0,eI4,1e-12,'roadmap E9');
LS = makeLaminate(ML,ML.name{1},[45 -45 0 90 90 0 -45 45],0.125); RS = cltAnalyze(ML,LS,zeros(6,1),0,HI); aS = 400; bS = 20; pS = 1e-3;
PS = biStrip(RS,LS,aS,bS,40,2,roI,pS); SS = plateSolve(PS); xS = linspace(0,aS,2001); MS = pS*xS.*(aS - xS)/2; kS = zeros(size(xS));
k0 = kS; for j = 2:numel(xS)-1, Cj = cltSecant(ML,LS,[0;0;0;MS(j);0;0],HI,roI); kS(j) = Cj.kapm(1); C0 = cltAnalyze(ML,LS,[0;0;0;MS(j);0;0],0,HI); k0(j) = C0.kapm(1); end
wS = -cumtrapz(xS,cumtrapz(xS,kS)); wS = wS - xS/aS*wS(end); wRef = wS(1001); w0 = -cumtrapz(xS,cumtrapz(xS,k0)); w0 = w0 - xS/aS*w0(end); wRef0 = w0(1001);              % w'' = -kappa_x, w(0) = w(a) = 0
wPl = mean(SS.w(abs(SS.X(:) - aS/2) < 1e-9)); SL = plateSolve(rmfield(PS,'sec')); wLin = mean(SL.w(abs(SL.X(:) - aS/2) < 1e-9));
rows(end+1,:) = rec('BI5 simply supported strip under pressure: the nonlinear / linear centre deflection ratio of the plate = that of the cltSecant / cltAnalyze curvatures of M(x) = p x (a - x)/2 integrated twice (independent; the nonlinear shear changes w by more than 5 %; relative error)',0, ...
    abs((wPl/wLin)/(wRef/wRef0) - 1) + double(abs(wPl/wLin - 1) < 0.05),1e-3,'roadmap E9: the strip reference itself differs from the linear plate by -0.96 % (finite width, bend-twist coupling), with or without nonlinear shear; the planned 1 % absolute check was replaced by this ratio, 0.03 % at p = 1e-3');
wC = zeros(1,3); for q = 1:3, Sq = plateSolve(biStrip(RS,LS,aS,bS,10*2^q,2,roI,pS)); wC(q) = mean(Sq.w(abs(Sq.X(:) - aS/2) < 1e-9)); end
rows(end+1,:) = rec('BI6 strip: the centre deflection converges with the mesh (20, 40, 80 elements: changes shrink) and the reactions balance the load (relative error)',0, ...
    abs(SS.sumReact(3) + SS.sumLoad(3))/abs(SS.sumLoad(3)) + double(abs(wC(3) - wC(2)) >= abs(wC(2) - wC(1))),1e-6,'roadmap E9');
Rc1 = plateRecover(S1,RA,LA,FI4,zeros(6,1)); Rc3 = plateRecover(S3,RA,LA,FI4,zeros(6,1));
sg = @(Rc) [Rc.sg1 Rc.sg2 Rc.st12]; sr = @(C,E) repmat([C.sigM(:,1)' C.sigM(:,2)' C.sigM(:,3)'],E,1);
eI7 = max(max(abs(sg(Rc1) - sr(C1,size(Rc1.sg1,1))),[],'all')/max(abs(C1.sigM(:))), max(abs(sg(Rc3) - sr(C3,size(Rc3.sg1,1))),[],'all')/max(abs(C3.sigM(:))));
rows(end+1,:) = rec('BI7 plate ply stresses use the secant moduli: equal to the cltSecant ply stresses in BI1 and BI3 (every element, both surfaces; max relative error)',0,eI7,1e-8,'roadmap E9');
N8 = 150; P8 = P1; P8.lines = [1 0 0 -N8 0 0; 2 0 0 N8 0 0]; S8 = plateSolve(P8); ffI = plateFailureLoad(S8,plateRecover(S8,RA,LA,FI4,zeros(6,1)),RA,LA,FI4,zeros(6,1)); lo = 0; hi = 1;   % fails below the full load
for it = 1:60
    md = (lo + hi)/2; Cm = cltSecant(ML,LA,[md*N8;0;0;0;0;0],HI,roI); FIm = failCalc(Cm.sigMm,Cm.sigMh,Cm.epsMm,Cm.epsMh,Cm.mrow,Cm.Me,FI4,4);
    if max(FIm) >= 1, hi = md; else, lo = md; end
end
rows(end+1,:) = rec('BI8 first-ply failure load of the nonlinear plate from its load history = the load factor where cltSecant reaches FI = 1 (bisection; relative error)',0,abs(ffI.lambda/hi - 1),0.01,'roadmap E9');
bad = {P1,P1,P1}; bad{1}.nlin = struct('on',true); bad{1}.analysis = 'transient'; bad{2}.theory = 'rzt'; bad{3}.analysis = 'transient'; okR = 0;
N10 = 15*N8; P10 = P1; P10.lines = [1 0 0 -N10 0 0; 2 0 0 N10 0 0]; S10 = plateSolve(P10); ff10 = plateFailureLoad(S10,plateRecover(S10,RA,LA,FI4,zeros(6,1)),RA,LA,FI4,zeros(6,1));
rows(end+1,:) = rec('BI10 a plate that fails already at the first load step: the failure load is extrapolated below it (marked not exact) and lies within 5 % of the cltSecant bisection (tolerance fixed before the run; relative error)',0, ...
    abs(ff10.lambda*N10/(hi*N8) - 1) + double(ff10.exact),0.05,'roadmap E9: the extrapolation branch of historyCrossing');
P11 = P1; P11.pts = P3.pts; S11 = plateSolve(P11); C11 = cltSecant(ML,LA,[Nx;0;0;Mx;0;0],HI,roI);   % membrane + bending: top and bottom plies differ
rows(end+1,:) = rec('BI11 [+-45]s plate under Nx and Mx together: the cltSecant ply moduli in every element, top and bottom plies different (max error)',0, ...
    max(abs(S11.secant.ratio - C11.G12ratio(:)'),[],'all') + double(abs(C11.G12ratio(1) - C11.G12ratio(4)) < 1e-3),1e-8,'roadmap E9: mutation of the mid-ply z sign survived the symmetric cases');
P12 = P10; P12.sec.steps = 1; S12 = plateSolve(P12); ff12 = plateFailureLoad(S12,plateRecover(S12,RA,LA,FI4,zeros(6,1)),RA,LA,FI4,zeros(6,1));
rows(end+1,:) = rec('BI12 a one-step load history that has failed: the failure load is the full-load estimate 1 / FI (marked not exact; error)',0, ...
    abs(ff12.lambda*ff12.FIfull - 1) + double(ff12.exact),1e-12,'roadmap E9: the fallback branch of historyCrossing');
for q = 1:3, try, plateSolve(bad{q}); catch ME, okR = okR + strcmp(ME.identifier,'plateSolve:secant'); end, end
try, plateSolveQ(struct('mesh',plateSkewMesh([0 0; 100 0; 100 50; 0 50],linspace(0,1,5),linspace(0,1,3)),'ABD',RA.ABD,'As',P1.As,'cons',P1.cons,'sec',P1.sec,'analysis','transient')); catch ME, okR = okR + strcmp(ME.identifier,'plateSolveQ:secant'); end
mP = plateTriMesh([0 0; 200 0; 200 100; 0 100],{},50); mP.plus = true;   % X44: MITC3+ with large deflection
try, plateSolveQ(struct('mesh',mP,'ABD',RA.ABD,'As',P1.As,'cons',P1.cons,'sec',P1.sec,'nlin',struct('on',true))); catch ME, okR = okR + strcmp(ME.identifier,'plateSolveQ:secantPlus'); end
rows(end+1,:) = rec('BI9 nonlinear shear is refused with the large-deflection transient, the zigzag theory, transient analysis (grid and general meshes) and large deflection on MITC3+ triangles (refused)',5,okR,0,'roadmap E9; X43: large deflection itself is no longer refused (group DP); X44: the general meshes take it (group DR)');
ws = struct();
end
