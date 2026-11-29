function [rows,ws] = v_DY(rows)
% DY. Green-Lagrange (finite membrane strain) kinematics in the large-deflection solve, P.nlin.green (roadmap X86, plan docs/plans/X86.md;
%   benchmarks/x83.source.txt A1): the in-plane quadratic terms 1/2 (u,x^2 + v,x^2) etc. beside the von Karman w terms. References: the
%   exact St Venant-Kirchhoff strip, Hu 1995 Fig. 5 (digitised, x79.source.txt), the small-strain limit. Tolerances fixed in the plan.
ws = struct(); HI = defaultEnv(); z6 = zeros(6,1);
% DY1 / DY2 uniform strip, free lateral contraction, dead edge load P per initial width: P = (1 + lam) A* (lam + lam^2/2), A* = A11 - A12^2/A22
M = libraryMaterial('T300/5208 carbon/epoxy'); M.E1 = 138; M.E2 = 14.5; M.G12 = 5.86; M.G13 = 5.86; M.G23 = 3.52; M.nu12 = 0.21;
MI = isotropicMaterial('dyI',70,0.3,2700); Mm = {M, MI};
Lm = {makeLaminate(M,M.name{1},[45 -45 45 -45 -45 45 -45 45],1.02), makeLaminate(MI,'dyI',0,2)};
nl = struct('on',true,'steps',10,'tol',1e-11,'maxit',30,'green',true); e1 = []; it = 0;
for i = 1:2
    R = cltAnalyze(Mm{i},Lm{i},z6,0,HI); A = R.ABD(1:3,1:3); As_ = A(1,1) - A(1,2)^2/A(2,2);
    for lam = [0.05 -0.04]
        P = biPlate(R,Lm{i},100,40,4,2,[]); Pq = (1 + lam)*As_*(lam + lam^2/2); P.lines = [1 0 0 -Pq 0 0; 2 0 0 Pq 0 0]; P.nlin = nl;   % positive = tension
        for t = [0 4 9 3]
            if t == 0, S = plateSolve(P); else, S = plateSolveQ(drPQ(P,drMesh(100,40,4,2,t,0))); end
            e1(end+1) = dyLam(S)/lam - 1; it = max(it,S.nl.maxIter); %#ok<AGROW>
        end
    end
end
rows(end+1,:) = rec('DY1 uniform strip with Green-Lagrange membrane strain ([45/-45]2s and isotropic; +5 % and -4 % stretch; grid, 4-node, nine-node, triangle): stretch against the exact St Venant-Kirchhoff strip (max |relative error|)',0, ...
    max(abs(e1)),1e-8,sprintf('roadmap X86: %.1e ... %.1e',min(e1),max(e1)));
rows(end+1,:) = rec('DY2 the DY1 solves converge quadratically: at most 6 Newton iterations in any of the 10 load steps (consistent tangent of the in-plane quadratic terms; the finite-difference tangent check is a lever, plan X86)',1, ...
    double(it <= 6),0,sprintf('roadmap X86: largest %d iterations per step',it));
% DY3 Hu 1995 Fig. 5 [45/-45]2s, linear shear (the DS6 plate) with finite membrane strain: N at u = -0.35 / -0.40 / -0.45 cm
a45 = [45 -45 45 -45 -45 45 -45 45]; PL = dsHu(a45,16,[]); ln = @(N) [1 0 0 N 0 0; 2 0 0 -N 0 0];
cv = struct('on',true,'steps',40,'power',1,'tol',1e-8,'maxit',30,'imp',0.001*8*1.02,'green',true);
Q = PL; Q.lines = ln(8200); Q.nlin = cv; SG = plateSolve(Q); e3 = dsCurve(SG,8200,[-0.35 -0.40 -0.45],false)./[54.5 62.0 68.9] - 1;
eA = dsCurve(SG,8200,-0.10:-0.05:-0.30,false)./[16.3 24.3 31.7 39.4 47.0] - 1;
rows(end+1,:) = rec('DY3 Hu 1995 Fig. 5, [45/-45]2s, linear shear, with finite membrane strain (P.nlin.green): N at u_x = -0.35 / -0.40 / -0.45 cm within 3 % of the digitised curve (max relative error; von Karman: +5.4 ... +7.2 %)',0, ...
    max(abs(e3)),0.03,sprintf('roadmap X86: %s %%; at -0.10 ... -0.30 (DS6 range) %s %%',mat2str(round(100*e3,1)),mat2str(round(100*eA,1))));
% DY4 small-strain limit: Levy 1942 (BT3 grid, p a^4 / E h^4 = 278.5) and the immovable strip (BT2) with and without finite strain
[ABD,As] = blIso(1e4,0.316,1); a = 100; fv = logical([1 0 1 0 1]); fh = logical([0 1 1 1 0]);
PG = struct('a',a,'b',a,'nx',24,'ny',24,'xs',[],'ys',[],'ABD',ABD,'As',As,'press',[278.5*1e4/a^4 0 0 a a],'pts',zeros(0,7),'NM',z6,'lines',zeros(0,6), ...
    'ipatch',zeros(0,6),'stab',false,'nlin',struct('on',true,'steps',10,'tol',1e-8,'maxit',30));
