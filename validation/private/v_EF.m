function [rows,ws] = v_EF(rows)
% EF. Bifurcation detection and branch switching on the large-deflection path (roadmap X102, plan docs/plans/X102.md; eigenvector
%   injection, Wagner and Wriggers 1988). Arches as plate strips in cylindrical bending (the ED arch: aluminium E 70 GPa, nu 0.3,
%   h 2 mm, span 200 mm, pinned immovable ends) with a rise of 6 r: the sinusoidal arch against its exact antisymmetric branch (efArch,
%   own derivation) and Fung and Kaplan 1952, the circular arch against Pi, Bradford, Uy 2002 Eq. (50); Hu 1995 Fig. 4 [90/0]2s without
%   imperfection against Hu and the linear buckling load. Tolerances fixed in the plan.
ws = struct(); fx_ = fixture('A'); Ri = fx_.Ri; h = fx_.h;
Lr = makeLaminate(isotropicMaterial('iso',70,0.3,2700),'iso',0,h); As = shearStiffness(Ri,Lr,5/6);
L = 200; b = 10; D = Ri.ABD(4,4); A = Ri.ABD(1,1); r = h/sqrt(12); e = 6*r; pf = 0.04; X = efArch(L,D,A,e,pf);
% EF1 closed form against Fung and Kaplan 1952 (NACA TN 2840, eqs. (29), (54), (55): R_cr = 0.995 (pi / 4) (R_cr)_sine,
% (R_cr)_sine = l1 + 3 sqrt(l1^2 - 4) in the sign convention of row ED1 (their eq. (29) measures B1 the other way), R = q L^4 / (2 pi^4 D r))
l1 = e/(2*r); pFK = 0.995*pi/4*(l1 + 3*sqrt(l1^2 - 4))*2*pi^4*D*r/L^4;
rows(end+1,:) = rec('EF1 shallow sinusoidal arch (rise 6 r, l1 = 3 > sqrt 5.5), exact sine series: antisymmetric bifurcation pressure against Fung and Kaplan 1952 (NACA TN 2840, eq. (55), full series factor 0.995)',pFK,X.pb,0.005, ...
    sprintf('bifurcation %.6g MPa, branch back on the symmetric path at %.6g MPa; symmetric limits %.6g / %.6g MPa',X.pb,X.pr,X.lim(1,1),X.lim(2,1)));
fS = typeFlags('Simply supported (hard)','v'); fS(1) = true; fH = typeFlags('Symmetry plane','h');
cS = struct('x1',{0,L,0,0},'y1',{0,0,0,b},'x2',{0,L,L,L},'y2',{b,b,0,b},'dof',{fS,fS,fH,fH},'row',{1,2,3,4});
PG = struct('a',L,'b',b,'nx',40,'ny',2,'xs',[],'ys',[],'ABD',Ri.ABD,'As',As,'press',[pf 0 0 L b],'pts',zeros(0,7),'ipatch',zeros(0,6), ...
    'lines',zeros(0,6),'NM',zeros(6,1),'stab',true,'analysis','static','nmodes',3,'I',[0 0 0],'cons',cS);
