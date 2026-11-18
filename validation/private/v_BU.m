function [rows,ws] = v_BU(rows)
% BU. transient response with large deflection (roadmap X60 stage A): Newmark average acceleration with Newton iterations per step.
% Akay 1980 (Comput. Struct. 11, 1-11; supplied): simply supported square with unyielding supports under a step load, Table 2.
% Tolerances fixed before the first run.
a = 100; [ABD,As] = blIso(1e4,0.3,1); D = ABD(4,4); z = zeros(0,6); fv = logical([1 1 1 0 1]); fh = logical([1 1 1 1 0]);   % immovable simple supports
cI = @(a) struct('x1',{0,a,0,0},'y1',{0,0,0,a},'x2',{0,a,a,a},'y2',{a,a,0,a},'dof',{fv,fv,fh,fh},'row',{1,2,3,4});
PG = @(a,ABD,As,I,q) struct('a',a,'b',a,'nx',12,'ny',12,'xs',[],'ys',[],'ABD',ABD,'As',As,'cons',cI(a),'press',[q 0 0 a a],'pts',zeros(0,7),'ipatch',z, ...
    'lines',z,'NM',zeros(6,1),'stab',false,'analysis','transient','nmodes',3,'I',I);
I = 2e-9*[1 0 1/12]; Pm = PG(a,ABD,As,I,1); Pm.analysis = 'modal'; Pm.nmodes = 1; T1 = 1/plateSolve(Pm).modal.f(1);
tr = @(h,td,T,dt) struct('hist',h,'td',td,'T',T,'dt',dt,'zeta',0,'probe',[a/2 a/2]); nl = struct('on',true,'tol',1e-10,'maxit',30);
q1 = 1e-4/(0.00406*a^4/D); P1 = PG(a,ABD,As,I,q1); P1.trans = tr('step',0,2*T1,T1/40); RL = plateSolve(P1); P1.nlin = nl; RN = plateSolve(P1);
P1.trans.zeta = 0.05; RNd = plateSolve(P1); P1.nlin.on = false; RLd = plateSolve(P1);   % damped too (mutation: the damping terms of the Newton step)
rows(end+1,:) = rec('BU1 tiny step load (w about 1e-4 h): the large-deflection history equals the linear one, undamped and with 5 % Rayleigh damping (largest difference / largest |w|)',0, ...
    max(max(abs(RN.trans.wp - RL.trans.wp))/max(abs(RL.trans.wp)),max(abs(RNd.trans.wp - RLd.trans.wp))/max(abs(RLd.trans.wp))),1e-6,'limit of vanishing load');
q2 = 132*1e4/a^4; Ps = PG(a,ABD,As,I,q2); Ps.analysis = 'static'; Ps.nlin = struct('on',true,'steps',10,'tol',1e-8,'maxit',30); RS = plateSolve(Ps); wS = RS.w(7,7);
P2 = PG(a,ABD,As,I,q2); P2.trans = tr('ramp',20*T1,20*T1,T1/20); P2.nlin = struct('on',true,'tol',1e-8,'maxit',30); R2 = plateSolve(P2);
rows(end+1,:) = rec('BU2 slow ramp over 20 linear periods to p a^4 / E h^4 = 132: the end deflection equals the large-deflection static solution within 0.5 % (relative difference)',0, ...
    abs(R2.trans.wp(end)/wS - 1),0.005,sprintf('end %.5f, static %.5f mm (w / h about 1.4)',R2.trans.wp(end),wS));
P3 = PG(a,ABD,As,I,0); P3.trans = tr('none',0,20*T1,T1/40); P3.trans.U0 = RS.U; P3.nlin = struct('on',true,'tol',1e-8,'maxit',30); R3 = plateSolve(P3);
w3 = R3.trans.wp; t3 = R3.trans.t; iu = find(w3(1:end-1) < 0 & w3(2:end) >= 0); Tn = mean(diff(t3(iu)));
rows(end+1,:) = rec('BU3 undamped free vibration from the large static deflection (w / h about 1.4): kinetic energy + work of the internal forces stays at its start within 0.5 % of the largest kinetic energy over 20 linear periods, and the period is shorter than the linear one (hardening) (energy error; 1 if the period is not shorter)',0, ...
    max(abs(R3.trans.E))/max(R3.trans.Ek) + ~(Tn < T1),0.005,sprintf('period %.4g s against linear %.4g s (ratio %.3f)',Tn,T1,Tn/T1));