PG.cons = struct('x1',{0,a,0,0},'y1',{0,0,0,a},'x2',{0,a,a,a},'y2',{a,a,0,a},'dof',{fv,fv,fh,fh},'row',{1,2,3,4});
w0 = max(abs(plateSolve(PG).w(:))); PG.nlin.green = true; S1 = plateSolve(PG); w1 = max(abs(S1.w(:)));
[ABD,As] = blIso(1e4,0.3,1); L = 100; b = 10; fS = typeFlags('Simply supported (hard)','v'); fS(1) = true; qS = 4*384*ABD(4,4)/(5*L^4);
PS = struct('a',L,'b',b,'ABD',ABD,'As',As,'press',[qS 0 0 L b],'pts',zeros(0,7),'NM',z6,'lines',zeros(0,6),'ipatch',zeros(0,6),'stab',true, ...
    'corners',[0 0; L 0; L b; 0 b],'map',[16 2],'order',9,'nlin',struct('on',true,'steps',8,'tol',1e-8,'maxit',30));
PS.cons = struct('x1',{0,L,0,0},'y1',{0,0,0,b},'x2',{0,L,L,L},'y2',{b,b,0,b},'dof',{fS,fS,typeFlags('Symmetry plane','h'),typeFlags('Symmetry plane','h')},'row',{1,2,3,4});
v0 = max(abs(plateSolveSkew(PS).w)); PS.nlin.green = true; v1 = max(abs(plateSolveSkew(PS).w));
rows(end+1,:) = rec('DY4 small-strain limit: Levy 1942 plate (grid 24 x 24, w about 1.85 h) and the immovable strip (nine-node, w_lin = 4 h) change by at most 0.5 % with finite membrane strain (max relative change of max |w|)',0, ...
    max(abs([w1/w0 v1/v0] - 1)),0.005,sprintf('roadmap X86: Levy %+.3f %%, strip %+.3f %%; largest membrane strain %.2g',100*(w1/w0 - 1),100*(v1/v0 - 1),max(abs(S1.e6c(:,1:3)),[],'all')));
aG = plateAccuracy(PG,S1,1,plateLinearityCheck(S1,1,false),[]); tG = strjoin(aG.lines,' ');   % S1, PG: the Levy plate with finite strain (DY4)
rows(end+1,:) = rec('DY7 accuracy report of a finite-strain result names the kinematics and its validated range (before buckling; load maximum after buckling, ROADMAP X90) (1 = yes)',1, ...
    double(contains(tG,'finite (Green-Lagrange) membrane strain') && contains(tG,'load maximum')),0,'WRAPUP W1c');
% DY5 green = false is the von Karman solve bit for bit (grid and nine-node; with the field absent)
PG.nlin.green = false; d5 = max(abs(plateSolve(PG).w(:)))/w0 - 1; PS.nlin.green = false; d6 = max(abs(plateSolveSkew(PS).w))/v0 - 1;
rows(end+1,:) = rec('DY5 P.nlin.green = false gives the von Karman result bit for bit (grid and nine-node; difference of max |w|; the whole large-deflection set before / after the change: plan X86 lever)',0, ...
    max(abs([d5 d6])),0,sprintf('roadmap X86: %.1e, %.1e',d5,d6));
% DY6 Hu 1995 Fig. 4 [90/0]2s after buckling (X83 gap 2) with finite strain, recorded: the finite-strain curve has a limit point at
% 0.877 of the 95 kN/cm of DS8 for 40 / 80 / 160 steps (plan X86 outcome), so it is followed to 0.87 of it (u reaches -0.20 cm)
a90 = [90 0 90 0 0 90 0 90]; Kh = (7.31e-9)^(-1/3); u8 = -0.08:-0.04:-0.20; N8 = [48.0 69.0 80.6 92.0]; Nf = 0.87*9500;
Q = dsHu(a90,16,[]); Q.lines = ln(Nf); Q.nlin = cv; NL = dsCurve(plateSolve(Q),Nf,u8,true); NN = NaN(1,4);
Q = dsHu(a90,16,[Kh 3]); Q.lines = ln(Nf); Q.nlin = cv; try, NN = dsCurve(plateSolve(Q),Nf,u8,true); catch, end   % may stop earlier: recorded as NaN
rows(end+1,:) = rec('DY6 Hu 1995 Fig. 4 [90/0]2s after buckling with finite membrane strain, recorded: the linear-shear curve solves to 0.87 of the DS8 load (limit point at 0.877; von Karman passes it: DS8)',1, ...
    double(all(isfinite(NL))),0,sprintf('roadmap X86: linear shear %s %% against Hu (von Karman DS8: +2.4 ... -3.2 %%), nonlinear / linear %s %% (NaN = stopped before; X83 gap -5.9 %% with von Karman)',mat2str(round(100*(NL./N8 - 1),1)),mat2str(round(100*(NN./NL - 1),1))));
end

function lam = dyLam(S)
% uniform stretch u,x of a strip result: (mean u at x = a minus mean u at x = 0) / a, grid or general mesh
x = S.X(:); if size(S.X,2) == 2 && size(S.X,1) == numel(S.u), x = S.X(:,1); end
u = S.u(:); a = max(x); lam = (mean(u(abs(x - a) < 1e-9)) - mean(u(abs(x) < 1e-9)))/a;
end