nl = @(w0,br) struct('on',true,'steps',20,'tol',1e-8,'maxit',30,'path','arc','w0',w0,'branch',br);
x = plateSolve(PG).X(:); Q = PG; Q.nlin = nl(-e*sin(pi*x/L),'detect'); R2 = plateSolve(Q);
[lam,dk] = edPath(R2,L); k = R2.nl.limit(2) + 1; c = polyfit(dk(k-1:k+1),pf*lam(k-1:k+1),2); pu = polyval(c,-c(2)/(2*c(1)));
c2 = efCrit(R2); a2 = max(abs(efA2(R2,L)));
Q1 = Q; Q1.press(1) = 0.012; Q1.nlin.w0 = Q1.nlin.w0*3.5/6; R1 = plateSolve(Q1); c1 = efCrit(R1);   % the ED arch (rise 3.5 r): two limit points, no bifurcation
e1 = size(c1,1) ~= 2 || any(c1(:,3) ~= 1) || ~isempty(R1.nl.phi);
e2 = [abs(c2(1,1)*pf/X.pb - 1)/0.005, c2(1,3) ~= 2, abs(pu/X.lim(1,1) - 1)/0.005, a2/(0.01*e)];
rows(end+1,:) = rec('EF2 the arch on the grid (40 x 2), arc length, ''detect'': the first critical point is a bifurcation at the exact pressure (0.5 %), the path stays symmetric (|a2| below 1 % of the rise) and passes the symmetric limit (parabola through three steps, 0.5 %); the ED arch (rise 3.5 r) gives its two limit points and no eigenvector (largest error / allowance; +1 for a wrong type or count)',0, ...
    max(e2([1 3 4])) + e2(2) + e1,1,sprintf('ED arch critical points %s; critical points [load factor step type mu] %s; symmetric limit %.6g MPa (exact %.6g); max |a2| %.2g mm',mat2str(c1,4),mat2str(c2,4),pu,X.lim(1,1),a2));
Q.nlin.branch = 'switch'; R3 = plateSolve(Q); [e3,s3] = efLoop(R3,L,pf,X);
rows(end+1,:) = rec('EF3 the arch on the grid, ''switch'': the path leaves at the bifurcation (0.5 %), follows the exact antisymmetric branch (|p - p_exact| / p_b 1 %; the points (midspan d, |a2| at the quarter points) within 2 % of the exact curve, both scaled by their range; restated after the first run: |a2| was compared at the same d, which the square-root ends of the branch magnify), meets the symmetric path again at the exact pressure (1 %) and ends at the full load on the inverted branch (midspan 1 %) (largest error / allowance)',0, ...
    e3,1,s3);
P9 = rmfield(PG,{'nx','ny','xs','ys'}); P9.corners = [0 0; L 0; L b; 0 b]; P9.map = [16 2]; P9.order = 9;
x9 = plateSolveSkew(P9).X(:,1); P9.nlin = nl(-e*sin(pi*x9/L),'switch'); P9.nlin.tol = 1e-6;   % 1e-8 is below the round-off of this mesh at small loads (also without the option)
[e4,s4] = efLoop(plateSolveSkew(P9),L,pf,X);
rows(end+1,:) = rec('EF4 the same arch on a nine-node four-sided plate (16 x 2, tolerance 1e-6), ''switch'': as EF3 (largest error / allowance)',0,e4,1,s4);
% EF5 circular arch with the same span and rise, lambda_s = S^2 / (4 r R) = 12 (Pi, Bradford, Uy 2002, Int. J. Solids Struct. 39,
% Eq. (50); radial load there, vertical here: Theta^2 / 2 = 0.1 %)
Rc = ((L/2)^2 + e^2)/(2*e); Th = asin(L/2/Rc); S = 2*Rc*Th; ls = S^2/(4*r*Rc); NP = pi^2*D/(S/2)^2;
nPi = (9 + sqrt((2*pi^2 + 6)^2 - 12*(2*pi^2 + 15)*pi^4/ls^2))/(2*pi^2 + 15);
Q = PG; Q.nlin = nl(-(sqrt(Rc^2 - (x - L/2).^2) - Rc + e),'switch'); Q.nlin.maxSteps = 40; R5 = plateSolve(Q); c5 = efCrit(R5);
k5 = efFirstSwitch(R5); dl5 = diff(R5.nl.lambda(k5 + 1:min(k5 + 4,end)));
e5 = [abs(c5(1,1)*pf*Rc/NP/nPi - 1)/0.01, c5(1,3) ~= 2, any(dl5 >= 0) || isempty(dl5)];
rows(end+1,:) = rec('EF5 shallow circular arch (rise 6 r, lambda_s = 12, 2 Theta = 7.9 deg), ''switch'': antisymmetric bifurcation q R / N_P against Pi, Bradford, Uy 2002 Eq. (50) (1 %), and the load falls on the switched branch (their type 4) (error / allowance; +1 for a wrong type or a rising step)',0, ...
    e5(1) + e5(2) + e5(3),1,sprintf('q R / N_P = %.4f (Pi %.4f, lambda_s %.2f); load factors after the switch %s',c5(1,1)*pf*Rc/NP,nPi,ls,mat2str(round(R5.nl.lambda(k5 + 1:min(k5 + 5,end)),4))));
