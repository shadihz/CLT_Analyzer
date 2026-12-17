function [rows,ws] = v_EG(rows)
% EG. double-double (DD) laminates [+-Phi/+-Psi] repeated: Minak's checks of Tsai's claims (plan docs/plans/DD.md, inputs and printed
%   numbers docs/presentation/cases/minak_dd.md, slide numbers there) and the LamSearch DD worked example (user manual v1.0 section 8).
%   T300/5208 (library row = Minak slide 7), Tsai-Wu F12* = -0.5. "Printed digits" rows: max |ours - printed| / half a unit of the
%   printed last digit, <= 1 means ours rounds to the printed value.
ws = struct(); M = libraryMaterial('T300/5208 carbon/epoxy'); F = defaultFail(4);
rows = eg1(rows,M); rows = eg4(rows,M); rows = eg5(rows,M); rows = eg7(rows,M); rows = eg9(rows,M,F); rows = eg11(rows,M,F);
end

function rows = eg1(rows,M)
% EG1 invariants (slide 21), EG2 Trace of five layups (slide 22), EG3 Trace percentages of [+-0/+-60] (slide 24)
Q = egQ(M); U1 = (3*Q(1,1) + 3*Q(2,2) + 2*Q(1,2) + 4*Q(3,3))/8; U5 = (Q(1,1) + Q(2,2) - 2*Q(1,2) + 4*Q(3,3))/8; Tr = Q(1,1) + Q(2,2) + 2*Q(3,3);
d = egDig([Tr U1/Tr U5/Tr Q(1,1)/Tr],[206.5 0.370 0.130 0.880],[0.1 1e-3 1e-3 1e-3]);
rows(end+1,:) = rec('EG1 DD Trace and universal invariants of T300/5208 (Minak slide 21: Tr 206.5 GPa, U1* 0.370, U5* 0.130, Q11/Tr 0.880; printed digits)',0,d,1,'Minak DD slide 21');
lam = {{0,1},{[0 45 -45 90],[1 1 1 1]/4},{[0 45 -45 90],[5 1 1 1]/8},{[0 0 60 -60],[1 1 1 1]/4},{[20 -20 66 -66],[1 1 1 1]/4}};
ref = [181.8 10.3 14.3 206.5; 76.4 76.4 53.8 206.5; 129.1 43.4 34.0 206.5; 102.7 59.9 44.0 206.5; 81.2 72.9 52.4 206.5]; got = ref;
for k = 1:5, A = egAstar(M,lam{k}{:}); got(k,:) = [A(1,1) A(2,2) 2*A(3,3) A(1,1)+A(2,2)+2*A(3,3)]; end
use = true(5,4); use(4,3) = false;                % printed 44.0 is a slip: its own row sum 206.5 and slide 24 (A66* 10.6 % of Tr) give 43.9
rows(end+1,:) = rec('EG2 DD Trace = A11* + A22* + 2 A66* for UD, QI, hard quad [0_5/+-45/90], [+-0/+-60], [+-20/+-66] (Minak slide 22, 19 of 20 values; printed digits)',0, ...
    egDig(got(use),ref(use),0.1),1.02,sprintf('Minak DD slide 22 (hard quad = [0_5/+-45/90] of slide 12; 50/40/10 gives A11* 114.6); [+-0/+-60] 2A66* %.2f, printed 44.0; tolerance 1.02: hard quad 2A66* %.3f printed 34.0 (a rounding tie)',got(4,3),got(3,3)));
A = egAstar(M,[0 0 60 -60],[1 1 1 1]/4); a = inv(A); p = 100*[A(1,1) A(2,2) A(3,3) A(1,2) 1/a(1,1)]/Tr;
rows(end+1,:) = rec('EG3 DD [+-0/+-60] stiffness as % of Trace: A11*, A22*, A66*, A12*, E1 = 49.7, 29.0, 10.6, 8.6, 47.2 % (Minak slide 24; printed digits)',0, ...
    egDig(p,[49.7 29.0 10.6 8.6 47.2],0.1),1,sprintf('Minak DD slide 24; Tsai T700 (50, 29, 10.4, 9.0, 47 %%) within %.2f points',max(abs(p - [50 29 10.4 9.0 47]))));
