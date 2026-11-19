function [rows,ws] = v_DN(rows)
% DN. transverse shear stresses tau13, tau23 in the first-ply failure criteria (roadmap X77 stage B, docs/plans/X77.md): F.tshear, tau23
%   against ILSS (as R), tau13 against S; on the plateFailurePoints path. Lin 2000 Table 2 on Lin's idealisation. Sources:
%   benchmarks/x77.source.txt, lin2000.source.txt. Tolerances fixed in the plan before the code. Dropped after the first run (user decision
%   2026-11-19, ROADMAP X77): DN3 (Reddy and Reddy Tsai-Wu), DN4 (Kam nonlinear Tsai-Wu and ratio), DN5 / DN6 (Lin reliabilities): the
%   transverse shear does not close the Tsai-Wu gap.
z6 = zeros(6,1); H = defaultEnv(); H.on = false; g = 1/sqrt(3); gp = [-g -g; g -g; g g; -g g];
% DN1 closed form: one ply stress state with tau23, tau13 (columns s1 s2 t12 t23 t13) through failCalc
K = dkKam(); M = K.M; M.ILSS = 61.28; L = makeLaminate(M,1,0,1); R = cltAnalyze(M,L,z6,0,H); Me = R.Me;
s = [300 20 30 15 25]; e = [2e-3 2e-3 5e-3 1e-2 4e-3]; X = [2193.5 41.3 78.78 61.28 78.78]; Xe = X./(1e3*[142.5 9.79 4.72 1.192 4.72]);
th = s(1)^2/X(1)^2 - s(1)*s(2)/X(1)^2 + s(2)^2/X(2)^2 + sum((s(3:5)./X(3:5)).^2);
F11 = 1/(2193.5*2457); F22 = 1/(41.3*206.8); a = F11*s(1)^2 - sqrt(F11*F22)*s(1)*s(2) + F22*s(2)^2 + sum((s(3:5)./X(3:5)).^2);
b = (1/2193.5 - 1/2457)*s(1) + (1/41.3 - 1/206.8)*s(2);
hand = [max(s./X) 1/max(s./X); max(e./Xe) 1/max(e./Xe); th 1/sqrt(th); a + b (-b + sqrt(b^2 + 4*a))/(2*a)]; ours = hand;
for c = 1:4, [ours(c,1),ours(c,2)] = failCalc(s,zeros(1,5),e,zeros(1,5),1,Me,defaultFail(c),c); end
rows(end+1,:) = rec('DN1 failCalc with transverse shear stresses (tau23 against ILSS, tau13 against S): maximum stress, maximum strain, Tsai-Hill, Tsai-Wu failure index and strength ratio of one stress state against hand values (largest relative difference)', ...
    0,max(abs(ours(:)./hand(:) - 1)),1e-12,sprintf('ours %s',mat2str(ours,6)));
% DN2 Kam [0_2/90_2]s, 6 x 6 nine-node, Gauss points, large deflection: F.tshear false gives the stage A result (no field) exactly
th = [K.lk{1} fliplr(K.lk{1})]; L = makeLaminate(M,1,th,100/K.ah(1)/numel(th)); R = cltAnalyze(M,L,z6,0,H);
P = ssPlateInput(R,L,100,100,6,6,'Clamped'); P.pts = [50 50 0 0 2.5*K.meas(1) 0 0]; P.corners = [0 0; 100 0; 100 100; 0 100]; P.map = [6 6]; P.order = 9;
P.nlin = struct('on',true,'steps',25,'tol',1e-6,'maxit',30); Rn = plateSolveSkew(P); e2 = 0; d2 = 0;
for c = 1:4
    F = defaultFail(c); l0 = plateFailurePoints(Rn,R,L,F,z6,gp).lambda; F.tshear = false; e2 = max(e2,abs(plateFailurePoints(Rn,R,L,F,z6,gp).lambda - l0));
    F.tshear = true; d2 = max(d2,abs(plateFailurePoints(Rn,R,L,F,z6,gp).lambda/l0 - 1));
end
rows(end+1,:) = rec('DN2 F.tshear false gives the stage A result (no field) exactly, large deflection, Kam [0_2/90_2]s, four criteria (largest difference)',0,e2, ...
    0,sprintf('with tshear the loads change by at most %.2g (relative)',d2));
% DN7 Lin 2000 Table 2: first-order COV of the Tsai-Wu first-ply failure load on Lin's idealisation (6 x 6 nine-node, Gauss points,
% transverse shear, R 79.67 MPa), 13 random inputs (our tau13 strength is S: Lin's S and T are one variable)
mu = [138.41 9.24 4.52 1.02 1.02 0.32 0.15 1537.2 1722.1 44.40 213.95 102.42 79.67]; cv = [3.6 4.3 5.5 5.5 5.5 5.9 1.2 2.2 2.2 4.2 6.2 5.9 5.9]/100;
lay = {[45*ones(1,6) -45*ones(1,6)],[45 -45 -45 45*ones(1,9)]}; sd = cv.*mu; cvA = [0 0];
for k = 1:2
    t = [lay{k} fliplr(lay{k})]; f = @(x) dlLam(x,t,6,false,4,true); l0 = f(mu); d = zeros(1,13);
    for i = 1:13, dd = zeros(1,13); dd(i) = sd(i); d(i) = (f(mu + dd) - f(mu - dd))/2; end
    cvA(k) = 100*norm(d)/l0;
end
rows(end+1,:) = rec('DN7 Lin 2000 Table 2 experiments: our first-order COV of the Tsai-Wu first-ply failure load (13 inputs, Lin''s idealisation with transverse shear) within 20 % of the measured 5.77 / 5.78 % (largest error / allowance; X77 DL5 re-tried)', ...
    0,max(abs(cvA./[5.77 5.78] - 1))/0.20,1,sprintf('ours %s %%',mat2str(round(cvA,2))));
% DN8 ply transform of the transverse shear (added after the mutation lever): one nine-node element with w = gx x + gy y (beta = 0) gives
% constant gamma_xz = gx, gamma_yz = gy; a 30 deg ply: gamma13 = c gx + s gy, gamma23 = c gy - s gx, Tsai-Hill = (G23 g23/R)^2 + (G13 g13/S)^2
M1 = M; M1.ILSS = 10; L = makeLaminate(M1,1,30,1); R = cltAnalyze(M1,L,z6,0,H); gx = 1e-3; gy = 2e-3; c = cosd(30); sn = sind(30);
xy = [0 0; 10 0; 10 10; 0 10; 5 0; 10 5; 5 10; 0 5; 5 5]; U = zeros(9,5); U(:,3) = gx*xy(:,1) + gy*xy(:,2);
Rs = struct('mesh',struct('type','quad9','E',1,'X',xy,'elems',1:9),'U',reshape(U',45,1),'edof',1:45,'a',10,'b',10);
F = defaultFail(3); F.tshear = true; t8 = plateFailurePoints(Rs,R,L,F,z6,[0 0]).lambda;
h8 = 1/sqrt((1192*(c*gy - sn*gx)/10)^2 + (4720*(c*gx + sn*gy)/78.78)^2);
rows(end+1,:) = rec('DN8 ply-axis transverse shear of a 30 deg ply from constant gamma_xz, gamma_yz on one nine-node element (Tsai-Hill with tau23, tau13 only): load factor against the hand value (relative difference)', ...
    0,abs(t8/h8 - 1),1e-12,sprintf('ours %.10g, hand %.10g',t8,h8));
ws = struct();
end