% EF6 / EF7 Hu 1995 Fig. 4 [90/0]2s (DS8 without the imperfection): bifurcation = linear buckling load, postbuckling against Hu
ln = @(N) [1 0 0 N 0 0; 2 0 0 -N 0 0]; Nf = 9500; u8 = -0.08:-0.04:-0.20; N8 = [48.0 69.0 80.6 92.0]; a90 = [90 0 90 0 0 90 0 90];
Qb = dsHu(a90,16,[]); Qb.lines = ln(1); Qb.analysis = 'buckle'; Qb.nmodes = 1; Ncr = plateSolve(Qb).buck.lambda(1);
cv = struct('on',true,'steps',40,'power',1,'tol',1e-8,'maxit',30);
Q = dsHu(a90,16,[]); Q.lines = ln(Nf); Q.nlin = cv; Q.nlin.path = 'arc'; Q.nlin.branch = 'switch'; R6 = plateSolve(Q); c6 = efCrit(R6);
Q.nlin = cv; Q.nlin.imp = 0.001*8*1.02; NI = dsCurve(plateSolve(Q),Nf,u8,true); NS = dsCurve(R6,Nf,u8,true);
e6 = [abs(c6(1,1)*Nf/Ncr - 1)/0.001, c6(1,3) ~= 2, max(abs(NS./N8 - 1))/0.05, max(abs(NS(2:end)./NI(2:end) - 1))/0.01, ~R6.nl.full];
rows(end+1,:) = rec('EF6 Hu 1995 Fig. 4 [90/0]2s without imperfection, arc length, ''switch'': bifurcation at the linear buckling load of the same grid (0.1 %), N at u_x (loaded corner) = -0.08 ... -0.20 cm against Hu (5 %, the DS8 allowance) and after buckling against the imperfect plate (0.001 h, 1 %), full load reached (largest error / allowance; +1 for a wrong type or the full load missed)',0, ...
    max(e6([1 3 4])) + e6(2) + e6(5),1,sprintf('bifurcation %.2f kN/cm (linear buckling %.2f); N %s kN/cm, imperfect %s, Hu %s',c6(1,1)*Nf/100,Ncr/100,mat2str(round(NS,2)),mat2str(round(NI,2)),mat2str(N8)));
Q.nlin = cv; Q.nlin.branch = 'detect'; lastwarn(''); RL = plateSolve(Q); [wm,wid] = lastwarn; cL = efCrit(RL); ids = {'',''};
Q.nlin.branch = 'switch'; try, plateSolve(Q); catch ME, ids{1} = ME.identifier; end
Q.nlin.branch = 'maybe'; try, plateSolve(Q); catch ME, ids{2} = ME.identifier; end
Q.nlin = cv; Q.lines = ln(0.5*Nf); R0 = plateSolve(Q); Q.nlin.branch = 'off'; Rf = plateSolve(Q);
e7 = [abs(cL(1,1)*Nf/Ncr - 1)/0.005, ~strcmp(wid,'plateSolve:passedBifurcation') || ~contains(wm,sprintf('%.4g',RL.nl.crit(1,1))), ~isequal(ids,{'plateSolve:branchLoad','plateSolve:branch'}), ~isequaln(R0,Rf)];
rows(end+1,:) = rec('EF7 load control: ''detect'' on the perfect Hu plate finds the bifurcation (0.5 % of the linear buckling load) and warns plateSolve:passedBifurcation with its load factor; ''switch'' with load control and an unknown value are refused; branch ''off'' equals no option bit for bit (largest error / allowance; +1 per failed check)',0, ...
    e7(1) + sum(e7(2:end)),1,sprintf('critical points %s; warning %s; refusals %s',mat2str(cL,4),wid,strjoin(ids,', ')));