end

function rows = eg4(rows,M)
% EG4 equivalent DD from the lamination parameters of a quad (slides 11-12), EG5 Tsai's fuselage zones (slide 42)
fq = [[25 50 25; 10 80 10]/100; [3 8 4]/15; [50 40 10; 62.5 25 12.5]/100]; ref = [22.5 67.5; 31.7 58.3; 26.1 69.1; NaN NaN; NaN NaN]; got = ref; e = 0;
for k = 1:5
    a = ddEquivalent(fq(k,1) - fq(k,3),fq(k,1) + fq(k,3) - fq(k,2));
    if ~isempty(a), got(k,:) = a; e = max(e,norm(egAstar(M,[a(1) -a(1) a(2) -a(2)],[1 1 1 1]/4) - egAstar(M,[0 45 -45 90],[fq(k,1) fq(k,2)/2 fq(k,2)/2 fq(k,3)]))); end
end
ok = isequal(isnan(got),isnan(ref)) && egDig(got(1:3,:),ref(1:3,:),0.1) <= 1 && e < 1e-10;
rows(end+1,:) = rec('EG4 DD equivalent to a quad from V1, V2: QI [+-22.5/+-67.5], soft 10/80/10 [+-31.7/+-58.3], zone 1 3/8/4 (printed 20/53/27 %) [+-26.1/+-69.1] with equal A*, none for the hard quads 50/40/10 and [0_5/+-45/90] (Minak slide 12; 1 = all)',1,double(ok),0,'Minak DD slide 12');
z = [3 8 4; 4 8 4; 4 10 3; 5 8 4; 9 12 6; 8 16 8; 13 16 10; 8 10 8; 9 12 7; 24 24 25]; zr = [26 69; 22 63; 22 62; 19 66; 20 71; 22 63; 19 70; 18 66; 19.5 69.5; 16 67]; zg = zr;
d = zeros(10,1);
for k = 1:10
    f = z(k,:)/sum(z(k,:)); zg(k,:) = ddEquivalent(f(1) - f(3),f(1) + f(3) - f(2));
    d(k) = max(max(abs(egAstar(M,[zr(k,1) -zr(k,1) zr(k,2) -zr(k,2)],[1 1 1 1]/4) - egAstar(M,[0 45 -45 90],[f(1) f(2)/2 f(2)/2 f(3)]))))/206.5;
