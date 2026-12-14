function [rows,ws] = v_ED(rows)
% ED. Arc-length path control of the large-deflection solve (roadmap X91, plan docs/plans/X91.md; Crisfield 1981, Riks 1979).
%   Shallow sinusoidal arch as a plate strip in cylindrical bending (aluminium of fixture A: E 70 GPa, nu 0.3, h 2 mm; span 200 mm,
%   pinned immovable ends, rise e = 3.5 r, r = h / sqrt 12; uniform pressure 0.012 MPa): exact path from the sine series (edArch,
%   own derivation, checked against Fung and Kaplan 1952, NACA TN 2840). The path has an upper and a lower limit point; the full load
%   lies on the inverted branch. Hu 1995 Fig. 4 with finite strain (DY6) passes its maximum. Tolerances fixed in the plan.
ws = struct(); fx_ = fixture('A'); Ri = fx_.Ri; h = fx_.h;
Lr = makeLaminate(isotropicMaterial('iso',70,0.3,2700),'iso',0,h); As = shearStiffness(Ri,Lr,5/6);
L = 200; b = 10; D = Ri.ABD(4,4); A = Ri.ABD(1,1); r = h/sqrt(12); e = 3.5*r; pf = 0.012;
[dc,pc,lim] = edArch(L,D,A,e);
% ED1 closed form against Fung and Kaplan 1952 (one-term symmetric snap under uniform pressure: R = (pi/4) R_sine,
% R_sine = l1 + 2 ((l1^2 - 1)/3)^(3/2), l1 = e / 2r, R = q0 L^4 / (2 pi^4 D r); their B3 term changes it by less than 1 %)
l1 = e/(2*r); pFK = pi/4*(l1 + 2*((l1^2 - 1)/3)^1.5)*2*pi^4*D*r/L^4;
rows(end+1,:) = rec('ED1 shallow sinusoidal arch (rise 3.5 r), exact sine-series path: upper limit pressure against Fung and Kaplan 1952 (NACA TN 2840, one-term symmetric snap, l1 = 1.75 < sqrt 5.5: no antisymmetric buckling)',pFK,lim(1,1),0.005, ...
    sprintf('upper limit %.6g MPa at d = %.4f mm, lower %.6g MPa at %.4f mm',lim(1,1),lim(1,2),lim(2,1),lim(2,2)));
fS = typeFlags('Simply supported (hard)','v'); fS(1) = true; fH = typeFlags('Symmetry plane','h');
cS = struct('x1',{0,L,0,0},'y1',{0,0,0,b},'x2',{0,L,L,L},'y2',{b,b,0,b},'dof',{fS,fS,fH,fH},'row',{1,2,3,4});
PG = struct('a',L,'b',b,'nx',40,'ny',2,'xs',[],'ys',[],'ABD',Ri.ABD,'As',As,'press',[pf 0 0 L b],'pts',zeros(0,7),'ipatch',zeros(0,6), ...
    'lines',zeros(0,6),'NM',zeros(6,1),'stab',true,'analysis','static','nmodes',3,'I',[0 0 0],'cons',cS);
arc = @(x) struct('on',true,'steps',20,'tol',1e-8,'maxit',30,'path','arc','w0',-e*sin(pi*x/L));   % bulge towards -z, pressure +z
x = plateSolve(PG).X(:); Q = PG; Q.nlin = arc(x); RG = plateSolve(Q);
[eG,sG] = edCompare(RG,L,pf,dc,pc,lim);
rows(end+1,:) = rec('ED2 arch on the rectangular grid (40 x 2), arc length: path against the exact one (|p - p_exact| / upper limit <= 1 %), upper limit within 0.5 %, lower within 1 % (parabola through the three steps at each), full load reached on the inverted branch, midspan d within 1 % (largest error / allowance)',0, ...
    eG,1,sG);
P9 = rmfield(PG,{'nx','ny','xs','ys'}); P9.corners = [0 0; L 0; L b; 0 b]; P9.map = [16 2]; P9.order = 9;
x9 = plateSolveSkew(P9).X(:,1); P9.nlin = arc(x9); R9 = plateSolveSkew(P9);
[e9,s9] = edCompare(R9,L,pf,dc,pc,lim);
rows(end+1,:) = rec('ED3 the same arch on a nine-node four-sided plate (16 x 2), arc length: as ED2 (largest error / allowance)',0,e9,1,s9);
Q = PG; Q.nlin = rmfield(arc(x),'path'); [~,d4] = edPath(plateSolve(Q),L);   % restated after the first run: Newton jumps the snap (no error)
rows(end+1,:) = rec('ED4 the arch under load control jumps from the upper to the inverted branch: no step between the two limit points (restated after the first run: it was expected to stop there; number of steps on the unstable branch)',0, ...
    nnz(d4 > lim(1,2) & d4 < lim(2,2)),0,sprintf('load-control midspan deflections %s mm',mat2str(round(d4,3))));
