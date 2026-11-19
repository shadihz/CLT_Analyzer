function [rows,ws] = v_DR(rows)
% DR. nonlinear in-plane shear (E9, X43) on the general meshes of plateSolveQ (roadmap X44, plan docs/plans/X44.md): 4-node,
%   nine-node and triangle meshes, the exact hole mesh, linear and with large deflection. References: plateSolve on the same
%   rectangle, cltSecant in uniform states (Hahn 1973 eqs. 10, 17), the independent strip dpStrip and the cltSecant bisection of BI8.
%   Tolerances fixed in the plan before the first run (benchmarks/x44.source.txt).
ML = libraryMaterial('T300/5208 carbon/epoxy'); HI = defaultEnv(); FI4 = defaultFail(4); roI = [100 5]; z6 = zeros(6,1);
nlT = struct('on',true,'steps',10,'tol',1e-10,'maxit',30);
LA = makeLaminate(ML,ML.name{1},[45 -45 -45 45],0.25); RA = cltAnalyze(ML,LA,z6,0,HI);
UQ = @(S) [S.u(:) S.v(:) S.w(:) S.bx(:) S.by(:)];
% DR1 rectangle, linear: plateSolveQ on the grid's own nodes = plateSolve (BI11: Nx and Mx, top and bottom plies differ)
Nx = 60; P1 = biPlate(RA,LA,200,100,8,4,roI); P1.lines = [1 0 0 -Nx 0 0; 2 0 0 Nx 0 0];
yI = linspace(0,100,5); wI = [0.5 1 1 1 0.5]*25; P11 = P1;
P11.pts = [zeros(5,1) yI(:) zeros(5,3) -8*wI(:) zeros(5,1); 200*ones(5,1) yI(:) zeros(5,3) 8*wI(:) zeros(5,1)];
SQ1 = plateSolveQ(drPQ(P11,drMesh(200,100,8,4,4,0))); [eU1,eR1] = drCompare(plateSolve(P11),SQ1,UQ);
rows(end+1,:) = rec('DR1 rectangle on 4-node quadrilaterals (the grid nodes), linear with nonlinear shear (BI11 load): plateSolveQ = plateSolve (max relative displacement and ratio difference)',0, ...
    max(eU1,eR1) + double(~SQ1.secant.converged),1e-9,'roadmap X44: both stop at 1e-10 on the ratios; converged flag checked (mutation lever: a sign mutant of the stop test ran 200 passes unseen)');
% DR2 the same with large deflection: the DP7 plate
L3 = makeLaminate(ML,ML.name{1},[30 -30 -30 30],0.25); R3 = cltAnalyze(ML,L3,z6,0,HI);
P7 = biPlate(R3,L3,200,200,8,8,roI); P7.press = [0.5 0 0 200 200]; P7.nlin = nlT; P7.nlin.tol = 1e-8;
P7.cons = struct('x1',{0,200,0,0},'y1',{0,0,0,200},'x2',{0,200,200,200},'y2',{200,200,0,200},'dof',{logical([1 1 1 0 0])},'row',{1,2,3,4});
SG7 = plateSolve(P7); SQ7 = plateSolveQ(drPQ(P7,drMesh(200,200,8,8,4,0))); eU2 = drCompare(SG7,SQ7,UQ);
fG = plateFailureLoad(SG7,plateRecover(SG7,R3,L3,FI4,z6),R3,L3,FI4,z6); fQ = plateFailureLoad(SQ7,plateRecover(SQ7,R3,L3,FI4,z6),R3,L3,FI4,z6);
rows(end+1,:) = rec('DR2 the same with large deflection (DP7 plate, [30/-30]s, immovable simply supported, p = 0.5): plateSolveQ = plateSolve (displacements) and the same first-ply failure load from the history (max relative difference / 100)',0, ...
    max(eU2,abs(fQ.lambda - fG.lambda)/abs(fG.lambda)/100),1e-8,sprintf('roadmap X44: failure load %.6g (grid) / %.6g (quadrilaterals); 1e-6 on the load',fG.lambda,fQ.lambda));