end
rows(end+1,:) = rec('EG5 Tsai''s fuselage zones (slide 42): his printed DD has the quad''s A* within 1 % of Trace in 3 of 10 zones (1, 3, 4); the others differ by 2.8-6.0 % (count of zones within 1 %)',3,sum(d < 0.01),0, ...
    sprintf('finding of plan DD (regression of the count); exact V1, V2 equivalents: %s',sprintf('%.1f/%.1f ',zg')));
end

function rows = eg5(rows,M)
% EG6 stacking order inside the block (slide 16), EG7 / EG8 homogenization without symmetry (slide 35)
P = perms([20 -20 66 -66]); got = zeros(3,3); n = [1 4 8];
for k = 1:3
    s = zeros(24,2);
    for j = 1:24, [~,B,D] = egStar(M,repmat(P(j,:),1,n(k))); s(j,:) = [D(1,1) max(abs(B(:)))]; end
    got(k,:) = [min(s(:,1)) max(s(:,1)) max(s(:,2))];
end
rows(end+1,:) = rec('EG6 DD [+-20/+-66], 24 orders of the block, 1 / 4 / 8 repeats: D11* range and largest |B*| (Minak slide 16, 9 values in GPa; printed digits)',0, ...
    egDig(got,[33.0 129.4 32.1; 78.2 84.2 8.0; 80.5 82.0 4.0],0.1),1,'Minak DD slide 16');
dd = zeros(5,3); qi = zeros(5,1);
for k = 1:5
    m = 2^(k-1); [A,B,D] = egStar(M,repmat([20 -20 66 -66],1,m)); dd(k,:) = [100*[max(abs(D(:) - A(:))) max(abs(B(:)))]/A(1,1), abs(D(1,1) - A(1,1))/A(1,1)];
    q = repmat([0 45 -45 90],1,m); [A,~,D] = egStar(M,[q fliplr(q)]); qi(k) = 100*max(abs(D(:) - A(:)))/A(1,1);
end
rows(end+1,:) = rec('EG7 DD homogenization: [+-20/+-66]_n D* error and B* coupling (4-64 plies), symmetric QI D* error (8-128 plies) (Minak slide 35, 15 values in %; printed digits)',0, ...
    egDig([dd(:,1:2) qi],[20.0 39.6 68.0; 5.0 19.8 32.8; 1.3 9.9 16.1; 0.3 4.9 8.0; 0.1 2.5 4.0],0.1),1,'Minak DD slide 35 (laminates and metric max|D*-A*|/A11*, max|B*|/A11* identified by reproduction)');
rows(end+1,:) = rec('EG8 DD [+-20/+-66]_n: D11* = A11* at every n, the D* error of slide 35 is all D16*, D26* (max relative |D11* - A11*|)',0,max(dd(:,3)),1e-12,'finding of plan DD');
end

function rows = eg7(rows,M)
% EG9 cure cool-down warp (slide 35: "can warp after cure until about 32 plies"), EG10 sign of the hoop CTE (slide 49)
H = defaultEnv(); H.on = true; H.Tsf = 177; H.T = 22; k = zeros(5,1);
for j = 1:5, R = cltAnalyze(M,makeLaminate(M,1,repmat([20 -20 66 -66],1,2^(j-1)),0.125),zeros(6,1),0,H); k(j) = norm(R.kap); end
q = [0 45 -45 90]; R = cltAnalyze(M,makeLaminate(M,1,[q fliplr(q)],0.125),zeros(6,1),0,H);
r = k(1:4)./k(2:5)/4 - 1;                                                % 1/n^2 holds asymptotically (B A^-1 B correction ~ 1/n^2)
rows(end+1,:) = rec('EG9 DD cool-down 177 -> 22 C: [+-20/+-66]_n warps (|kappa|: kappa_x, kappa_y from B11, B22, and kappa_xy) falling as 1/n^2: |kappa(8)/kappa(16)/4 - 1| (32 to 64 plies); symmetric QI stays flat',0, ...
    max(abs(r(4)),max(abs(R.kap))*1e6),0.01,sprintf('Minak DD slide 35 (qualitative); |kappa| 1/m at 4-64 plies: %s; kappa(n)/kappa(2n)/4 - 1: %s',sprintf('%.3g ',1e3*k),sprintf('%.3f ',r)));
a60 = egCte(M,60); a30 = egCte(M,30);
rows(end+1,:) = rec('EG10 DD shrink-fit skins (slide 49): hoop (y) CTE of [+-60] negative, of [+-30] positive (1 = both)',1,double(a60(2) < 0 && a30(2) > 0),0, ...
    sprintf('Minak DD slide 49; alpha_y [+-60] %.2f, [+-30] %.2f 1e-6/K',1e6*a60(2),1e6*a30(2)));
end

function rows = eg9(rows,M,F)
% EG11 seven normalised loads at 100 MPa average stress (slides 30-32), EG12 single loads (slide 33); N = sigma h, h = 0.5 mm
S = 100*[1 0 0; -1 0 0; 0 0 1; 1 .5 0; 1 0 .5; 0 .5 1; 0 1 0]*0.5; G = egGrid(M,S,F,2.5); [rd,i] = max(G(:,3));
[rq,iq,Q] = egQuads(M,S,F); rqi = min(firstPlyRatio(M,1,[0 45 -45 90],[1 1 1 1]/4,egL(S),F,0.5));
ok = isequal(G(i,1:2),[27.5 60]) && isequal(Q(iq,:),[3 10 3]);
rows(end+1,:) = rec('EG11 DD vs quad, seven loads at 100 MPa: best DD [+-27.5/+-60] R 2.07, best 16-ply quad 3/10/3 (19/63/19 %) 2.04, QI 1.80 (Minak slide 32; printed digits, 4 = laminates differ)',0, ...
    egDig([rd rq rqi],[2.07 2.04 1.80],0.01) + 4*~ok,1,sprintf('Minak DD slide 32; ours [+-%g/+-%g] %.3f, quad %d/%d/%d %.3f, QI %.3f',G(i,1:2),rd,Q(iq,:),rq,rqi));
ratio = zeros(1,6);
for j = 1:6, Gj = egGrid(M,S(j,:),F,2.5); ratio(j) = max(Gj(:,3))/egQuads(M,S(j,:),F); end
rows(end+1,:) = rec('EG12 DD / best 16-ply quad, one load at a time: tension 1.01, compression 0.88, shear 1.00, biaxial 1.06, tension + shear 1.25, biaxial + shear 1.12 (Minak slide 33; printed digits)',0, ...
    egDig(ratio,[1.01 0.88 1.00 1.06 1.25 1.12],0.01),1,sprintf('Minak DD slide 33 (combined loads read as L5, L6); ours %s',sprintf('%.3f ',ratio)));
rows = eg16(rows,M,F,S,rd);
end

function rows = eg11(rows,M,F)
% EG13 LamSearch DD worked example: 5 main + 44 random load cases (seed 1, the page's own generator), strength at 4 plies
N = lamSearchCases();
G = egGrid(M,N,F,1); [rd,i] = max(G(:,3)); fq = (0:2:100)/100; best = [0 0 0 0];
for a = fq(fq >= 0.1)
    for b = fq(fq >= 0.1 & fq <= 0.9 - a + 1e-9)
        r = min(firstPlyRatio(M,1,[0 45 -45 90],[a b/2 b/2 1-a-b],egL(N),F,0.5)); if r > best(1), best = [r a b 1-a-b]; end
    end
end
ok = isequal(G(i,1:2),[0 51]) && max(abs(100*best(2:4) - [50 40 10])) < 1e-6;
rows(end+1,:) = rec('EG13 LamSearch DD worked example (T300/5208, 49 load cases, field quad step 2 %): strongest DD [+-0/+-51] R4 0.624, best field quad 50/40/10 R4 0.626 (manual section 8; printed digits, 4 = laminates differ)',0, ...
    egDig([rd best(1)],[0.624 0.626],1e-3) + 4*~ok,1,sprintf('LamSearch DD v1.0; ours [+-%g/+-%g] %.4f, quad %.0f/%.0f/%.0f %.4f',G(i,1:2),rd,100*best(2:4),best(1)));
rows = eg14(rows,M,F); rows = eg15(rows,M,F,N); rows = eg17(rows,M);
end

function rows = eg17(rows,M)
% EG17 lamR (superposed unit loads, one stacked failCalc) = failAll on the laminate itself, criteria 1-5, a combined load per case
ang = [0 45 -45 90 30 -60]; fr = [3 2 2 1 1 1]/10; N = [120 -40 35; -60 80 -25]; e = 0;
L = makeLaminate(M,1,[ang fliplr(ang)],[fr fliplr(fr)]*1.5);
for c = 1:5
    F = defaultFail(c); r = firstPlyRatio(M,1,ang,fr,egL(N),F,3);
    for k = 1:2, Fa = failAll(cltAnalyze(M,L,[N(k,:) 0 0 0]',0,defaultEnv()),F); e = max(e,abs(r(k)/min(Fa.SR(:,c)) - 1)); end
end
rows(end+1,:) = rec('EG17 helper lamR (unit loads superposed, one stacked failCalc) equals failAll on the symmetric laminate, criteria 1-5, two combined loads (max |relative difference|)',0,e,1e-10,'internal check of plan DD helper (mutation lever)');
end

function rows = eg14(rows,M,F)
% EG14 lighter than quad (slide 37): Ny = Nx/2, SF 1.5; DD in 4-ply steps (2.5 deg grid), QI in 8-ply steps; quad by layupOptimise
Nx = [100 250 500 1000 2000]; t = zeros(5,3); opt = struct('objective','minplies','plies',[4 120],'min10',true,'sf',1.5,'t',0.125);
for k = 1:5
    N = [Nx(k) Nx(k)/2 0]; G = egGrid(M,N,F,2.5); rq = firstPlyRatio(M,1,[0 45 -45 90],[1 1 1 1]/4,egL(N),F,0.5);
    O = layupOptimise(M,1,struct('a',500,'b',500),[N 0 0 0]',defaultEnv(),F,opt);
    t(k,:) = 0.125*[4*ceil(1.5/max(G(:,3))) 8*ceil(0.75/rq - 1e-9) O.plies];
end
rows(end+1,:) = rec('EG14 DD lighter than QI (slide 37, Ny = Nx/2, SF 1.5): DD 0.50 / 1.00 / 2.00 / 3.50 / 7.00 mm, QI 1 / 2 / 3 / 5 / 10 mm at Nx 100-2000 N/mm (printed digits)',0, ...
    egDig(t(:,1:2),[0.5 1; 1 2; 2 3; 3.5 5; 7 10],0.01),1,sprintf('Minak DD slide 37; tailored quad (layupOptimise, 4-ply steps, 10 %% rule) %s mm, Minak''s 1.00 1.25 2.00 4.00 7.75',sprintf('%.2f ',t(:,3))));
end

function rows = eg15(rows,M,F,N)
% EG15 LamSearch with buckling (500 x 150 mm, simply supported, the five main cases, SF 1.5, 5 deg grid): thinnest DD [+-40/+-65],
% 24 plies; buckling of the homogenized laminate (D = A* h^3/12) by galerkinBuckling, checked by the plate FE (FSDT, shear stiff)
v = 0:5:90; best = [Inf 0 0];
for p = v
    for q = v(v >= p)
        r = min(firstPlyRatio(M,1,[p -p q -q],[1 1 1 1]/4,egL(N),F,0.5)); n = max(4*1.5/r,4*(1.5/egBuck(M,[p q],N(1:5,:)))^(1/3));
        if n < best(1), best = [n p q]; end
    end
end
A = egAstar(M,[40 -40 65 -65],[1 1 1 1]/4)*1e3*3; D = A*9/12; lg = galerkinBuckling([D(1,1) D(1,2)+2*D(3,3) D(2,2)],500,150,[-1 0 0],8);
lr = modelPlateSolve(ddPlate(repmat([40 -40 65 -65],1,6),0.125,{}),'buckle').eig.val(1);
lh = modelPlateSolve(ddPlate(repmat([40 -40 65 -65],1,96),0.125/16,{}),'buckle').eig.val(1);
ok = isequal(best(2:3),[40 65]) && 4*ceil(best(1)/4) == 24;
rows(end+1,:) = rec('EG15 LamSearch with buckling: thinnest DD [+-40/+-65], 24 plies; plate FE of the homogenized 3 mm laminate under Nx = Galerkin (|relative difference|, 4 = laminate or plies differ)',0, ...
    abs(lh/lg - 1) + 4*~ok,0.01,sprintf('LamSearch DD v1.0 section 8; ours [+-%g/+-%g] %.2f plies; Nx: real [+-40/+-65]6T stack / homogenized %.4f (B, D16, D26)',best(2:3),best(1),lr/lh));
end

function rows = eg16(rows,M,F,S,rh)
% EG16 the real (unsymmetric) stack [+-27.5/+-60]_n under the seven loads of slide 30, free laminate (M = 0): first-ply ratio below the
% homogenized one (which slides 32 and LamSearch use), the deficit falling as 1/n like B*
n = [8 16 32 64]; d = zeros(size(n));
for k = 1:numel(n)
    L = makeLaminate(M,1,repmat([27.5 -27.5 60 -60],1,n(k)),0.125); r = Inf;
    for j = 1:size(S,1), Fa = failAll(cltAnalyze(M,L,[S(j,:)*n(k) 0 0 0]',0,defaultEnv()),F); r = min(r,min(Fa.SR(:,F.crit))); end
    d(k) = 1 - r/rh;
end
rows(end+1,:) = rec('EG16 DD real stack [+-27.5/+-60]_n (free, M = 0), seven loads of slide 30: first-ply ratio below the homogenized 2.074, deficit x n constant (|d(32) 32 / (d(64) 64) - 1|)',0, ...
    abs(d(3)*32/(d(4)*64) - 1),0.02,sprintf('finding of plan DD: deficit at 32 / 64 / 128 / 256 plies %s %% (the symmetric 32-ply quad keeps its homogenized 2.041)',sprintf('%.1f ',100*d)));
end

function lam = egBuck(M,ang,N)
% worst buckling factor at 4 plies (h 0.5 mm) of the homogenized DD [+-ang(1)/+-ang(2)], 500 x 150 mm (LamSearch DD section 7.6)
A = egAstar(M,[ang(1) -ang(1) ang(2) -ang(2)],[1 1 1 1]/4)*1e3*0.5; D = A*0.5^2/12; lam = Inf;
for k = 1:size(N,1), lam = min(lam,galerkinBuckling([D(1,1) D(1,2)+2*D(3,3) D(2,2)],500,150,N(k,:),6)); end
end

% ---- helpers of this group ----
function d = egDig(got,ref,unit)
d = max(abs(got(:) - ref(:))./(unit(:)/2));
end

function Q = egQ(M)
n21 = M.nu12*M.E2/M.E1; c = 1 - M.nu12*n21; Q = [M.E1 M.nu12*M.E2 0; M.nu12*M.E2 M.E2 0; 0 0 M.G12*c]/c;
end

function A = egAstar(M,ang,frac)
% homogenized A* (GPa) of plies at ang with thickness fractions frac (symmetric stack of total thickness 1 mm)
ok = frac > 0; ang = ang(ok); frac = frac(ok);
L = makeLaminate(M,1,[ang fliplr(ang)],[frac fliplr(frac)]/2); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv()); A = R.A/1e3;
end

function [A,B,D] = egStar(M,ang)
L = makeLaminate(M,1,ang,0.125); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv()); h = 0.125*numel(ang);
A = R.A/h/1e3; B = 2*R.B/h^2/1e3; D = 12*R.D/h^3/1e3;
end

function a = egCte(M,th)
H = defaultEnv(); H.on = true; R = cltAnalyze(M,makeLaminate(M,1,[th -th -th th],0.125),zeros(6,1),0,H); a = R.alphaLam;
end

function [r,i,Q] = egQuads(M,S,F)
% best balanced 16-ply quad (counts of 0, +-45 in pairs, 90) for the loads S, homogenized
Q = zeros(0,3);
for n0 = 0:16, for n45 = 0:2:16-n0, Q(end+1,:) = [n0 n45 16-n0-n45]; end, end %#ok<AGROW>
v = zeros(size(Q,1),1);
for k = 1:numel(v), v(k) = min(firstPlyRatio(M,1,[0 45 -45 90],[Q(k,1) Q(k,2)/2 Q(k,2)/2 Q(k,3)]/16,egL(S),F,0.5)); end
[r,i] = max(v);
end

function L = egL(N)
L = [N zeros(size(N,1),3)]';                                                   % rows [Nx Ny Nxy] -> 6 x K load columns
end

function G = egGrid(M,N,F,step)
% DD map on 4 plies: rows [Phi Psi R4 lambda4 plies case] (study/ddSearch, no refinement)
D = ddSearch(M,1,[],egL(N),defaultEnv(),F,struct('step',step,'refine',false)); G = D.map;
end