% ED5 / ED6 straight strip (stiffening, no limit point), w_lin = 4 h
q4 = 4*h*384*D/(5*L^4); Q = PG; Q.press = [q4 0 0 L b]; Q.nlin = struct('on',true,'steps',8,'tol',1e-8,'maxit',30); RL = plateSolve(Q);
Q.nlin.path = 'load'; RL2 = plateSolve(Q); Q.nlin.path = 'arc'; RA = plateSolve(Q);
rows(end+1,:) = rec('ED5 straight strip with immovable ends (w_lin = 4 h, stiffening): the arc-length path ends at the full load with max |w| equal to load control (relative difference)',0, ...
    abs(max(abs(RA.w(:)))/max(abs(RL.w(:))) - 1) + ~RA.nl.full,1e-6,sprintf('%d arc steps',numel(RA.nl.lambda) - 1));
rows(end+1,:) = rec('ED6 P.nlin.path = ''load'' is the load-control solve bit for bit (max |dw|)',0,max(abs(RL2.w(:) - RL.w(:))),0,'option off');
% ED7 refusals
Q = PG; Q.nlin = arc(x); ids = {'',''}; Q.nlin.imp = 0.1;
try, plateSolve(Q); catch ME, ids{1} = ME.identifier; end
Q.nlin = arc(x); Q.nlin.w0 = Q.nlin.w0(1:end-1);
try, plateSolve(Q); catch ME, ids{2} = ME.identifier; end
Q = PG; Q.nlin = arc(x); Q.analysis = 'transient'; Q.I = 2.7e-9*[h 0 h^3/12]; Q.trans = struct('hist','step','td',0,'T',1e-3,'dt',1e-4,'zeta',0,'probe',[L/2 b/2]);
try, plateSolve(Q); catch ME, ids{3} = ME.identifier; end
Q = PG; Q.press = [0 0 0 L b]; Q.cons(2).disp = [-0.01 0 0 0 0]; Q.nlin = arc(x);
try, plateSolve(Q); catch ME, ids{4} = ME.identifier; end
want = {'plateSolve:w0','plateSolve:w0','plateSolve:arcTransient','plateSolve:arcPrescribed'};
rows(end+1,:) = rec('ED7 refused: w0 together with an imperfection, w0 of the wrong size, arc length with the transient analysis, arc length with a prescribed (rigid edge) displacement (number of refusals missing)',0, ...
    sum(~strcmp(ids,want)),0,strjoin(ids,', '));
% ED8 readers on a path that turns back: plateAtStep by load factor (first rising part) and by step
[lam,dk] = edPath(RG,L); iu = find(diff(lam) < 0,1); lq = 0.5*lam(iu);
Rs = plateAtStep(RG,lq); dq = interp1(lam(1:iu),dk(1:iu),lq); Rk = plateAtStep(RG,iu + 3,'step');
w8 = [abs(edMidW(Rs,L) - dq)/dq, max(abs(Rk.w(:) - RG.nl.Uhist{iu + 3}(3:5:end))), ...
    max(abs(plateAtStep(RG,1e9,'step').w(:) - RG.w(:))), max(abs(plateAtStep(RG,2).w(:) - RG.nl.Uhist{iu - 1}(3:5:end))), ...
    norm(RG.nl.limit - [lam(iu) iu - 1]) + ~strcmp(RG.nl.path,'arc')];   % clamps (beyond the last step, above the first maximum), info.limit, info.path
Q = PG; Q.nlin = arc(x); Q.nlin.maxSteps = 5; R5 = plateSolve(Q); l5 = R5.nl.lambda(end);   % path stopped early: last step, load of that step
w8(end+1) = R5.nl.full + abs(R5.sumLoad(3)/(l5*pf*L*b) - 1) + abs(edMidW(R5,L) - edMidW(plateAtStep(R5,5,'step'),L)) + (numel(R5.nl.lambda) ~= 6);
rows(end+1,:) = rec('ED8 plateAtStep on the arc path: a load factor is found on the first rising part (midspan against the interpolated path), a step number gives that step, both clamped; Res.nl.limit and path; a path stopped after maxSteps = 5 reports full = false, the load of its last step and that state (largest difference)',0, ...
    max(w8),1e-12,mat2str(w8,3));
