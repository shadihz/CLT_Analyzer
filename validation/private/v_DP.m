function [rows,ws] = v_DP(rows)
% DP. nonlinear in-plane shear together with large deflection (roadmap X43, plan docs/plans/X43.md): the secant ply moduli follow the
%   membrane + von Karman + bending strain of every element at every Newton iteration. References: cltSecant in uniform states
%   (Hahn 1973 eqs. 10, 17), an independent beam-column strip with both nonlinearities (dpStrip, no plate code) and the cltSecant
%   bisection of BI8. Tolerances fixed in the plan before the first run (benchmarks/x43.source.txt).
ML = libraryMaterial('T300/5208 carbon/epoxy'); HI = defaultEnv(); FI4 = defaultFail(4); roI = [100 5];
nlT = struct('on',true,'steps',10,'tol',1e-10,'maxit',30);
LA = makeLaminate(ML,ML.name{1},[45 -45 -45 45],0.25); RA = cltAnalyze(ML,LA,zeros(6,1),0,HI);
aS = 400; bS = 20; pS = 0.03;                                                  % [+-45]s strip, w about 12 h: the law changes w by 7 %
PS = biStrip(RA,LA,aS,bS,40,2,roI,pS); PS.cons = struct('x1',{0,aS,0},'y1',{0,0,0},'x2',{0,aS,0},'y2',{bS,bS,0}, ...
    'dof',{logical([1 0 1 0 0]),logical([1 0 1 0 0]),logical([0 1 0 0 0])},'row',{1,2,3});   % immovable ends, v held at one corner
PS.nlin = nlT; PS.nlin.tol = 1e-8; PG = rmfield(PS,'sec'); SG = plateSolve(PG);   % 1e-10 is below round-off here (linear w would be 4870 mm)
P0 = PS; P0.sec.ro = [0 0]; S0 = plateSolve(P0);
rows(end+1,:) = rec('DP1 law off (K = 0) with P.sec and large deflection = large deflection alone (immovable [+-45]s strip, w about 12 h; max |dU| / max |U|)',0, ...
    max(abs(S0.U - SG.U))/max(abs(SG.U)),1e-12,'roadmap X43');
