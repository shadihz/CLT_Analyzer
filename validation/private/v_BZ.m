function [rows,ws] = v_BZ(rows)
% BZ. leftovers of X65 (roadmap X66): corner attractors only at singular corners (Burton and Sinclair 1986 Table 1), inclined clamped
% edges in the grid advisor. Tolerances fixed before the first run (docs/plans/X66.md). BZ1 left out: the slope of log |M| against
% log r at the 150 deg hard-support corner is -0.47 to -0.51 at r = 1-10 % of the side on 32-96 nine-node graded meshes (stable, a/t
% 100 and 1000) against -0.8: the regular part dominates there (-0.89 to -0.93 at 0.2-2 %, a range the plan did not fix).
P1 = blRhomb(30,8); P1.quadOn = true; [~,w1] = plateScenarioQ(P1,16);                 % 60 deg rhombus: corners 120 deg, hard simple supports
P2 = P1; for k = 1:4, P2.cons(k).dof = typeFlags('Clamped','h'); end; [~,w2] = plateScenarioQ(P2,16);
P3 = blRhomb(60,8); P3.cons = P3.cons([1 4]); P3.quadOn = true; [Q3,w3] = plateScenarioQ(P3,16);   % sides 1, 2 free: corner 2 (150 deg) free / free
crn = @(w) w(contains(w,'corner')); c1 = crn(w1); c3 = crn(w3);
ok = numel(c1) == 2 && all(contains(c1,'lambda 0.50')) && isempty(crn(w2)) && numel(c3) == 1 && contains(c3{1},'lambda 0.20') ...
    && min(diff(Q3.st{1})) < 0.5/8 && Q3.st{1}(2) < 1 - Q3.st{1}(end-1);    % graded at s = 0 (corner 4) only
rows(end+1,:) = rec('BZ2 Auto scenario on rhombic plates, corners graded only where Burton-Sinclair 1986 give lambda < 1: 60 deg rhombus hard simply supported (two 120 deg corners, lambda 0.5), the same clamped (no corner), 30 deg rhombus with sides 1, 2 free (150 deg free / free corner not graded, the simply supported one with lambda 0.2 graded); the report names the exponent (1 if a check fails)',0, ...
    ~ok,0,sprintf('%s | %s | %s',strjoin(w1,', '),strjoin(w2,', '),strjoin(w3,', ')));
[ABD,As] = blIso(1e4,0.3,1); z = zeros(0,6); cl = typeFlags('Clamped','h');
P = struct('a',100,'b',60,'nx',20,'ny',20,'ABD',ABD,'As',As,'cons',struct('x1',20,'y1',10,'x2',60,'y2',40,'dof',cl,'row',1),'cut',z,'pts',zeros(0,7));
[xs,ys,why] = plateMeshAdvice(P,4); dx = diff(xs); dy = diff(ys); xm = (xs(1:end-1) + xs(2:end))/2; ym = (ys(1:end-1) + ys(2:end))/2;
okI = max(dx(xm > 20 & xm < 60)) < min(dx(xm < 10 | xm > 70)) && max(dy(ym > 10 & ym < 40)) < min(dy(ym > 50)) && any(contains(why,'inclined'));
P.cons = struct('x1',0,'y1',50,'x2',100,'y2',50,'dof',cl,'row',1); [xh,yh] = plateMeshAdvice(P,4);
[dh,ih] = min(diff(yh)); okH = max(abs(diff(xh) - 5)) < 1e-9 && abs(mean(yh(ih:ih + 1)) - 50) < dh && dh < 3/2;   % the smallest y element at 50 (no line exactly there)
rows(end+1,:) = rec('BZ3 grid advisor: a clamped edge from (20, 10) to (60, 40) on a 100 x 60 plate grades x toward 20-60 and y toward 10-40 (the elements there smaller than all elements away from the ranges) and the report names it; a horizontal clamped edge y = 50 keeps today''s attractor (x uniform, y graded to 50) (1 if a check fails)',0, ...
    ~(okI && okH),0,sprintf('inclined: dx %.2f-%.2f, dy %.2f-%.2f; %s',min(dx),max(dx),min(dy),max(dy),strjoin(why,', ')));