% ED9 failure load on the descending branch: max stress criterion (FI proportional to 1 / strength), strengths scaled so that FI = 1
% is crossed between two steps where the load falls; the crossing must lie between them (linear, not the power law of rising steps)
z6 = zeros(6,1); F1 = defaultFail(1); M = isotropicMaterial('iso',70,0.3,2700);
ff = plateFailureLoad(RG,plateRecover(RG,Ri,Lr,F1,z6),Ri,Lr,F1,z6); lh = ff.lamHist; j = find(diff(lh) < 0); j = j(round(end/2)) + 1;
s = (ff.FIhist(j - 1) + ff.FIhist(j))/2; for f = {'Xt','Xc','Yt','Yc','S'}, M.(f{1}) = M.(f{1})*s; end
L2 = makeLaminate(M,'iso',0,h); R2 = cltAnalyze(M,L2,z6,0,fixture('PRE').H); f2 = plateFailureLoad(RG,plateRecover(RG,R2,L2,F1,z6),R2,L2,F1,z6);
lx = lh(j-1) + (lh(j) - lh(j-1))*(1 - f2.FIhist(j-1))/(f2.FIhist(j) - f2.FIhist(j-1));
rows(end+1,:) = rec('ED9 first-ply failure load on an arc path, crossing on the falling part (arch after the upper limit, max stress, strengths scaled to cross between two falling steps): the crossing step and the linear interpolation between them (relative difference; 1 if another step crosses first)',lx, ...
    f2.lambda + (find(f2.FIhist >= 1,1) ~= j),1e-12,sprintf('steps %d-%d, load factors %.4f / %.4f',j - 1,j,lh(j-1),lh(j)));
% ED10 Hu 1995 Fig. 4 [90/0]2s with finite membrane strain (DY6, plan X90): the arc path passes the load maximum that stops load control
ln = @(N) [1 0 0 N 0 0; 2 0 0 -N 0 0]; Nf = 9500; u8 = -0.08:-0.04:-0.20;
cv = struct('on',true,'steps',40,'power',1,'tol',1e-8,'maxit',30,'imp',0.001*8*1.02,'green',true);
Q = dsHu([90 0 90 0 0 90 0 90],16,[]); Q.lines = ln(Nf); Q.nlin = cv; Q.nlin.path = 'arc'; Q.nlin.maxSteps = 45; S = plateSolve(Q);
Q.lines = ln(0.87*Nf); Q.nlin = cv; NL = dsCurve(plateSolve(Q),0.87*Nf,u8,true);
k = S.nl.limit(2); S1 = S; S1.nl.lambda = S.nl.lambda(1:k + 1); S1.nl.Uhist = S.nl.Uhist(1:k); NA = dsCurve(S1,Nf,u8,true);
nd = nnz(diff(S.nl.lambda(k + 1:min(k + 4,end))) < 0);
rows(end+1,:) = rec('ED10 Hu 1995 Fig. 4 [90/0]2s with finite membrane strain (DY6): the arc-length path passes the load maximum (within 0.5 % of the 0.877 where load control stops), at least 3 steps follow with a falling load, and up to the maximum the curve N(u) matches load control within 0.5 % at u = -0.08 ... -0.20 cm (largest error / allowance; +1 per missing falling step)',0, ...
    max([abs(S.nl.limit(1)/0.877 - 1), abs(NA./NL - 1)])/0.005 + max(3 - nd,0),1,sprintf('maximum %.4f at step %d; N %s against load control %s kN/cm; load factors after it %s',S.nl.limit(1),k,mat2str(round(NA,2)),mat2str(round(NL,2)),mat2str(round(S.nl.lambda(k + 1:end),3))));
% ED11 stage B: the Hu Fig. 4 plate as a GUI model (modelPlateSolve / modelPlateText); shear factor 5/6 (the GUI has no 0.83),
% hence 1 % on the maximum (plan stage B said 0.5 %; changed before the first run)
m = edHuModel(true); pr = modelPlateSolve(m,'static'); t = strjoin(modelPlateText(m,pr,[]),newline); lm = pr.Res.nl.limit;
m0 = edHuModel(false); m0.plate.nlin.green = false; m0.plate.distLoads{1,8} = 10; m0.plate.distLoads{2,8} = -10; t0 = strjoin(modelPlateText(m0,modelPlateSolve(m0,'static'),[]),newline);
m0.plate.nlin = rmfield(m0.plate.nlin,'arc'); t1 = strjoin(modelPlateText(m0,modelPlateSolve(m0,'static'),[]),newline);
e11 = [abs(lm(1)/0.8736 - 1)/0.01, ~contains(t,'arc-length path'), ~contains(t,sprintf('maximum load factor %.3f at step %d',lm(1),lm(2))), ...
    ~contains(t,'full load was NOT reached'), ~strcmp(regexprep(t0,'\d+\.\d+ s','# s'),regexprep(t1,'\d+\.\d+ s','# s'))];