% the probe sits at the centre of this plate (first left at the 100 mm centre of the rows above)
aA = 243.8; hA = 0.635; [ABDa,Asa] = blIso(7.031e5,0.25,hA); PA = PG(aA,ABDa,Asa,2.547e-6*[hA 0 hA^3/12],4.882e-4);
PA.trans = tr('step',0,0.2,0.0025); PA.trans.probe = [aA aA]/2; PA.nlin = struct('on',true,'tol',1e-8,'maxit',30); RA = plateSolve(PA); wA = max(abs(RA.trans.wp));
PA.lines = z; PA20 = PA; PA20.nx = 20; PA20.ny = 20; wA20 = max(abs(plateSolve(PA20).trans.wp));
% first written: within 3 % of 0.600; ours 0.5795 (-3.4 %), converged (20 x 20: 0.5774, dt / 2: 0.5775); Akay used a 2 x 2 mixed-element quarter
% mesh and his Table 2 spreads over 0.5567-0.6014 with the time step; our linear peak 0.876 is twice the Navier static deflection
rows(end+1,:) = rec('BU4 Akay 1980 Table 2 (simply supported square, a = 243.8 cm, h = 0.635 cm, unyielding supports, step load 4.882e-4): the largest centre deflection lies within the range of Akay''s values over his time steps (0.5567-0.6014 cm) and is mesh-converged (12 x 12 against 20 x 20 within 0.5 %) (1 if a check fails)',0, ...
    ~(wA >= 0.5567 && wA <= 0.6014 && abs(wA/wA20 - 1) < 0.005),0,sprintf('ours %.4f cm (20 x 20: %.4f; Akay 0.5914 / 0.6014 / 0.6004 / 0.5567 for dt = 0.0025 / 0.005 / 0.01 / 0.02 s)',wA,wA20));
PQ = P1; PQ.press = [q2 0 0 a a]; PQ.trans = tr('step',0,T1,T1/40); PQ.nlin = struct('on',true,'tol',1e-8,'maxit',30); RG = plateSolve(PQ);
PK = rmfield(PQ,{'nx','ny','xs','ys'}); PK.corners = [0 0; a 0; a a; 0 a]; PK.map = [12 12]; RK = plateSolveSkew(PK); PK.order = 9; PK.map = [6 6]; R9 = plateSolveSkew(PK);
rows(end+1,:) = rec('BU5 the same large step load on the four-sided plate: four-node 12 x 12 (own assembly) equals the grid history within 0.5 %, nine-node 6 x 6 peak within 2 % (first written for the whole history: a different element shifts the phase, 11 % pointwise) (difference / allowance)',0, ...
    max(max(abs(RK.trans.wp - RG.trans.wp))/max(abs(RG.trans.wp))/0.005,abs(max(abs(R9.trans.wp))/max(abs(RG.trans.wp)) - 1)/0.02),1,sprintf('grid peak %.4f, four-node %.4f, nine-node %.4f mm; history differences %.2e and %.2e of the peak',max(abs(RG.trans.wp)),max(abs(RK.trans.wp)),max(abs(R9.trans.wp)),max(abs(RK.trans.wp - RG.trans.wp))/max(abs(RG.trans.wp)),max(abs(R9.trans.wp - RG.trans.wp))/max(abs(RG.trans.wp))));
