function [rows,ws] = v_DM(rows)
% DM. ply stresses at the Gauss points and nodes of the nine-node element (roadmap X77 stage A, docs/plans/X77.md): plateQ9Strain at any
%   natural point, plateFailurePoints. Kam et al. 1996 Tables 6-9 on Kam's own idealisation (6 x 6 nine-node; ROADMAP X76), Reddy and
%   Reddy 1992 Table 4. Sources: benchmarks/x77.source.txt. Tolerances fixed in the plan before the first run. Restated after the first
%   run (user decision 2026-11-19, traceability.csv): Kam's loads at the 2 x 2 Gauss points only (with the nodes 35-40 % low); Tsai-Wu
%   columns of DM6 and DM8 moved to stage B (Kam and Reddy add the transverse shear terms); DM2 / DM3 (Reddy and Pandey 1987, not
%   consistent with Reddy and Reddy 1992) and DM7 (nonlinear / linear ratio, 1.6-5 % off with a 3 % limit) dropped (ROADMAP X77).
z6 = zeros(6,1); H = defaultEnv(); H.on = false; g = 1/sqrt(3); gp = [-g -g; g -g; g g; -g g];
pt = [gp; -1 -1; 1 -1; 1 1; -1 1; 0 -1; 1 0; 0 1; -1 0; 0 0];
% DM1 linear fields (u, v, beta_x, beta_y linear, w linear) on a distorted nine-node element: strains exact at all 13 points
xy = [0 0; 10 1; 11 9; -1 8; 5 0.5; 10.5 5; 5 8.5; -0.5 4; 5 4.5]; m1 = struct('X',xy,'elems',1:9); c = [1e-3 -2e-3 3e-3 0.02 -0.01 0.015];
x = xy(:,1); y = xy(:,2); wx = 0.04; wy = -0.03;
U = [c(1)*x + c(3)/2*y, c(2)*y + c(3)/2*x, wx*x + wy*y, c(4)*x + c(6)/2*y, c(5)*y + c(6)/2*x]; ue = reshape(U',45,1);
ex = c'; ev = ex + [0.5*wx^2; 0.5*wy^2; wx*wy; 0; 0; 0]; e1 = 0;
for p = 1:13, e1 = max([e1, max(abs(plateQ9Strain(m1,1,ue,pt(p,1),pt(p,2)) - ex)), max(abs(plateQ9Strain(m1,1,ue,pt(p,1),pt(p,2),true) - ev))]); end
rows(end+1,:) = rec('DM1 plateQ9Strain at the 2 x 2 Gauss points, the nine nodes and the centre of a distorted nine-node element: linear membrane, rotation and w fields give the exact strains and curvatures, with and without the von Karman term (largest difference)', ...
    0,e1,1e-12,'isoparametric completeness');
% DM4-DM6 Kam Tables 6-9 on Kam's idealisation: 6 x 6 nine-node full plate, partially clamped, centre point load, 2 x 2 Gauss points
K = dkKam(); gl = zeros(4,4); gn = gl; nl = struct('on',true,'steps',25,'tol',1e-6,'maxit',30); e4 = 0;
for k = 1:4
    th = [K.lk{k} fliplr(K.lk{k})]; L = makeLaminate(K.M,1,th,100/K.ah(k)/numel(th)); R = cltAnalyze(K.M,L,z6,0,H); Q = 2.5*K.meas(k);
    P = ssPlateInput(R,L,100,100,6,6,'Clamped'); P.pts = [50 50 0 0 Q 0 0]; P.corners = [0 0; 100 0; 100 100; 0 100]; P.map = [6 6]; P.order = 9;
    Rl = plateSolveSkew(P); Pn = P; Pn.nlin = nl; Rn = plateSolveSkew(Pn);
    for c = 1:4, F = defaultFail(c); gl(k,c) = Q*plateFailurePoints(Rl,R,L,F,z6,gp).lambda; gn(k,c) = Q*plateFailurePoints(Rn,R,L,F,z6,gp).lambda; end
    if k == 1   % DM4: the element centre alone reproduces plateFailureLoad (linear and large deflection)
        F = defaultFail(4); e4 = max(abs([plateFailurePoints(Rl,R,L,F,z6,[0 0]).lambda/djFl(Rl,R,L,F), plateFailurePoints(Rn,R,L,F,z6,[0 0]).lambda/djFl(Rn,R,L,F)] - 1));
    end
end
rows(end+1,:) = rec('DM4 plateFailurePoints at the element centres only equals plateFailureLoad on a nine-node mesh, linear and large deflection (largest relative difference)',0,e4,1e-9,'Kam [0_2/90_2]s, Tsai-Wu');
rows(end+1,:) = rec('DM5 Kam et al. 1996 Tables 6-9 on Kam''s idealisation (6 x 6 nine-node, point load, 2 x 2 Gauss points): linear first-ply failure loads (maximum stress, maximum strain, Tsai-Hill, Tsai-Wu) within 5 % (largest relative difference)', ...
    0,max(abs(gl(:)./K.kL(:) - 1)),0.05,sprintf('ours %s N',mat2str(round(gl,1))));
rows(end+1,:) = rec('DM6 the same, nonlinear (large deflection) first-ply failure loads, maximum stress, maximum strain, Tsai-Hill within 5 % (largest relative difference; X76 DK3 re-tried; Tsai-Wu in stage B)', ...
    0,max(max(abs(gn(:,1:3)./K.kN(:,1:3) - 1))),0.05,sprintf('ours %s N; ratios nonlinear / linear ours %s, Kam %s (not checked)',mat2str(round(gn,1)),mat2str(round(gn(:,1)'./gl(:,1)',3)),mat2str(round(K.kN(:,1)'./K.kL(:,1)',3))));
% DM8 Reddy and Reddy 1992 Table 4 (SS1, uniform load, 9 x 5 nine-node, Gauss points): laminates B and C, maximum stress (i), maximum strain (i), Tsai-Hill
lay = {[45 -45 90 0 45 90 -45 0],[45 -45 0 90 45 0 -45 90]};
rl = [2352.5 2083.7 2212.8 2245.2; 2088.8 1918.9 1966.1 2067.7]; rn = [9897.6 9885.4 9883.7 10047.3; 9045.5 9664.4 9092.7 9261.9]; fl = rl; fn = rn;
for k = 1:2, [fl(k,:),fn(k,:)] = dmRR(lay{k},1:4,1.3*max(rn(k,:))); end
rows(end+1,:) = rec('DM8 Reddy and Reddy 1992 Table 4 (229 x 127 mm, immovable simple support, uniform load, their 9 x 5 nine-node mesh, Gauss points): linear and nonlinear first-ply failure loads FLD of laminates B and C, maximum stress (i), maximum strain (i), Tsai-Hill, within 5 % (largest relative difference; Tsai-Wu in stage B)', ...
    0,max(abs([reshape(fl(:,1:3),[],1); reshape(fn(:,1:3),[],1)]./[reshape(rl(:,1:3),[],1); reshape(rn(:,1:3),[],1)] - 1)),0.05,sprintf('linear %s, nonlinear %s',mat2str(round(fl,1)),mat2str(round(fn,1))));
% DM9 a 1 x 1 nine-node mesh (too small for the interlaminar gradient operator): the solve and plateFailurePoints work, plateRecover refuses
L = makeLaminate(K.M,1,[0 90 90 0],0.155); R = cltAnalyze(K.M,L,z6,0,H); P = ssPlateInput(R,L,100,100,1,1,'Pinned / soft SS (w only)');
P.press = [0.01 0 0 100 100]; P.corners = [0 0; 100 0; 100 100; 0 100]; P.map = [1 1]; P.order = 9; R1 = plateSolveSkew(P); F = defaultFail(4);
f9 = [plateFailurePoints(R1,R,L,F,z6).lambda plateFailurePoints(R1,R,L,F,z6,gp).lambda]; ok9 = 0;
try, plateRecover(R1,R,L,F,z6); catch ME, ok9 = strcmp(ME.identifier,'plateQuadGradient:degenerate'); end
rows(end+1,:) = rec('DM9 1 x 1 nine-node mesh: plateSolveSkew and plateFailurePoints work (load factors between 0 and 1e6, Gauss points and nodes not above Gauss points alone), plateRecover refuses with plateQuadGradient:degenerate (count of violations)', ...
    0,double(~all(f9 > 0 & f9 < 1e6)) + double(~(f9(1) <= f9(2))) + double(~ok9),0,sprintf('load factors %s',mat2str(f9,5)));
% DM10 result fields and refusals of plateFailurePoints (added after the mutation lever)
P.map = [2 2]; P.nlin = struct('on',true,'steps',4,'tol',1e-6,'maxit',30); fl1 = plateFailurePoints(R1,R,L,F,z6); fn1 = plateFailurePoints(plateSolveSkew(P),R,L,F,z6);   % 1 x 1 large deflection: ROADMAP X78
P4 = ssPlateInput(R,L,100,100,2,2); P4.press = [0.01 0 0 100 100]; ok10 = 0;
try, plateFailurePoints(plateSolve(P4),R,L,F,z6); catch ME, ok10 = strcmp(ME.identifier,'plateFailurePoints:mesh'); end
v10 = [~strcmp(fl1.method,'strength ratio'), ~isempty(fl1.lamHist), ~strcmp(fn1.method,'load history'), numel(fn1.lamHist) ~= 4, ...
    fn1.FIhist(end) ~= fn1.FIfull, ~fn1.exact && fn1.lambda > fn1.lamHist(1), ~ok10];
rows(end+1,:) = rec('DM10 plateFailurePoints: linear result -> method strength ratio and no history; large deflection -> load history of the 4 stored steps, FIfull = last FIhist; a 4-node result is refused with plateFailurePoints:mesh (count of violations)', ...
    0,nnz(v10),0,sprintf('violations %s',mat2str(double(v10))));
ws = struct();
end
