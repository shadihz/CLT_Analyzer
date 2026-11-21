function [rows,ws] = v_DT(rows)
% DT. large deflection with constraints on inclined edges (roadmap X80, plan docs/plans/X80.md): the edge-frame path of the
%   large-deflection solve, checked by frame invariance (rotated plate = unrotated plate), the small-load limit and equilibrium. The
%   planned rows on Hu, Yang, Lin 2006 (DT6, DT7) were dropped after the first run (user decision; ROADMAP X84, benchmarks/x80.source.txt).
%   Tolerances fixed in the plan before the first run.
ML = libraryMaterial('T300/5208 carbon/epoxy'); HI = defaultEnv(); z6 = zeros(6,1); ph = 30; Rm = [cosd(ph) -sind(ph); sind(ph) cosd(ph)];
nlT = struct('on',true,'steps',10,'tol',1e-10,'maxit',30); C0 = [0 0; 120 0; 120 80; 0 80];
P0 = dtRect(ML,HI,C0,0,[]); Pr = dtRect(ML,HI,C0*Rm',ph,[]);
for k = 1:2, Q = {P0,Pr}; Q{k}.press = [0.1 -200 -200 400 400]; Q{k}.nlin = nlT; if k == 1, A0 = Q{k}; else, Ar = Q{k}; end, end
S0 = plateSolveSkew(A0); Sr = plateSolveSkew(Ar); B0 = A0; Br = Ar; Ps = dtRect(ML,HI,C0,0,[100 5]); B0.sec = Ps.sec; Ps = dtRect(ML,HI,C0*Rm',ph,[100 5]); Br.sec = Ps.sec;
S0s = plateSolveSkew(B0); Srs = plateSolveSkew(Br);
I0 = dtRect(ML,HI,C0,0,[],true); Ir = dtRect(ML,HI,C0*Rm',ph,[],true); Ik = I0; Ik.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0]; Ik.analysis = 'buckle'; Ik.nmodes = 1;
Nc = plateSolveSkew(Ik).buck.lambda(1); q = 1.5*Nc*Rm*[1;0];
I0.lines = [1 0 0 1.5*Nc 0 0; 2 0 0 -1.5*Nc 0 0]; Ir.lines = [1 0 0 q' 0; 2 0 0 -q' 0]; I0.nlin = nlT; I0.nlin.tol = 1e-8; I0.nlin.imp = 0.01; Ir.nlin = I0.nlin;
Si0 = plateSolveSkew(I0); Sir = plateSolveSkew(Ir);
dw = @(a,b) max(abs(a.w(:) - b.w(:)))/max(abs(a.w(:)));
e1 = [dw(S0,Sr), dw(S0s,Srs), dw(Si0,Sir), max(abs(S0s.secant.ratio - Srs.secant.ratio),[],'all')];   % the ratios come from the history of the frame strains (nlFrame)
e1 = [e1, norm(Sr.nl.Uhist{end} - Sr.U)/norm(Sr.U)];             % stored history in global axes (frameBack; added after the mutation lever)
rows(end+1,:) = rec('DT1 frame invariance: a [0/90/45/-45]s plate rotated by 30 deg in its plane (all edges inclined, hard simple supports, layup turned with it) = the unrotated plate under pressure with large deflection, also with nonlinear shear (w and the secant ratios of the history; last stored step = final displacements), and postbuckled under edge compression with an imperfection (max relative w difference)',0, ...
    max(e1),1e-8,sprintf('roadmap X80: %s; max |w| %.2f / %.2f / %.2f mm',mat2str(e1,2),max(abs(S0.w)),max(abs(S0s.w)),max(abs(Si0.w))));
LB = makeLaminate(ML,ML.name{1},[0 90 90 0],0.25); RB = cltAnalyze(ML,LB,z6,0,HI); X60 = [0 0; 100 0; 150 100*sind(60); 50 100*sind(60)];
P2 = biPlate(RB,LB,150,100*sind(60),10,10,[]); P2.corners = X60; P2.map = [10 10]; t = [cosd(60) sind(60)]; hs = logical([0 0 1 1 0]); ws_ = logical([0 0 1 0 0]);
P2.cons = struct('x1',{0,100,0,50,0,100},'y1',{0,0,0,X60(4,2),0,0},'x2',{50,150,100,150,0,100},'y2',{X60(4,2),X60(3,2),0,X60(3,2),0,0}, ...
    'dof',{hs,hs,ws_,ws_,logical([1 1 0 0 0]),logical([0 1 0 0 0])},'row',{1,2,3,4,5,6},'tang',{t,t,[],[],[],[]});
P2.press = [1 -10 -10 200 200]; SL = plateSolveSkew(P2); P2.press(1) = 1e-4/max(abs(SL.w)); SL = plateSolveSkew(P2); P2n = P2; P2n.nlin = nlT; SN = plateSolveSkew(P2n);
rows(end+1,:) = rec('DT2 skew plate (60 deg) with hard simple supports on its inclined edges at a load giving w = 1e-4 h: large deflection = the linear solution (max relative difference)',0, ...
    max(abs(SN.w - SL.w))/max(abs(SL.w)),1e-6,'roadmap X80');
rows(end+1,:) = rec('DT3 equilibrium of the rotated plate of DT1 under pressure (large deflection): |sum of reactions + loads| / vertical load in x, y and z',0, ...
    max(abs(Sr.sumReact + Sr.sumLoad))/abs(Sr.sumLoad(3)),1e-6,'roadmap X80: reactions from the frame internal force');
ok = 0; b1 = P2n; b1.analysis = 'transient'; b2 = P2n; b2.NM = [1;0;0;0;0;0]; idR = {'plateSolveQ:nlInclined','plateSolveQ:nlThermal'}; bb = {b1,b2};
for k = 1:2, try, plateSolveSkew(bb{k}); catch ME, ok = ok + strcmp(ME.identifier,idR{k}); end, end
rows(end+1,:) = rec('DT5 still refused: the large-deflection transient with inclined constraints, and hygrothermal loads with large deflection (refused)',2,ok,0,'roadmap X80');
ws = struct();
end