% EF8 Hu 1995 Fig. 4 with finite strain (the ED10 model): the load maximum is listed as a limit point; the later turns are recorded
Q = dsHu(a90,16,[]); Q.lines = ln(Nf); Q.nlin = struct('on',true,'steps',40,'power',1,'tol',1e-8,'maxit',30,'imp',0.001*8*1.02,'green',true, ...
    'path','arc','maxSteps',60,'branch','detect'); R8 = plateSolve(Q); c8 = efCrit(R8); i8 = find(c8(:,3) == 1,1); if isempty(i8), i8 = 1; end
% restated after the first run: the reference was ED10's 0.8736, the load factor of the highest stored step, not the maximum itself.
% Now load control brackets the located maximum: it converges to 0.999 of it and stops below 1.001 of it (X86: it stops at 0.877)
lc = c8(i8,1); ok8 = [true false]; f8 = [0.999 1.001]; Q.nlin = rmfield(Q.nlin,{'path','maxSteps','branch'});
for j = 1:2, Q.lines = ln(f8(j)*lc*Nf); try, plateSolve(Q); catch, ok8(j) = ~ok8(j); end, end
rows(end+1,:) = rec('EF8 Hu 1995 Fig. 4 with finite membrane strain (ED10), ''detect'': the first limit point in the list is the load maximum: load control converges to 0.999 of it and stops below 1.001 of it (failed brackets); the other critical points are recorded (x102.source.txt) (restated after the first run: the reference was the highest step 0.8736)',0, ...
    nnz(~ok8),0,sprintf('maximum %.5f (highest step %.5f); critical points [load factor step type mu |phi''F|] %s',lc,max(R8.nl.lambda),mat2str(c8,4)));
% EF9 stage B: the Hu plate as a GUI model without imperfection (modelPlateSolve / modelPlateText; the GUI's shear factor 5/6, hence
% 0.5 % on the bifurcation, stated before the first run): the plate text names the switch, the passed bifurcation, nothing new when off
m = edHuModel(true); m.plate.nlin.imp = 0; m.plate.nlin.green = false; m.plate.nlin.branch = 'switch'; pr = modelPlateSolve(m,'static');
t = strjoin(modelPlateText(m,pr,[]),newline); sw = efSwitched(pr.Res);
m.plate.nlin.arc = false; m.plate.nlin.branch = 'detect'; prL = modelPlateSolve(m,'static'); tL = strjoin(modelPlateText(m,prL,[]),newline);
m.plate.nlin.branch = 'off'; m.plate.distLoads{1,8} = 10; m.plate.distLoads{2,8} = -10; t0 = strjoin(modelPlateText(m,modelPlateSolve(m,'static'),[]),newline);
m.plate.nlin = rmfield(m.plate.nlin,'branch'); t1 = strjoin(modelPlateText(m,modelPlateSolve(m,'static'),[]),newline); tm = @(x) regexprep(x,'\d+\.\d+ s','# s');
e9 = [abs(sw(1)*Nf/Ncr - 1)/0.005, ~pr.Res.nl.full, ~contains(t,sprintf('branch switched at load factor %.3f',sw(1))), ...
    ~contains(tL,'bifurcation passed at load factor'), ~strcmp(tm(t0),tm(t1))];