% DR3 / DR4 uniform states on distorted 4-node, nine-node and triangle meshes
C1 = cltSecant(ML,LA,[Nx;0;0;0;0;0],HI,roI);
LB = makeLaminate(ML,ML.name{1},[0 90 90 0],0.25); RB = cltAnalyze(ML,LB,z6,0,HI); Nxy = 20;
P2 = biPlate(RB,LB,200,100,8,4,roI); P2.lines = [1 0 0 0 -Nxy 0; 2 0 0 0 Nxy 0; 3 0 0 -Nxy 0 0; 4 0 0 Nxy 0 0];
C2 = cltSecant(ML,LB,[0;0;Nxy;0;0;0],HI,roI);
e1 = @(S) max(abs(S.secant.ratio - C1.G12ratio(:)'),[],'all') + max(abs(S.secant.e6(:,1:3) - C1.eps0(:)'),[],'all')/max(abs(C1.eps0));
e2 = @(S) max(abs(S.secant.ratio - C2.G12ratio(:)'),[],'all') + max(abs(S.secant.e6(:,3) - C2.eps0(3)))/abs(C2.eps0(3));
ty = [4 9 3 33]; e3 = zeros(2,4); e4 = zeros(2,3);
for k = 1:4
    m = drMesh(200,100,8,4,ty(k),0.2); e3(:,k) = [e1(plateSolveQ(drPQ(P1,m))); e2(plateSolveQ(drPQ(P2,m)))];
    if k == 4, continue; end
    Pn1 = P1; Pn1.nlin = nlT; Pn2 = P2; Pn2.nlin = nlT; S1 = plateSolveQ(drPQ(Pn1,m)); S2 = plateSolveQ(drPQ(Pn2,m));
    e4(:,k) = [e1(S1) + max(abs(S1.w)); e2(S2) + max(abs(S2.w))];
end
rows(end+1,:) = rec('DR3 uniform states ([+-45]s under Nx, Hahn 1973 eq. 17; cross-ply under Nxy, eq. 10) on distorted 4-node, nine-node, MITC3 and MITC3+ meshes: cltSecant ply moduli and strains in every element (max error)',0, ...
    max(e3(:)),1e-8,sprintf('roadmap X44: per type %s',mat2str(max(e3,[],1),3)));
rows(end+1,:) = rec('DR4 the same uniform states with large deflection on 4-node, nine-node and MITC3 meshes: w = 0 and the cltSecant ply moduli and strains (max error)',0, ...
    max(e4(:)),1e-8,sprintf('roadmap X44: per type %s',mat2str(max(e4,[],1),3)));
% DR5 / DR7 the X43 strip on a distorted 4-node mesh and a nine-node mesh against the independent strip dpStrip
aS = 400; bS = 20; pS = 0.03;
PS = biStrip(RA,LA,aS,bS,40,2,roI,pS); PS.cons = struct('x1',{0,aS,0},'y1',{0,0,0},'x2',{0,aS,0},'y2',{bS,bS,0}, ...
    'dof',{logical([1 0 1 0 0]),logical([1 0 1 0 0]),logical([0 1 0 0 0])},'row',{1,2,3});
PS.nlin = nlT; PS.nlin.tol = 1e-8; PG = rmfield(PS,'sec');
[wL,~] = dpStrip(ML,LA,HI,[NaN NaN],aS,pS,201); [wB,~] = dpStrip(ML,LA,HI,roI,aS,pS,201);
cw = @(S) mean(abs(S.w(abs(S.X(:) - aS/2) < 1e-9)));
mS = {drMesh(aS,bS,40,2,4,0.2), drMesh(aS,bS,20,1,9,0)}; e5 = zeros(1,2); it = zeros(2,2);
for k = 1:2
    SSk = plateSolveQ(drPQ(PS,mS{k})); SGk = plateSolveQ(drPQ(PG,mS{k}));
    e5(k) = abs((cw(SSk)/cw(SGk))/(wB/wL) - 1); it(k,:) = [SSk.nl.maxIter SGk.nl.maxIter];
end
rows(end+1,:) = rec('DR5 immovable [+-45]s strip, large deflection with nonlinear shear, on a distorted 4-node and a nine-node mesh: (w_plate both / w_plate geometric) / (w_ref both / w_ref geometric) - 1 (dpStrip), and the law changes w by more than 3 %',0, ...
    max(e5) + double(abs(wB/wL - 1) < 0.03),5e-3,sprintf('roadmap X44: 4-node %.2g, nine-node %.2g',e5(1),e5(2)));
rows(end+1,:) = rec('DR7 Newton iterations per load step on the DR5 strip (4-node): at most 3 more than large deflection alone (1, else 0)',1,double(it(1,1) <= it(1,2) + 3),0, ...
    sprintf('roadmap X44: %d against %d (the X43 DP6 rule)',it(1,1),it(1,2)));
% DR8 first-ply failure load from the history on a distorted 4-node mesh, linear and with large deflection (BI8)
N8 = 150; P8 = P1; P8.lines = [1 0 0 -N8 0 0; 2 0 0 N8 0 0]; m8 = drMesh(200,100,8,4,4,0.2); lo = 0; hi = 1;
for k = 1:60
    md = (lo + hi)/2; Cm = cltSecant(ML,LA,[md*N8;0;0;0;0;0],HI,roI); FIm = failCalc(Cm.sigMm,Cm.sigMh,Cm.epsMm,Cm.epsMh,Cm.mrow,Cm.Me,FI4,4);
    if max(FIm) >= 1, hi = md; else, lo = md; end
end
P8n = P8; P8n.nlin = nlT; e8 = zeros(1,2); S8 = {plateSolveQ(drPQ(P8,m8)), plateSolveQ(drPQ(P8n,m8))};
for k = 1:2, ff = plateFailureLoad(S8{k},plateRecover(S8{k},RA,LA,FI4,z6),RA,LA,FI4,z6); e8(k) = abs(ff.lambda/hi - 1); end
rows(end+1,:) = rec('DR8 first-ply failure load from the load history on a distorted 4-node mesh (BI8 plate), linear and with large deflection = the cltSecant bisection (relative error)',0,max(e8),0.01, ...
    sprintf('roadmap X44: linear %.2g, large deflection %.2g',e8(1),e8(2)));
% DR9 hole plate (exact hole mesh, 4-node and nine-node), linear and large deflection: equilibrium and real softening
PH = biPlate(RA,LA,200,200,8,8,roI); PH.cons = P7.cons; PH.cut = [2 100 100 25 0 0]; PH.map = [8 8 6 1]; e9 = zeros(2,2); r9 = e9;
for k = 1:2
    for j = 1:2
        Ph = PH; Ph.order = 4 + 5*(k == 2); Ph.press = [0.015 0 0 200 200];
        if j == 2, Ph.nlin = nlT; Ph.nlin.tol = 1e-8; Ph.press(1) = 0.1; end
        Sh = plateSolveHole(Ph); e9(k,j) = abs(Sh.sumReact(3) + Sh.sumLoad(3))/abs(Sh.sumLoad(3)); r9(k,j) = min(Sh.secant.ratio(:));
    end
end
rows(end+1,:) = rec('DR9 square plate with a central hole (exact hole mesh, 4-node and nine-node), immovable simply supported, pressure, linear and with large deflection: |loads + reactions| / |loads| and the law acts (smallest ratio below 0.95)',0, ...
    max(e9(:)) + double(max(r9(:)) >= 0.95),1e-6,sprintf('roadmap X44: smallest ratios %s',mat2str(r9,3)));
% DR10 refusals and DR11 frequencies with the initial stiffness
ok = 0; PT = drPQ(P1,drMesh(200,100,8,4,4,0)); PT.analysis = 'transient'; PHt = PH; PHt.analysis = 'transient'; PHt.press = [0.015 0 0 200 200];
P3p = drPQ(P1,drMesh(200,100,8,4,33,0)); P3p.nlin = nlT; cs = {@() plateSolveQ(PT), @() plateSolveHole(PHt), @() plateSolveQ(P3p)};
idR = {'plateSolveQ:secant','plateSolveQ:secant','plateSolveQ:secantPlus'};
for k = 1:3, try, cs{k}(); catch ME, ok = ok + strcmp(ME.identifier,idR{k}); end, end
rows(end+1,:) = rec('DR10 nonlinear shear is refused with transient analysis (plateSolveQ, the hole path) and with large deflection on MITC3+ triangles (refused)',3,ok,0,'roadmap X44');
PHm = PH; PHm.analysis = 'modal'; PHm.I = [1.6e-9*RA.h 0 1.6e-9*RA.h^3/12]; PHm.nmodes = 3;
fS = plateSolveHole(PHm); f0 = plateSolveHole(rmfield(PHm,'sec'));
rows(end+1,:) = rec('DR11 natural frequencies on the hole mesh with nonlinear shear on = without it (initial stiffness, as plateSolve; 1 = equal)',1,double(isequal(fS.modal.f,f0.modal.f)),0,'roadmap X44');
ws = struct();
end
