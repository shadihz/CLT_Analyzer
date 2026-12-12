function [rows,ws] = v_EC(rows)
% EC. large-deflection transient with constraints on inclined edges (roadmap X87) and the split of in-plane reactions at corner nodes
%   of inclined edges (roadmap X88), plan docs/plans/X87_X88.md: frame invariance, the quasi-static limit, statics of rollers.
%   Tolerances fixed in the plan before the first run.
ML = libraryMaterial('T300/5208 carbon/epoxy'); HI = defaultEnv(); ph = 30; Rm = [cosd(ph) -sind(ph); sind(ph) cosd(ph)]; C0 = [0 0; 120 0; 120 80; 0 80];
rb = @(R) [R(:,1:2)*Rm, R(:,3), R(:,4:5)*Rm];                    % per-row reactions of the rotated plate back to the unrotated axes
rel = @(a,b) max(abs(a(:) - b(:)))/max(abs(b(:)));
nlT = struct('on',true,'steps',10,'tol',1e-10,'maxit',30);
% EC1: the plate of DT1 (unrotated and rotated by 30 deg, hard simple supports on all edges), step pressure, large deflection
Q = {dtRect(ML,HI,C0,0,[]), dtRect(ML,HI,C0*Rm',ph,[])}; pr = {[60 40], [60 40]*Rm'};
for k = 1:2, Q{k}.press = [0.1 -200 -200 400 400]; Q{k}.I = 1.6e-9*[1 0 1/12]; Q{k}.analysis = 'transient'; Q{k}.trans = struct('hist','step','td',0,'T',0,'dt',0,'zeta',0,'probe',pr{k}); end
T1 = plateSolveSkew(Q{1}).trans.T1; S = cell(1,2);
for k = 1:2, Q{k}.trans.T = 2*T1; Q{k}.trans.dt = T1/40; Q{k}.nlin = nlT; S{k} = plateSolveSkew(Q{k}); end   % refused before X87 (plateSolveQ:nlInclined)
W = @(R) cell2mat(cellfun(@(u) u(3:5:end),R.trans.Uhist,'UniformOutput',false));
e1 = [rel(S{2}.trans.wp,S{1}.trans.wp), rel(W(S{2}),W(S{1})), rel(rb(S{2}.react),S{1}.react)]; nt = sprintf('%s; peak w %.2f mm',mat2str(e1,2),max(abs(S{1}.trans.wp)));
rows(end+1,:) = rec('EC1 frame invariance of the large-deflection transient: the plate of DT1 rotated by 30 deg (all edges inclined, hard simple supports) = the unrotated plate under a step pressure (probe w history, saved w states, per-row reactions at the peak; max relative difference)',0, ...
    max(e1),1e-8,['roadmap X87: ' nt]);
% EC2 / EC3: the 60 deg skew plate of DT2 (hard simple supports on the inclined edges), slow pressure ramp = static large deflection
LB = makeLaminate(ML,ML.name{1},[0 90 90 0],0.25); RB = cltAnalyze(ML,LB,zeros(6,1),0,HI); X60 = [0 0; 100 0; 150 100*sind(60); 50 100*sind(60)];
P2 = biPlate(RB,LB,150,100*sind(60),10,10,[]); P2.corners = X60; P2.map = [10 10]; t = [cosd(60) sind(60)]; hs = logical([0 0 1 1 0]); ws_ = logical([0 0 1 0 0]);
P2.cons = struct('x1',{0,100,0,50,0,100},'y1',{0,0,0,X60(4,2),0,0},'x2',{50,150,100,150,0,100},'y2',{X60(4,2),X60(3,2),0,X60(3,2),0,0}, ...
    'dof',{hs,hs,ws_,ws_,logical([1 1 0 0 0]),logical([0 1 0 0 0])},'row',{1,2,3,4,5,6},'tang',{t,t,[],[],[],[]});
P2.press = [1 -10 -10 200 200]; P2.press(1) = 1.5/max(abs(plateSolveSkew(P2).w)); P2.nlin = nlT; SN = plateSolveSkew(P2);   % linear w = 1.5 h
P2.I = 1.6e-9*[1 0 1/12]; P2.analysis = 'transient'; P2.trans = struct('hist','step','td',0,'T',0,'dt',0,'zeta',0,'probe',[75 43]);
P2l = rmfield(P2,'nlin'); T1 = plateSolveSkew(P2l).trans.T1;
P2.trans = struct('hist','ramp','td',10*T1,'T',20*T1,'dt',T1/20,'zeta',0.05,'probe',[75 43]); ST = plateSolveSkew(P2);
wE = ST.trans.Uhist{end}(3:5:end); e2 = max(abs(wE - SN.w))/max(abs(SN.w));
e3 = [max(abs(ST.sumReact + ST.sumLoad))/abs(ST.sumLoad(3))/1e-2, rel(ST.react,SN.react)/1e-2]; nt = sprintf('final w %.4f, static %.4f mm; equilibrium %.2e, reactions %.2e',max(abs(wE)),max(abs(SN.w)),e3*1e-2);
rows(end+1,:) = rec('EC2 slow loading = static: the 60 deg skew plate of DT2 (hard simple supports on its inclined edges), pressure ramp over 10 T1 held 10 T1, 5 % damping: final w of the large-deflection transient = the static large-deflection w (max relative difference)',0, ...
    e2,0.005,['roadmap X87: ' nt]);
rows(end+1,:) = rec('EC3 reactions of the large-deflection transient in the edge frames (EC2 at the peak): |sum of reactions + loads| / vertical load (tolerance 1e-2) and per-row reactions against the static ones (1 %); the larger of the two ratios to their tolerance',0, ...
    max(e3),1,['roadmap X87: ' nt]);
z6 = zeros(6,1); FI = defaultFail(4); ff = plateFailureLoad(ST,plateRecover(ST,RB,LB,FI,z6),RB,LB,FI,z6); SL = plateSolveSkew(P2l);
rows(end+1,:) = rec('EC6 the first-ply failure load of the large-deflection transient of EC2 runs and uses the strength ratio at the peak, as on the grid (1 if not: the transient result once carried an empty load history Res.nl that stopped plateFailureLoad and the GUI)',0, ...
    double(isfield(ST,'nl') || ~strcmp(ff.method,'strength ratio') || ~(ff.lambda > 0) || isfield(SL,'nl')),0,sprintf('roadmap X87: failure load factor %.3g',ff.lambda));
% EC4: rollers on two adjacent edges, tension on the other two (linear), unrotated and rotated: statics gives each roller row exactly
N1 = 2; N2 = 3; e4 = zeros(1,2);
for k = 1:2
    phk = (k - 1)*ph; Rk = [cosd(phk) -sind(phk); sind(phk) cosd(phk)]; P = dtRect(ML,HI,C0*Rk',phk,[]); n1 = Rk*[1;0]; n2 = Rk*[0;1];
    P.cons = P.cons([1 4]); P.cons(1).dof = logical([0 1 1 1 1]); P.cons(2).dof = logical([0 1 1 1 1]);   % bottom (holds n2) and left (holds n1)
    P.lines = [2 0 0 N1*n1' 0; 4 0 0 N2*n2' 0]; R = plateSolveSkew(P);
    ex = [-N2*120*n2'; -N1*80*n1']; i0 = hypot(R.X,R.Y) < 1e-9;  % the corner node is held in both directions (mutation lever)
    e4(k) = max(abs(R.react(:,1:2) - ex),[],'all')/(N1*80) + hypot(R.u(i0),R.v(i0))/max(hypot(R.u,R.v));
end
rows(end+1,:) = rec('EC4 corner split, statics of rollers: a 120 x 80 plate on rollers along two adjacent edges (each holds its normal only) under edge tension N1, N2 on the other two, unrotated and rotated by 30 deg: each roller row carries -N1 b n1 and -N2 a n2, the shared corner node held in both directions (max relative difference)',0, ...
    max(e4),1e-10,sprintf('roadmap X88: unrotated %.1e, rotated %.1e',e4));
% EC5: per-row reactions of DT1 (large deflection, pressure) rotated back = the unrotated ones
A = {dtRect(ML,HI,C0,0,[]), dtRect(ML,HI,C0*Rm',ph,[])};
for k = 1:2, A{k}.press = [0.1 -200 -200 400 400]; A{k}.nlin = nlT; end
e5 = rel(rb(plateSolveSkew(A{2}).react),plateSolveSkew(A{1}).react);
rows(end+1,:) = rec('EC5 corner split, invariance: per-row reactions (forces and moments) of the rotated plate of DT1 under pressure with large deflection, rotated back = those of the unrotated plate (max relative difference)',0, ...
    e5,1e-8,'roadmap X88: before X88 up to 0.7 % (the corner nodes in global axes)');
% EC7: the corner rule when one row holds both directions: a clamped left edge (first row) and a roller bottom edge, rotated by 30 deg,
% tension N1 on the right edge: the roller carries no force along n1 (its corner node goes to the clamped row), the clamped row -N1 b n1
P = dtRect(ML,HI,C0*Rm',ph,[]); n1 = Rm*[1;0]; P.cons = P.cons([4 1]); P.cons(1).dof = true(1,5); P.cons(2).dof = logical([0 1 1 1 1]);
P.lines = [2 0 0 N1*n1' 0]; R = plateSolveSkew(P); e7 = (abs(R.react(2,1:2)*n1) + abs(R.react(1,1:2)*n1 + N1*80))/(N1*80);
rows(end+1,:) = rec('EC7 corner rule when one row holds both directions: rotated plate with a clamped edge (first row) and a roller edge meeting at a corner, tension on the opposite edge: the roller row carries no force along the tension, the clamped row -N1 b n1 (relative difference)',0, ...
    e7,1e-10,'roadmap X88: the node goes to the first row in table order (mutation lever)');
ws = struct();
end