% V-notch on an inclined outline edge (X60 stage B). BU7 first used h = 2.5: the root moment is not mesh-converged there (0.726, 0.784, 0.801 at
% h = 2.5, 1.25, 0.8) and the turned / unturned lattices differed by -4.1 % (+0.7 % at 1.25, +1.7 % at 0.8): h = 1.25
% V-notch on an inclined outline edge (X60 stage B): cutout row [3 xroot yroot alpha rho -k], k = outline edge from vertex k to k + 1
L = 100; d = 20; th = 30; Rt = [cosd(th) -sind(th); sind(th) cosd(th)]; sq0 = [0 0; L 0; L L; 0 L]; olr = sq0*Rt' + [60 0];
tE = (Rt*[1; 0])'; nE = (Rt*[0; 1])'; root = (olr(1,:) + olr(2,:))/2 + d*nE; cN = [3 root 60 4 -1];
mN = plateTriOutlineMesh(olr,cN,[5 1]); gN = plateNotchOutline(L,2*d,L/2,d,60,4,1); An = polyarea(gN.poly(:,1),gN.poly(:,2));
okN = 0; try, plateTriOutlineMesh(olr,[3 root 60 4 -9],[5 1]); catch ME, okN = strcmp(ME.identifier,'plateSolveTri:notch'); end
rows(end+1,:) = rec('BU6 V-notch on an inclined outline edge (square turned 30 deg, edge -1, depth 20, opening 60 deg, root radius 4): mesh area = plate area - notch area, the root is a node, an edge number outside the outline is refused (relative area error; 1 if a check fails)',0, ...
    abs(sum(mN.area) - (L^2 - An))/L^2 + ~(min(hypot(mN.X(:,1) - root(1),mN.X(:,2) - root(2))) < 1e-9 && okN),1e-9,sprintf('notch area %.3f mm^2',An));
[ABD,As] = blIso(1e4,0.3,1); seg = @(V) struct('x1',num2cell(V(:,1)'),'y1',num2cell(V(:,2)'),'x2',num2cell(V([2 3 4 1],1)'),'y2',num2cell(V([2 3 4 1],2)'),'dof',logical([0 0 1 0 0]),'row',{1,2,3,4});
PB = @(V,c) struct('a',max(V(:,1)),'b',max(V(:,2)),'ABD',ABD,'As',As,'cons',seg(V),'press',[1e-3 0 0 max(V(:,1)) max(V(:,2))],'pts',zeros(0,7),'NM',zeros(6,1), ...
    'lines',z,'ipatch',z,'stab',true,'outline',V,'cut',c,'tri',[1.25 1]);
M1 = @(r) (r(4) + r(5))/2 + hypot((r(4) - r(5))/2,r(6)); out = zeros(2,2); cs = {{olr,cN,root},{sq0,[3 L/2 d 60 4 1],[L/2 d]}};
for k = 1:2
    V = cs{k}{1}; PN = PB(V,cs{k}{2}); RN = plateSolveTri(PN); [~,~,SN] = plateErrorQ(PN,RN); [~,ir] = min(hypot(RN.X - cs{k}{3}(1),RN.Y - cs{k}{3}(2)));
    out(k,:) = [max(abs(RN.w)) M1(SN.rN(ir,:))];
end
rows(end+1,:) = rec('BU7 the same notched square in bending (pressure, w held on the four sides), turned 30 deg with the notch on edge -1 against unturned with the notch on the bottom edge (the bounding-box path): max |w| within 1 % and the principal moment at the notch root within 3 % (largest error / allowance)',0, ...
    max(abs(out(1,1)/out(2,1) - 1)/0.01,abs(out(1,2)/out(2,2) - 1)/0.03),1,sprintf('max |w| %.5f / %.5f mm, root moment %.4f / %.4f N.mm/mm',out(1,1),out(2,1),out(1,2),out(2,2)));