Nx = 60; P1 = biPlate(RA,LA,200,100,8,4,roI); P1.lines = [1 0 0 -Nx 0 0; 2 0 0 Nx 0 0]; P1.nlin = nlT; S1 = plateSolve(P1);
C1 = cltSecant(ML,LA,[Nx;0;0;0;0;0],HI,roI);
LB = makeLaminate(ML,ML.name{1},[0 90 90 0],0.25); RB = cltAnalyze(ML,LB,zeros(6,1),0,HI); Nxy = 20;
P2 = biPlate(RB,LB,200,100,8,4,roI); P2.lines = [1 0 0 0 -Nxy 0; 2 0 0 0 Nxy 0; 3 0 0 -Nxy 0 0; 4 0 0 Nxy 0 0]; P2.nlin = nlT; S2 = plateSolve(P2);
C2 = cltSecant(ML,LB,[0;0;Nxy;0;0;0],HI,roI);
e2 = [max(abs(S1.secant.ratio - C1.G12ratio(:)'),[],'all'), max(abs(S1.e6c(:,1:3) - C1.eps0(:)'),[],'all')/max(abs(C1.eps0)), ...
      max(abs(S2.secant.ratio - C2.G12ratio(:)'),[],'all'), max(abs(S2.e6c(:,3) - C2.eps0(3)))/abs(C2.eps0(3))];
rows(end+1,:) = rec('DP2 large deflection on, in-plane loads only ([+-45]s under Nx, Hahn 1973 eq. 17; cross-ply under Nxy, eq. 10): w = 0 and the cltSecant ply moduli and strains in every element (max error)',0, ...
    max(e2) + max(abs([S1.w(:); S2.w(:)])),1e-8,'roadmap X43');
SS = plateSolve(PS); nR = 201;
fA = inv(RA.ABD); [wL,NL] = dpStrip(ML,LA,HI,[NaN NaN],aS,pS,nR); wE = stripImmovable(pS,aS,1/fA(4,4),1/fA(1,1));
[wB,NB] = dpStrip(ML,LA,HI,roI,aS,pS,nR);
cw = @(S) mean(abs(S.w(abs(S.X(:) - aS/2) < 1e-9)));
rows(end+1,:) = rec('DP3a the strip reference with the linear law = the exact immovable strip (stripImmovable; relative error)',0,abs(wL/wE - 1),1e-3,'roadmap X43: checks the reference code');
rows(end+1,:) = rec('DP3 immovable [+-45]s strip, large deflection with nonlinear shear: (w_plate both / w_plate geometric) / (w_ref both / w_ref geometric) - 1, and the law changes w by more than 3 %',0, ...
    abs((cw(SS)/cw(SG))/(wB/wL) - 1) + double(abs(wB/wL - 1) < 0.03),5e-3,sprintf('roadmap X43: w both %.4g, geometric %.4g mm (plate); reference %.4g / %.4g',cw(SS),cw(SG),wB,wL));
RcS = plateRecover(SS,RA,LA,FI4,zeros(6,1));
rows(end+1,:) = rec('DP4 same strip: vertical equilibrium |loads + reactions| / |loads| (reactions from the secant internal force)',0,abs(SS.sumReact(3) + SS.sumLoad(3))/abs(SS.sumLoad(3)),1e-6,'roadmap X43');
rows(end+1,:) = rec('DP4b same strip: membrane force Nx from the stress recovery = the reference N (relative error)',NB,mean(RcS.Nx),0.01,sprintf('roadmap X43: geometric-only reference N %.4g',NL));
N8 = 150; P8 = P1; P8.lines = [1 0 0 -N8 0 0; 2 0 0 N8 0 0]; S8 = plateSolve(P8);
ff = plateFailureLoad(S8,plateRecover(S8,RA,LA,FI4,zeros(6,1)),RA,LA,FI4,zeros(6,1)); lo = 0; hi = 1;
for it = 1:60
    md = (lo + hi)/2; Cm = cltSecant(ML,LA,[md*N8;0;0;0;0;0],HI,roI); FIm = failCalc(Cm.sigMm,Cm.sigMh,Cm.epsMm,Cm.epsMh,Cm.mrow,Cm.Me,FI4,4);
    if max(FIm) >= 1, hi = md; else, lo = md; end
end
rows(end+1,:) = rec('DP5 first-ply failure load of the combination from its load history (BI8 plate, large deflection on) = the cltSecant bisection (relative error)',0,abs(ff.lambda/hi - 1),0.01,'roadmap X43: fails if the history drops the secant ratios');
rows(end+1,:) = rec('DP6 Newton iterations per load step on the DP3 strip: at most 3 more than large deflection alone (1, else 0)',1,double(SS.nl.maxIter <= SG.nl.maxIter + 3),0,sprintf('roadmap X43: at most %d iterations (large deflection alone %d); restated: the planned <= 8 of R3 fails without the law here (w_lin = 4870 h)',SS.nl.maxIter,SG.nl.maxIter));
L3 = makeLaminate(ML,ML.name{1},[30 -30 -30 30],0.25); R3 = cltAnalyze(ML,L3,zeros(6,1),0,HI);   % ply shear row with all three terms (not +-45)
PQ = biPlate(R3,L3,200,200,8,8,roI); PQ.press = [0.5 0 0 200 200]; PQ.nlin = nlT; PQ.nlin.tol = 1e-8;
PQ.cons = struct('x1',{0,200,0,0},'y1',{0,0,0,200},'x2',{0,200,200,200},'y2',{200,200,0,200},'dof',{logical([1 1 1 0 0])},'row',{1,2,3,4});
SQ = plateSolve(PQ); SQg = plateSolve(rmfield(PQ,'sec'));
rows(end+1,:) = rec('DP7 square [30/-30]s plate, immovable simply supported edges, p = 0.5 MPa: the combination needs no more Newton iterations in total than large deflection alone (consistent tangent) and the law softens (smallest ratio below 0.8; 1, else 0)',1, ...
    double(sum(SQ.nl.iter) <= sum(SQg.nl.iter) && min(SQ.secant.ratio(:)) < 0.8),0,sprintf('roadmap X43: %d against %d iterations, smallest ratio %.3f; added after the mutation lever (sign mutants of the von Karman tangent terms)',sum(SQ.nl.iter),sum(SQg.nl.iter),min(SQ.secant.ratio(:))));
ws = struct();
end