rows(end+1,:) = rec('ED11 stage B: Hu 1995 Fig. 4 plate as a GUI model with the arc-length path: maximum within 1 % of ED10 (5/6 shear factor), the plate text names the path, the maximum load factor and its step and that the full load was not reached; with the path off the text equals the one without the setting (largest error / allowance; +1 per missing text)',0, ...
    max(e11(1),0) + sum(e11(2:end)),1,sprintf('maximum %.4f at step %d; checks %s',lm(1),lm(2),mat2str(e11,3)));
end

function m = edHuModel(arc)
% GUI model of the Hu 1995 plate (as dsHu): [90/0]2s, 101.6 mm square, w held on the edges, u, v at (0,0), v at (a,0), edge load
% 95 kN/cm on both x edges, 16 x 16 grid, large deflection with finite strain, imperfection 0.00816 mm, 40 steps; arc = the path
m = modelNew(); S = materialSchema(); j = @(p) find(strcmp({S.prop},p)) + 1; r = m.mats(1,:); r{1} = 'Hu 1995 graphite/epoxy (ED11)';
r{j('E1')} = 138; r{j('E2')} = 14.5; r{j('G12')} = 5.86; r{j('G13')} = 5.86; r{j('G23')} = 3.52; r{j('nu12')} = 0.21;
ang = [90 0 90 0 0 90 0 90]; m.mats = r; m.layers = [repmat(r(1),8,1) num2cell(ang(:)) repmat({1.02},8,1)];
[m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
a = 101.6; m.plate.a = a; m.plate.b = a; m.plate.nx = 16; m.plate.ny = 16; m.plate.p = 0;
C = @(ty,rg,xy,f) [{true,ty,rg} num2cell(xy) num2cell(logical(f))]; w = [0 0 1 0 0];
m.plate.constraints = [C('Pinned / soft SS (w only)','Left edge (x=0)',[0 0 0 a],w); C('Pinned / soft SS (w only)','Right edge (x=a)',[a 0 a a],w); ...
    C('Pinned / soft SS (w only)','Bottom edge (y=0)',[0 0 a 0],w); C('Pinned / soft SS (w only)','Top edge (y=b)',[0 a a a],w); ...
    C('Custom (use DOF flags)','Segment / point',[0 0 0 0],[1 1 0 0 0]); C('Custom (use DOF flags)','Segment / point',[a 0 a 0],[0 1 0 0 0])];
m.plate.distLoads = {true,'Edge line load (q [N/mm])','Left',0,0,0,0,9500,0,0; true,'Edge line load (q [N/mm])','Right',0,0,0,0,-9500,0,0};
m.plate.nlin = struct('on',true,'steps',40,'imp',0.00816,'green',true,'arc',arc);
end

function [err,s] = edCompare(R,L,pf,dc,pc,lim)
% path of an arc-length arch result against the exact one: largest error / allowance (path 1 % of the upper limit, upper limit 0.5 %,
% lower limit 1 %, final midspan 1 %) plus 1 when the full load was not reached
[lam,dk] = edPath(R,L); pk = lam*pf;
ePath = max(abs(pk - interp1(dc,pc,dk)))/lim(1,1);
iu = find(diff(pk) < 0,1); il = iu + find(diff(pk(iu:end)) > 0,1) - 1;
pu = edVertex(dk(iu-1:iu+1),pk(iu-1:iu+1)); pl = edVertex(dk(il-1:il+1),pk(il-1:il+1));
k2 = find(dc > lim(2,2),1); dF = interp1(pc(k2:end),dc(k2:end),pf);
e = [ePath/0.01, abs(pu/lim(1,1) - 1)/0.005, abs(pl/lim(2,1) - 1)/0.01, abs(dk(end)/dF - 1)/0.01];
err = max(e) + ~R.nl.full;
s = sprintf('path %.2f %%, limits %.4g / %.4g MPa (exact %.4g / %.4g), final d %.4f mm (exact %.4f), %d steps',100*ePath,pu,pl,lim(1,1),lim(2,1),dk(end),dF,numel(lam) - 1);
end

function [lam,dk] = edPath(R,L)
% load factors and midspan deflections (towards the chord) of every stored step, starting at 0
lam = R.nl.lambda(:)'; x = R.X(:); if size(R.X,2) == 2 && size(R.X,1) == numel(R.w), x = R.X(:,1); end
im = abs(x - L/2) < 1e-9; dk = [0 cellfun(@(U) mean(U(find(im)*5 - 2)),R.nl.Uhist)];
end

function w = edMidW(R,L)
% midspan deflection of a result
x = R.X(:); if size(R.X,2) == 2 && size(R.X,1) == numel(R.w), x = R.X(:,1); end
w = mean(R.w(abs(x - L/2) < 1e-9));
end

function pv = edVertex(d,p)
% extreme value of the parabola through three points
c = polyfit(d,p,2); pv = polyval(c,-c(2)/(2*c(1)));
end