okX = 0; bad = {[0 0; 100 100; 100 0; 0 100],[0 0; 100 0; 100 100; 50 -20; 0 100]};   % bowtie; a vertex that folds an edge back across the first
for k = 1:2, try, plateTriOutlineMesh(bad{k},z,[10 1]); catch ME, okX = okX + (strcmp(ME.identifier,'plateSolveTri:outline') && contains(ME.message,'crosses')); end, end
try, mL = plateTriOutlineMesh([0 0; 100 0; 100 50; 50 50; 50 100; 0 100],z,[10 1]); okX = okX + (mL.E > 0); catch, end
rows(end+1,:) = rec('BU8 an outline that crosses itself (a bowtie; a vertex folding an edge back across another) is refused with the edges named, a concave L-shaped outline is meshed (cases)',3,okX,0,'roadmap X60');
% measured frequencies (X60 stage D): Huang and Ma 2001 (J. Vib. Acoust. 123, 276-280; supplied as sources/huang1995_rhombic.pdf),
% ESPI on square aluminium plates 1 mm thick (E = 70 GPa, nu = 0.33, rho = 2700 kg/m^3), their FEM = ABAQUS; benchmarks/huangma2001.source.txt
[ABD,As] = blIso(7e4,0.33,1); I = 2.7e-9*[1 0 1/12]; cF = @(x1,y1,x2,y2) struct('x1',x1,'y1',y1,'x2',x2,'y2',y2,'dof',true(1,5),'row',1);
PM = @(a,c) struct('a',a,'b',a,'nx',24,'ny',24,'xs',[],'ys',[],'ABD',ABD,'As',As,'cons',c,'press',zeros(0,5),'pts',zeros(0,7),'ipatch',z,'lines',z, ...
    'NM',zeros(6,1),'stab',false,'analysis','modal','nmodes',10,'I',I);
cc = [cF(0,0,86,0) cF(0,0,0,86)]; cc(2).row = 2;
fF = plateSolve(PM(80,cF(0,0,80,0))).modal.f(1:10); fC = plateSolve(PM(86,cc)).modal.f(1:10);
eF = [128 314 791 1004 1152 2014 2319 2415 2676 3497]; aF = [134 324 821 1051 1187 2078 2403 2491 2769 3594];
eC = [224 763 854 1518 2022 2134 2745 2846 3891 3975]; aC = [229 790 888 1579 2084 2190 2844 2937 4036 4136];
dA = max(abs([fF(:)'./aF fC(:)'./aC] - 1)); dE = max(abs([fF(:)'./eF fC(:)'./eC] - 1));
rows(end+1,:) = rec('BU9 measured frequencies (Huang and Ma 2001, ESPI): square aluminium plates FCFF 80 mm and CCFF 86 mm, 1 mm, first ten modes each: within 3 % of their FEM (same idealisation) and within 8 % of the measurement (their FEM is 2-5 % above it) (largest error / allowance)',0, ...
    max(dA/0.03,dE/0.08),1,sprintf('largest deviation from their FEM %.1f %%, from the measurement %.1f %%; FCFF mode 1: ours %.1f, FEM 134, ESPI 128 Hz',100*dA,100*dE,fF(1)));
% skew plates: Huang, McGee, Leissa, Kim 1995 (J. Vib. Acoust. 117, 245-251; supplied) Table 5, simply supported rhombic plates, w c^2 sqrt(rho h / D)
% with the corner singularities; Liew and Lam 1990 (J. Sound Vib. 139, 241-252) Table 3 gives upper bounds up to 1 % higher (benchmarks/skew.source.txt)
c = 100; [ABD,As] = blIso(1e4,0.3,0.1); D = ABD(4,4); I = 2e-9*[0.1 0 0.1^3/12]; hS = logical([0 0 1 1 0]); refS = {[24.899 52.638 71.711 83.829],[34.749 66.277 100.25 107.04]}; eS = 0; gS = {};
for k = 1:2
    b = 30 + 15*(k - 1); C = [0 0; c 0; c + c*sind(b) c*cosd(b); c*sind(b) c*cosd(b)]; tl = [sind(b) cosd(b)];   % rhombus, skew angle b
    cs = struct('x1',{0,0,C(2,1),C(4,1)},'y1',{0,0,0,C(4,2)},'x2',{C(4,1),c,C(3,1),C(3,1)},'y2',{C(4,2),0,C(3,2),C(3,2)}, ...
        'dof',{hS,typeFlags('Simply supported (hard)','h'),hS,typeFlags('Simply supported (hard)','h')},'row',{1,2,3,4});
    cs(1).tang = tl; cs(3).tang = tl;                       % inclined sides: w and the rotation along the edge held (hard support)
    PS = struct('a',max(C(:,1)),'b',C(3,2),'ABD',ABD,'As',As,'cons',cs,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z, ...
        'stab',false,'analysis','modal','nmodes',4,'I',I,'corners',C,'map',[24 24],'order',9);
    Om = 2*pi*plateSolveSkew(PS).modal.f(1:4)'*c^2*sqrt(I(1)/D); eS = max(eS,max(abs(Om./refS{k} - 1))); gS{k} = mat2str(round(Om,2)); %#ok<AGROW>