rows(end+1,:) = rec('EF9 stage B: Hu 1995 Fig. 4 plate without imperfection as a GUI model: ''switch'' on the arc path switches at the linear buckling load of EF6 (0.5 %, GUI shear factor 5/6), reaches the full load and the plate text names the switch and its load factor; under load control ''detect'' the text says the bifurcation was passed; ''off'' gives the text of the model without the field (largest error / allowance; +1 per failed check)',0, ...
    max(e9(1),0) + sum(e9(2:end)),1,sprintf('switch at %.4f (%.2f kN/cm, linear buckling %.2f); checks %s',sw(1),sw(1)*Nf/100,Ncr/100,mat2str(e9,3)));
end

function c = efCrit(R)
% critical points of a result, [load factor, step, type (1 limit, 2 bifurcation), lowest eigenvalue, |phi' F| / (|phi| |F|)]; NaN without any
c = nan(1,5); if isfield(R.nl,'crit') && ~isempty(R.nl.crit), c = R.nl.crit; end
end

function sw = efSwitched(R)
% first branch switch [load factor step] of a result; NaN without one
sw = [NaN NaN]; if isfield(R.nl,'switched') && ~isempty(R.nl.switched), sw = R.nl.switched(1,:); end
end

function k = efFirstSwitch(R)
% step of the first branch switch (the end of the path without one)
k = numel(R.nl.lambda); if isfield(R.nl,'switched') && ~isempty(R.nl.switched), k = R.nl.switched(1,2); end
end

function a2 = efA2(R,L)
% amplitude of sin(2 pi x / L) of every stored step: half the difference of the deflections at the quarter points
x = R.X(:); if size(R.X,2) == 2 && size(R.X,1) == numel(R.w), x = R.X(:,1); end
i1 = find(abs(x - L/4) < 1e-9); i3 = find(abs(x - 3*L/4) < 1e-9);
a2 = cellfun(@(U) (mean(U(i1*5 - 2)) - mean(U(i3*5 - 2)))/2,R.nl.Uhist);
end

function [err,s] = efLoop(R,L,pf,X)
% switched arch path against the exact antisymmetric branch: bifurcation 0.5 %, branch points 1 % of p_b, (d, |a2|) within 2 % of the
% exact curve (both scaled by their range; restated after the first run: |a2| at the same d, which the square-root ends of the
% branch magnify), second switch 1 %, final midspan 1 %; +1 without the full load; 10 with fewer than two switches
[lam,dk] = edPath(R,L); c = efCrit(R); sw = zeros(0,2); if isfield(R.nl,'switched'), sw = R.nl.switched; end
s = sprintf('switches %s; critical points %s',mat2str(sw,4),mat2str(c,4)); err = 10;
if size(sw,1) < 2, return; end
a2 = [0 abs(efA2(R,L))]; j = sw(1,2) + 2:sw(2,2);         % stored steps on the antisymmetric branch (step k is entry k + 1)
eP = max(abs(pf*lam(j) - interp1(X.loop(1,:),X.loop(2,:),dk(j))))/X.pb;
eA = max(min(hypot((dk(j) - X.loop(1,:)')/range(X.loop(1,:)),(a2(j) - X.loop(3,:)')/max(X.loop(3,:)))));   % distance to the exact curve
e1 = [abs(sw(1,1)*pf/X.pb - 1)/0.005, eP/0.01, eA/0.02, abs(sw(2,1)*pf/X.pr - 1)/0.01, abs(dk(end)/X.dF - 1)/0.01];
err = max(e1) + ~R.nl.full;
s = sprintf('switches at p = %.6g / %.6g MPa (exact %.6g / %.6g); branch %.2f %% of p_b, |a2| %.2f %%, %d branch steps; final d %.4f mm (exact %.4f), %d steps; %s', ...
    sw(1,1)*pf,sw(2,1)*pf,X.pb,X.pr,100*eP,100*eA,numel(j),dk(end),X.dF,numel(lam) - 1,s);
end