% Chia and Sathyamoorthy 1980 Fig. 8 (benchmarks/chia1980.source.txt): boron-epoxy rhombus theta = 30 deg, lambda = 1, fibres phi = 40 deg
% from their x toward y (50 deg from our x, orientation checked with their Fig. 3), all edges clamped and immovable, one-term solution
ET = 1e4; EL = 17.7*ET; G = 0.35*ET; v = 0.26; mu = 1 - v^2*ET/EL; Q = [EL/mu v*ET/mu 0; v*ET/mu ET/mu 0; 0 0 G];
m = cosd(50); n = sind(50); Tr = [m^2 n^2 2*m*n; n^2 m^2 -2*m*n; -m*n m*n m^2-n^2]; Qb = Tr\Q*diag([1 1 2])*Tr/diag([1 1 2]); Qb = (Qb + Qb')/2;
PC = blRhomb(30,8); PC.ABD = blkdiag(Qb,Qb/12); PC.As = 5/6*G*eye(2); PC.nmodes = 1; PC.I = 2e-9*[1 0 1/12]; PC.stab = false;
PC.cons = rmfield(PC.cons,'tang'); for k = 1:4, PC.cons(k).dof = true(1,5); end   % all DOF held: no tangent direction needed (large deflection refuses tang)
pc = mean(PC.corners); RM = plateSolveSkew(PC); T0 = 1/RM.modal.f(1); [~,ic] = min(hypot(RM.X - pc(1),RM.Y - pc(2))); U1 = RM.modal.U(:,1)/RM.modal.U(5*ic - 2,1);
Wc = [1 1.8]; ref = [0.885 0.728]; Tn = [blPeriod(PC,Wc(1)*U1,T0,pc) blPeriod(PC,Wc(2)*U1,T0,pc)];
rows(end+1,:) = rec('BZ4 Chia and Sathyamoorthy 1980 Fig. 8 (one-term Galerkin, digitised to 0.25 %): clamped immovable anisotropic 30 deg skew plate, period ratio T / T0 at centre amplitudes w0 / h = 1 and 1.8 from the large-deflection transient (8 x 8 nine-node, a/h = 100, start from the first mode shape) within 3 % (largest relative difference)',0, ...
    max(abs(Tn./ref - 1)),0.03,sprintf('ours %s, Chia %s (12 x 12: 0.8636 0.7083)',mat2str(round(Tn,4)),mat2str(ref)));
% X70 stage E (docs/plans/X70.md, benchmarks/lam1989.source.txt): square 100 x 100, h = 1, central opening 0.4a held like the outer edges,
% Pal, Haldar, Kalita 2020 Table 2 (with Zhang et al. 2018); free outline, MITC3+, h = a/80 (a/48 differs by more than half the tolerance)
[ABD,As] = blIso(1e4,0.3,1); D = 1e4/(12*0.91); L = 100; sq = [0 0 0 L; L 0 L L; 0 0 L 0; 0 L L L]; xy = [sq; 30 30 30 70; 70 30 70 70; 30 30 70 30; 30 70 70 70];
mkc = @(ty) struct('x1',num2cell(xy(:,1)'),'y1',num2cell(xy(:,2)'),'x2',num2cell(xy(:,3)'),'y2',num2cell(xy(:,4)'), ...
    'dof',cellfun(@(o) typeFlags(ty,o),num2cell('vvhhvvhh'),'UniformOutput',false),'row',num2cell(1:8));
PH = struct('a',L,'b',L,'ABD',ABD,'As',As,'press',zeros(0,5),'pts',zeros(0,7),'ipatch',z,'lines',z,'NM',zeros(6,1),'stab',false, ...
    'analysis','modal','nmodes',5,'I',2e-9*[1 0 1/12],'outline',[0 0; L 0; L L; 0 L],'tri',[L/80 1],'cut',[1 30 30 70 70 0]);
Om = @(ty) 2*pi*plateSolveTri(setfield(PH,'cons',mkc(ty))).modal.f(:)'*L^2*sqrt(2e-9/D); %#ok<SFLD>
oS = Om('Simply supported (hard)'); oW = Om('Pinned / soft SS (w only)'); oC = Om('Clamped');
rows(end+1,:) = rec('BZ5 Pal, Haldar, Kalita 2020 Table 2, SSSS-SSSS: square plate with a central 0.4a opening, outer and opening edges simply supported (hard), h/a = 0.01: fundamental frequency parameter inside [0.97 x 122.06, 1.03 x 124.91] (Pal and Zhang et al. 2018 widened by 3 %; 1 if outside)',0, ...
    ~(oS(1) >= 0.97*122.06 && oS(1) <= 1.03*124.91),0,sprintf('ours %.2f (h = a/48: 130.59; soft support %.2f, a/48 123.97), Pal 122.06, Zhang 124.91',oS(1),oW(1)));
pal = [223.247 224.451 224.451 225.91 260.69]; zh = [223.39 224.63 224.63 226.18 260.71];
rows(end+1,:) = rec('BZ6 Pal, Haldar, Kalita 2020 Table 2, CCCC-CCCC (the same plate, all edges clamped): the five lowest frequency parameters within 1 % of the nearer of Pal and Zhang et al. 2018 (largest relative error)',0, ...
    max(min(abs(oC./pal - 1),abs(oC./zh - 1))),0.01,sprintf('ours %s (h = a/48: 225.35 226.64 226.74 228.4 261.06), Pal %s, Zhang %s',mat2str(round(oC,2)),mat2str(pal),mat2str(zh)));
% free opening, outer edges simply supported (hard): Zhang et al. 2018 Table 3 (0.4a, Hencky bar-net from below, Shufrin-Eisenberger above)
% and Liew et al. 2003 Table 2 (0.2a, 0.5a). Rewritten with the user's yes after the first BZ7 failed on Liew's 0.5a S-A mode (ours 39.98,
% -4.3 %): that value is reported only (PAFEC 39.712, Huang-Sakiyama 1999 about 41.4 extrapolated; Liew's S-A at 0.4a lies above Zhang's bracket)
cs4 = mkc('Simply supported (hard)'); cv = [0.2 0.4 0.5]; oF = cell(1,3); cF = cell(1,3);
for k = 1:3
    P = setfield(PH,'cons',cs4(1:4)); P.nmodes = 8; P.cut = [1 50 - 50*cv(k) 50 - 50*cv(k) 50 + 50*cv(k) 50 + 50*cv(k) 0]; %#ok<SFLD>
    R = plateSolveTri(P); oF{k} = 2*pi*R.modal.f(:)'*L^2*sqrt(2e-9/D); cF{k} = blSym(R,L,0.5*(50 + 50*cv(k)));
end
u = oF{2}; u = u([true diff(u)./u(1:end-1) > 0.005]); u = u(1:5);                     % Zhang lists each double mode once
hbm = [20.753 41.048 71.360 82.514 117.81]; se = [20.763 41.131 71.410 82.923 117.97]; okZ = all(u >= 0.99*hbm & u <= 1.01*se);
eL = max(abs([oF{1}([1 2 4])./[19.038 47.984 76.227] oF{3}([1 4])./[23.441 71.737]] - 1));
okC = all(cellfun(@(c) c(1) == "SS" && any(c(2) == ["SA" "AS"]) && c(4) == "AA",cF([1 3])));
rows(end+1,:) = rec('BZ7 free central opening, outer edges simply supported (hard), h = a/80: Zhang et al. 2018 Table 3 (0.4a) the five lowest distinct frequency parameters inside [0.99 x Hencky bar-net (from below), 1.01 x Shufrin-Eisenberger (above)]; Liew et al. 2003 Table 2 the doubly symmetric, symmetric-antisymmetric and doubly antisymmetric modes at 0.2a and the doubly symmetric and doubly antisymmetric at 0.5a within 2 %, with the mode classes checked (1 if a check fails)',0, ...
    ~(okZ && eL <= 0.02 && okC),0,sprintf('0.4a: %s (bracket %s - %s); Liew largest %.2f %%; 0.5a S-A reported only: ours %.2f, PAFEC 39.712, Liew 41.779, Huang-Sakiyama about 41.4; classes %s | %s', ...
    mat2str(round(u,2)),mat2str(hbm),mat2str(se),100*eL,oF{3}(2),strjoin(cF{1}(1:4),' '),strjoin(cF{3}(1:4),' ')));
ws = struct();
end