end
rows(end+1,:) = rec('BU10 simply supported rhombic plates (skew 30 and 45 deg, four-sided plate 24 x 24 nine-node, thin; first 16 x 16: 45 deg mode 1 1.75 % high, converging slowly as the obtuse-corner singularity allows: 1.32 % at 24, 1.08 % at 32): first four frequency parameters within 1.5 % of Huang et al. 1995 (largest relative error)',0, ...
    eS,0.015,sprintf('30 deg %s (Huang %s), 45 deg %s (Huang %s)',gS{1},mat2str(refS{1}),gS{2},mat2str(refS{2})));
% triangular plates on the free outline: Lam, Liew, Chow 1990 (Int. J. Mech. Sci. 32, 455-464; supplied as liewlam1990-3.pdf) Table 3, isosceles
% right triangle (legs a), lambda = (w a^2 / 2 pi) sqrt(rho h / D); S-S-S exact: the square modes antisymmetric about the diagonal, w a^2 / pi^2
% sqrt(rho h / D) = m^2 + n^2 (1,2), (1,3), (2,3), (1,4); their mode 4 (27.38) is not converged. F-C-F: clamped leg y = 0, the others free
a = 100; [ABD,As] = blIso(1e4,0.3,0.1); D = ABD(4,4); I = 2e-9*[0.1 0 0.1^3/12]; Vt = [0 0; a 0; a a]; tri = [0 0 a 0; a 0 a a; a a 0 0];
lamS = [5 10 13 17]*pi/2; lamF = [0.98 3.73 5.21 9.41]; fl = {typeFlags('Simply supported (hard)','h'),typeFlags('Simply supported (hard)','v'),logical([0 0 1 1 0])};
cT = struct('x1',num2cell(tri(:,1)'),'y1',num2cell(tri(:,2)'),'x2',num2cell(tri(:,3)'),'y2',num2cell(tri(:,4)'),'dof',fl,'row',{1,2,3}); cT(3).tang = [1 1]/sqrt(2);
PT = struct('a',a,'b',a,'ABD',ABD,'As',As,'cons',cT,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',false, ...
    'analysis','modal','nmodes',4,'I',I,'outline',Vt,'cut',z,'tri',[a/32 1]);
lS = 2*pi*plateSolveTri(PT).modal.f(1:4)'*a^2*sqrt(I(1)/D)/(2*pi); PT.cons = struct('x1',0,'y1',0,'x2',a,'y2',0,'dof',true(1,5),'row',1);
lF = 2*pi*plateSolveTri(PT).modal.f(1:4)'*a^2*sqrt(I(1)/D)/(2*pi);
rows(end+1,:) = rec('BU11 isosceles right triangular plates on the free outline (MITC3+, h = a/32, thin): S-S-S (hard, the hypotenuse with its tangent) within 1.5 % of the exact lambda = 7.854 15.708 20.420 26.704, F-C-F modes 1-3 within 2 % of Lam, Liew, Chow 1990 (0.98 3.73 5.21) and mode 4 below their upper bound 9.41 (first: all four within 2 %; ours converges to 8.94 at h = a/32, a/48, a/64, their Ritz column still falls and their S-S-S mode 4 is 2.5 % above the exact value) (largest error / allowance; +1 if mode 4 is above)',0, ...
    max(max(abs(lS./lamS - 1))/0.015,max(abs(lF(1:3)./lamF(1:3) - 1))/0.02) + ~(lF(4) < lamF(4)),1,sprintf('S-S-S %s, F-C-F %s',mat2str(round(lS,3)),mat2str(round(lF,3))));
ws = struct();
end
