function [rows,ws] = v_EM(rows)
% EM. Weight and mass loads in the plate FE (roadmap X105, plan docs/plans/X105.md): self-weight P.grav = [gx gy gz] [mm/s2] from the
%   mass per area P.I (and the zones' I), point masses P.masses = [x y m] [tonne], mass patches P.mpatch = [mu x1 y1 x2 y2]
%   [tonne/mm2]. Weight = consistent mass matrix times the gravity field. References: Navier series, closed forms of strips and
%   columns, Wang, Xiang, Wang 2002 (benchmarks/x105.source.txt). Tolerances fixed before the first run.
ws = struct(); g0 = 9810; a = 100; rho = 1.6e-9;
% EM1 / EM2 simply supported (SS1) antisymmetric cross-ply square plate under its own weight: centre w against Navier, q = I0 g
[ABD,As,h] = blCross(2,a); I = rho*[h 0 h^3/12]; wN = blNavier(ABD,As,a,-I(1)*g0,99);
P = emPlate(a,a,16,16,ABD,As,blSS1(a),I); P.grav = [0 0 -g0];
R = plateSolve(P); e1 = emCentre(R,a,a)/wN - 1;
rows(end+1,:) = rec('EM1 SS1 cross-ply square plate (a/h = 10) under its own weight, grid 16 x 16: centre deflection against the Navier series with q = I0 g (relative error)',0, ...
    abs(e1),0.005,sprintf('roadmap X105: w %.4g mm, Navier %.4g mm',emCentre(R,a,a),wN));
% planned MITC3+ at a/16: 1.3 % on the first run, the mesh error (the weight equals the pressure q = I0 g on that mesh to 4e-16)
m9 = plateQuad9(plateQuadMesh(blGridX(a,8),blGridQ(8))); mT = drMesh(a,a,24,24,33,0); e2 = zeros(1,2); k = 0;
for mq = {m9,mT}
    k = k + 1; PQ = drPQ(P,mq{1}); PQ.I = I; PQ.grav = P.grav; e2(k) = emCentre(plateSolveQ(PQ),a,a)/wN - 1;
end
rows(end+1,:) = rec('EM2 the EM1 plate on the general meshes (8 x 8 nine-node, MITC3+ triangles a/24; planned a/16): centre deflection against Navier (max |relative error|)',0, ...
    max(abs(e2)),0.01,sprintf('roadmap X105: %s',mat2str(e2,2)));
% EM3 equilibrium: plate with a cutout, two point masses and a mass patch: the reactions carry the total weight
rows(end+1,:) = rec('EM3 equilibrium: plate with a cutout + two point masses + a mass patch under gz (grid: rectangular cutout; exact hole mesh: circle): sum of the reactions against the total weight (max relative error)',0, ...
    emEquilibrium(a,ABD,As,I,g0),1e-9,'roadmap X105: grid weight I0 g (area outside the cutout) + m g + mu g (patch area); hole mesh: the element areas, patch over the whole plate');
% EM3b a mass patch given as a total mass (sixth column 1) is spread over the material inside the rectangle (a cutout in it takes none)
P = emPlate(a,a,20,20,ABD,As,blSS(a,a,'Simply supported (hard)'),I); P.grav = [0 0 -g0]; P.stab = true; P.cut = [1 40 40 60 60]; P.mpatch = [5e-3 20 20 80 80 1];
rows(end+1,:) = rec('EM3b mass patch given as a total mass (5 kg over a rectangle with a cutout in it, grid): sum of the reactions against the plate weight plus 5 kg g (relative error)',0, ...
    abs(plateSolve(P).sumReact(3)/(g0*(I(1)*(a^2 - 400) + 5e-3)) - 1),1e-9,'roadmap X105 (plan decision 4: spread over the material area)');
% EM4 hanging strip clamped at its top edge, in-plane gravity: tip displacement against the closed form a22 I0 g L^2 / 2; and the
% moment loads of an unsymmetric laminate sum to I1 g A
[e4,e4b] = emHanging(g0,rho);
rows(end+1,:) = rec('EM4 hanging strip 20 x 200 mm clamped at its top edge, gravity along the strip: bottom displacement against a22 I0 g L^2 / 2 (relative error)',0, ...
    abs(e4),0.01,sprintf('roadmap X105: %.3g',e4));
rows(end+1,:) = rec('EM4b in-plane gravity on an unsymmetric laminate (I1 ~= 0): the moment loads on the rotations sum to I1 g A (grid and 4-node mesh, max relative error)',0, ...
    e4b,1e-9,'roadmap X105: weight = consistent mass times the gravity field');
% EM5 laminate zones with their own density: the reactions carry the weight of each zone
rows(end+1,:) = rec('EM5 laminate zones of different density (grid): sum of the reactions against the weight of the plate and of each zone (relative error)',0, ...
    emZones(a,ABD,As,I,g0),1e-9,'roadmap X105 (X33 zones with I)');
% EM6 an extra mass mu over the whole plate (mass patch): fundamental frequency against the Navier frequency with I0 + mu
[ABDi,Asi] = blIso(7e4,0.3,2); Ii = 2.7e-9*[2 0 8/12]; mu = 3*Ii(1); omN = blNavierFreq(ABDi,Asi,a,[Ii(1) + mu 0 Ii(3)],1,1,[1 1 1]);
Pm = emPlate(a,a,24,24,ABDi,Asi,blSS(a,a,'Simply supported (hard)'),Ii); Pm.analysis = 'modal'; Pm.mpatch = [mu 0 0 a a];
e6 = 2*pi*plateSolve(Pm).modal.f(1)/omN - 1;
PQ = drPQ(Pm,m9); PQ.I = Ii; PQ.mpatch = Pm.mpatch; PQ.analysis = 'modal'; e6(2) = 2*pi*plateEigQ(PQ).modal.f(1)/omN - 1;
rows(end+1,:) = rec('EM6 SS square plate carrying an extra mass mu = 3 I0 over the whole plate (mass patch), grid 24 x 24 and 8 x 8 nine-node: fundamental frequency against the Navier frequency with I0 + mu (max |relative error|)',0, ...
    max(abs(e6)),0.005,sprintf('roadmap X105: %s',mat2str(e6,2)));
% EM7 / EM10 cantilever strip with a tip mass (point masses on the nodes of the free end): first frequency against the Euler-Bernoulli
% tip-mass frequency equation; the transient free oscillation has the period 1 / f
[e7,e10] = emTipMass(rho);
rows(end+1,:) = rec('EM7 cantilever strip 200 x 20 x 1 mm with a tip mass (0.5 and 2 times the strip mass), grid 40 x 4 and MITC3+ triangles: first frequency against the tip-mass beam equation 1 + cos cosh + (M/mL) bL (cos sinh - sin cosh) = 0 (max |relative error|)',0, ...
    max(abs(e7)),0.01,sprintf('roadmap X105: %s',mat2str(e7,2)));
rows(end+1,:) = rec('EM10 transient (step tip force) of the EM7 strip with the tip mass 2 (grid): period of the tip oscillation against 1 / f1 of the modal analysis (relative error)',0, ...
    abs(e10),0.005,sprintf('roadmap X105: %.3g',e10));
% EM8 laminate zone over the whole plate with the plate's ABD and twice its inertias: frequencies / sqrt 2 (zones in the modal analysis)
Pz = Pm; Pz = rmfield(Pz,'mpatch'); f0 = plateSolve(Pz).modal.f(1:3); Pz.zones = struct('rect',[0 0 a a],'ABD',ABDi,'As',Asi,'I',2*Ii);
e8 = NaN; try, e8 = max(abs(plateSolve(Pz).modal.f(1:3)./f0*sqrt(2) - 1)); catch, end
rows(end+1,:) = rec('EM8 laminate zone over the whole plate with the plate''s ABD and twice its inertias (grid, modal): the three lowest frequencies divided by sqrt 2 (max |relative error|; NaN = refused)',0, ...
    e8,1e-6,'roadmap X105 (zones in the modal and transient analyses)');
% EM9 transient: the plate starts in static equilibrium under its weight; the weight is a dead load, the history acts on the other loads
e9 = [emDead(a,ABDi,Asi,Ii,g0,1) emDead(a,ABDi,Asi,Ii,g0,2)];
rows(end+1,:) = rec('EM9 transient with self-weight (grid and 4-node mesh): history none keeps the probe at the static weight deflection; weight + step pressure equals the step response alone plus the weight deflection (max relative error)',0, ...
    max(e9),1e-6,sprintf('roadmap X105: %s',mat2str(e9,2)));
% EM11 Greenhill heavy column: strip (nu = 0: the plate strip is a beam) standing on its clamped base, free top and sides, own weight
% only: buckling factor beta = lambda p h H^3 / D = 7.8373 (grid and 9-node mesh)
e11 = [emVertical('FCFF',0.2,0,1)/7.8373 - 1, emVertical('FCFF',0.2,0,2)/7.8373 - 1];
rows(end+1,:) = rec('EM11 Greenhill heavy column (strip 20 x 100 mm, nu = 0, clamped base, free top and sides) under its own weight, grid and 9-node mesh: beta = p h H^3 / D against 7.8373 (max |relative error|)',0, ...
    max(abs(e11)),0.01,sprintf('roadmap X105: %s',mat2str(e11,2)));
% EM12 Wang, Xiang, Wang 2002 Table 3 (nu = 0.3, a = 1): standing square plates under their own weight
bc = {'SSSF','SCSF','CCCF','FCFF'}; ref = [62.701 102.22 159.05 7.6221]; e12 = zeros(1,4);
for k = 1:4, e12(k) = emVertical(bc{k},1,0.3,1)/ref(k) - 1; end
e12(5) = emVertical('SCSF',1,0.3,2)/ref(2) - 1;
rows(end+1,:) = rec('EM12 Wang, Xiang, Wang 2002 Table 3: square plate (H/h = 200, nu = 0.3) standing under its own weight, SSSF, SCSF, CCCF, FCFF (grid 24 x 24) and SCSF (9-node 12 x 12): beta = p h H^3 / D against the Ritz values (max |relative error|)',0, ...
    max(abs(e12)),0.02,sprintf('roadmap X105: %s',mat2str(e12,2)));
% EM13 dead weight (P.gravDead): the heavy column carries half its critical weight; the critical top load against the column equation
% EI theta'' + (P + q (H - y)) theta = 0, theta(0) = 0, theta'(H) = 0 (finite differences, 4000 points)
rows(end+1,:) = rec('EM13 dead weight: the EM11 column at half its critical weight, critical top load with the weight held (P.gravDead), grid and 9-node mesh, against the heavy-column equation (max |relative error|)',0, ...
    emDeadBuckle(),0.01,'roadmap X105');
% EM14 large deflection: the weight acts like the pressure I0 g on the same path
rows(end+1,:) = rec('EM14 large deflection, SS plate under its own weight against the same plate under the pressure q = I0 g (grid and 4-node mesh, max |dU| / max |U|)',0, ...
    emNlWeight(a,ABDi,Asi,Ii,g0),1e-10,'roadmap X105: the weight is part of the reference load, scaled with the load factor');
% EM16 model files: a saved 3.1.1 model opens with gravity off and no masses, re-exports with its stored input hash and gives a plate
% input without the new fields; gravity and masses survive save and open and change the hash
rows(end+1,:) = rec('EM16 a 3.1.1 model file opens unchanged (stored hash re-exported, gravity off, no masses, no new solver fields); gravity and masses survive export and import (1 = all)',1, ...
    emFiles(),0,'roadmap X105: settings saved only when used');
% EM17 modules: plate Monte Carlo (random load scale) does not scale the weight; the layup re-rank carries the weight
[e17,ok17] = emModules();
rows(end+1,:) = rec('EM17 plate Monte Carlo with self-weight and a random load scale: every sample equals the weight deflection plus the scaled load deflection (max relative error); per-sample path; the layup re-rank carries the weight (first-ply factor changes)',0, ...
    e17 + ~ok17,1e-8,sprintf('roadmap X105: error %.2g, path and re-rank %d',e17,ok17));
% EM15 refusals
rows(end+1,:) = rec('EM15 refused with a message: gravity without mass per area (I0 = 0), a point mass in a cutout, a mass of zero or below (grid and general mesh), a total-mass patch on no material, dead weight without another load and above its critical value (count of the nine refusals)',9, ...
    emRefuse(a,ABD,As,I,g0),0,'roadmap X105');
end

function P = emPlate(a,b,nx,ny,ABD,As,cons,I)
% plateSolve input without loads
P = struct('a',a,'b',b,'nx',nx,'ny',ny,'ABD',ABD,'As',As,'cons',cons,'press',zeros(0,5),'pts',zeros(0,7),'ipatch',zeros(0,6), ...
    'lines',zeros(0,6),'NM',zeros(6,1),'stab',false,'analysis','static','nmodes',4,'I',I);
end

function w = emCentre(R,a,b)
% w at the node nearest to the centre
[~,i] = min((R.X(:) - a/2).^2 + (R.Y(:) - b/2).^2); W = R.U(3:5:end); w = W(i);
end

function e = emEquilibrium(a,ABD,As,I,g0)
% EM3: grid with a rectangular cutout aligned to the grid lines, and the exact hole mesh with a circle
pm = [20 20 2e-3; 80 70 1e-3]; mp = [2e-9 60 0 100 20];
P = emPlate(a,a,20,20,ABD,As,blSS(a,a,'Simply supported (hard)'),I); P.grav = [0 0 -g0]; P.masses = pm; P.mpatch = mp; P.stab = true;
P.cut = [1 40 40 60 60]; R = plateSolve(P);
W = g0*(I(1)*(a^2 - 20^2) + sum(pm(:,3)) + mp(1)*40*20); e = abs(R.sumReact(3)/W - 1);
P.cut = [2 50 50 15 0]; P.map = [8 8 4 1.5]; P.mpatch(2:5) = [0 0 a a]; R = plateSolveHole(P);   % the patch over the whole plate: the mapped mesh has no line at y = 20
W = g0*((I(1) + mp(1))*sum(R.mesh.area) + sum(pm(:,3))); e(2) = abs(R.sumReact(3)/W - 1);
e = max(e);
end

function [e,eb] = emHanging(g0,rho)
% EM4: strip 0..b x 0..L, top edge y = L clamped, gravity -y; symmetric cross-ply, a22 = inv(A)(2,2); EM4b: I1 ~= 0
b = 20; L = 200; [ABD,As] = blCross(4,b,[25 0.5 0.5 0.2],1); ABD = 1e4*ABD; As = 1e4*As; ABD(1:3,4:6) = 0; ABD(4:6,1:3) = 0;
I = rho*[1 0 1/12]; cons = struct('x1',0,'y1',L,'x2',b,'y2',L,'dof',true(1,5),'row',1);
P = emPlate(b,L,4,40,ABD,As,cons,I); P.grav = [0 -g0 0]; R = plateSolve(P);
ai = inv(ABD(1:3,1:3)); vEx = -ai(2,2)*I(1)*g0*L^2/2; V = R.U(2:5:end); e = mean(V(abs(R.Y(:)) < 1e-9))/vEx - 1;
Pu = P; Pu.I = rho*[1 0.1 1/12]; Pu.grav = [3000 -g0 0]; eb = 0;
for s = 1:2
    if s == 1, F = plateSolve(Pu).F; else, PQ = drPQ(Pu,drMesh(b,L,4,40,4,0)); PQ.I = Pu.I; PQ.grav = Pu.grav; F = plateSolveQ(PQ).F; end
    eb = max([eb, abs(sum(F(4:5:end))/(Pu.I(2)*3000*b*L) - 1), abs(sum(F(5:5:end))/(-Pu.I(2)*g0*b*L) - 1)]);
end
end

function e = emZones(a,ABD,As,I,g0)
% EM5: two zones with the plate's stiffness and 2 and 3 times its density
P = emPlate(a,a,20,20,ABD,As,blSS(a,a,'Simply supported (hard)'),I); P.grav = [0 0 -g0]; P.stab = true;
P.zones = struct('rect',{[0 0 50 30],[60 60 100 100]},'ABD',{ABD,ABD},'As',{As,As},'I',{2*I,3*I}); R = plateSolve(P);
W = g0*I(1)*(a^2 - 1500 - 1600 + 2*1500 + 3*1600); e = abs(R.sumReact(3)/W - 1);
end

function n = emRefuse(a,ABD,As,I,g0)
% EM15: each refusal on the grid and on a general mesh (count of errors with the expected identifier)
P = emPlate(a,a,10,10,ABD,As,blSS(a,a,'Simply supported (hard)'),I); P.grav = [0 0 -g0]; P.stab = true;
bad = {setfield(P,'I',[0 0 0]),setfield(setfield(P,'cut',[1 40 40 60 60]),'masses',[50 50 1e-3]),setfield(P,'masses',[50 50 0])};
id = {'plateSolve:mass','plateSolve:pointMass','plateSolve:mass'}; n = 0;
for k = 1:3
    try, plateSolve(bad{k}); catch err, n = n + strcmp(err.identifier,id{k}); end
    if k == 2, continue; end                     % the general mesh has no rectangular cutout: its case is the point in the hole below
    PQ = drPQ(bad{k},drMesh(a,a,10,10,4,0)); PQ.I = bad{k}.I; PQ.grav = P.grav; if isfield(bad{k},'masses'), PQ.masses = bad{k}.masses; end
    try, plateSolveQ(PQ); catch err, n = n + strcmp(err.identifier,'plateQuadAssemble:mass'); end
end
Ph = P; Ph.cut = [2 50 50 15 0]; Ph.map = [8 8 4 1.5]; Ph.masses = [50 50 1e-3];
try, plateSolveHole(Ph); catch err, n = n + strcmp(err.identifier,'plateQuadAssemble:pointMass'); end
Pc = setfield(P,'cut',[1 40 40 60 60]); Pc.mpatch = [1e-3 45 45 55 55 1];   % a total-mass patch inside the cutout covers no material
try, plateSolve(Pc); catch err, n = n + strcmp(err.identifier,'plateSolve:mass'); end
cb = struct('x1',{0,0},'y1',{0,0},'x2',{20,0},'y2',{0,0},'dof',{logical([0 1 1 1 1]),logical([1 0 0 0 0])},'row',{1,2});   % the EM13 column
[ABDc,Asc] = blIso(7e4,0,0.5); Pb = emPlate(20,100,4,12,ABDc,Asc,cb,2.7e-9*[0.5 0 0.5^3/12]);
Pb.grav = [0 -g0 0]; Pb.gravDead = true; Pb.analysis = 'buckle'; Pb.nmodes = 1;   % dead weight without another load; then above critical
try, plateSolve(Pb); catch err, n = n + strcmp(err.identifier,'plateSolve:gravDead'); end
Pb.grav = [0 -1e9*g0 0]; Pb.lines = [4 0 0 0 -1 0];
try, plateSolve(Pb); catch err, n = n + strcmp(err.identifier,'plateSolve:gravDead'); end
end

function [e7,e10] = emTipMass(rho)
% EM7 / EM10: cantilever strip, x = 0 clamped; tip mass ratio al = Mt / (m L) spread over the nodes of the end x = L
L = 200; b = 20; [ABD,As] = blIso(7e4,0.3,1); I = rho*[1 0 1/12]; di = inv(ABD(4:6,4:6)); EI = b/di(1,1); mL = I(1)*b*L;
cons = struct('x1',0,'y1',0,'x2',0,'y2',b,'dof',true(1,5),'row',1); e7 = zeros(0,1);
for al = [0.5 2]
    fr = @(l) 1 + cos(l)*cosh(l) + al*l*(cos(l)*sinh(l) - sin(l)*cosh(l)); lam = fzero(fr,[0.5 1.875]); fEx = lam^2*sqrt(EI/(mL/L*L^4))/(2*pi);
    P = emPlate(L,b,40,4,ABD,As,cons,I); P.analysis = 'modal'; yt = (0:4)'*b/4; P.masses = [L + 0*yt yt al*mL/5 + 0*yt];
    R = plateSolve(P); fb = R.modal.f(strcmp(R.modal.type,'bending')); fg = fb(1); e7(end+1,1) = fg/fEx - 1; %#ok<AGROW>
    mT = drMesh(L,b,40,4,33,0); it = abs(mT.X(:,1) - L) < 1e-9; PQ = drPQ(P,mT); PQ.I = I; PQ.analysis = 'modal';
    PQ.masses = [mT.X(it,:) al*mL/nnz(it) + zeros(nnz(it),1)]; RQ = plateEigQ(PQ); fb = RQ.modal.f(strcmp(RQ.modal.type,'bending')); e7(end+1,1) = fb(1)/fEx - 1; %#ok<AGROW>
    if al == 2, f1 = fg; Pt = P; end
end
Pt.analysis = 'transient'; Pt.pts = [L b/2 0 0 1e-3 0 0]; T1 = 1/f1; Pt.trans = struct('hist','step','td',0,'T',2.5*T1,'dt',T1/400,'zeta',0,'probe',[L b/2]);
tr = plateSolve(Pt).trans; d = tr.wp - tr.wst; c = find(d(1:end-1).*d(2:end) < 0); tc = tr.t(c) - d(c).*(tr.t(c + 1) - tr.t(c))./(d(c + 1) - d(c));
e10 = (tc(3) - tc(1))*f1 - 1;
end

function e = emDead(a,ABD,As,I,g0,s)
% EM9 on the grid (s = 1) or the 4-node mesh (s = 2): history none with the weight only; weight + step pressure against the step alone
P = emPlate(a,a,12,12,ABD,As,blSS(a,a,'Simply supported (hard)'),I); P.stab = true; P.grav = [0 0 -g0];
wW = emCentre(emRun(P,s),a,a); P.analysis = 'transient'; T1 = 2*pi/blNavierFreq(ABD,As,a,I,1,1,[1 1 1]);
P.trans = struct('hist','none','td',0,'T',2*T1,'dt',T1/40,'zeta',0,'probe',[a/2 a/2]); tr = emRun(P,s).trans; e = max(abs(tr.wp/wW - 1));
P.trans.hist = 'step'; P.press = [-1e-4 0 0 a a]; R = emRun(P,s); Pn = rmfield(P,'grav'); Rn = emRun(Pn,s);
e(2) = max(abs(R.trans.wp - wW - Rn.trans.wp))/max(abs(Rn.trans.wp)); e = max(e);
end

function R = emRun(P,s)
% plateSolve (s = 1) or plateSolveQ on the 4-node mesh of the same grid (s = 2)
if s == 1, R = plateSolve(P); return; end
PQ = drPQ(P,drMesh(P.a,P.b,P.nx,P.ny,4,0)); for f = {'grav','masses','mpatch'}, if isfield(P,f{1}), PQ.(f{1}) = P.(f{1}); end, end
R = plateSolveQ(PQ);
end

function beta = emVertical(bc,ar,nu,s)
% buckling factor beta = lambda p h H^3 / D of a plate aH x H standing on the edge y = 0 under its own weight (gravity -y); bc = edge
% types x = 0, y = 0, x = aH, y = H (S simply supported, C clamped, F free; the top is free); in-plane: v held on the base, u at (0,0);
% s = 1 grid (24 x 24; strips 8 x 24), s = 2 nine-node mesh (12 x 12; strips 4 x 12)
H = 100; h = 0.5; E = 7e4; b = ar*H; [ABD,As] = blIso(E,nu,h); D = E*h^3/(12*(1 - nu^2)); I = 2.7e-9*[h 0 h^3/12]; g0 = 9810;
fl = struct('S',{[0 0 1 0 1]},'C',{[0 0 1 1 1]},'F',{[0 0 0 0 0]}); fb = struct('S',{[0 1 1 1 0]},'C',{[0 1 1 1 1]});
cons = struct('x1',{0,0,b,0},'y1',{0,0,0,0},'x2',{0,b,b,0},'y2',{H,0,H,0},'dof',{logical(fl.(bc(1))),logical(fb.(bc(2))),logical(fl.(bc(3))),logical([1 0 0 0 0])},'row',{1,2,3,4});
cons = cons(arrayfun(@(c) any(c.dof),cons)); nx = max(4,2*round(12*ar));
P = emPlate(b,H,nx,24,ABD,As,cons,I); P.grav = [0 -g0 0]; P.analysis = 'buckle'; P.nmodes = 1;
if s == 1, lam = plateSolve(P).buck.lambda(1);
else, PQ = drPQ(P,emQ9(b,H,nx/2,12)); PQ.I = I; PQ.grav = P.grav; PQ.analysis = 'buckle'; PQ.nmodes = 1; lam = plateEigQ(PQ).buck.lambda(1);
end
beta = lam*I(1)*g0*H^3/D;
end

function e = emDeadBuckle()
% EM13: column of EM11 (b = 20, H = 100, h = 0.5, nu = 0) at half the critical weight; top line load qt along y = H
H = 100; h = 0.5; E = 7e4; b = 20; [ABD,As] = blIso(E,0,h); D = E*h^3/12; EI = D*b; n = 4000; y = (1:n)'*H/n; dy = H/n;
L2 = spdiags(ones(n,1)*[1 -2 1],-1:1,n,n)/dy^2; L2(n,n - 1) = 2/dy^2;            % theta(0) = 0, theta'(H) = 0 (ghost node)
qc = 7.8373*D/H^3*b; q = qc/2; Pex = min(eig(full(-EI*L2 - spdiags(q*(H - y),0,n,n))));
I = 2.7e-9*[h 0 h^3/12]; gs = q/b/I(1);                                         % gravity giving the weight per length q
cons = struct('x1',{0,0},'y1',{0,0},'x2',{b,0},'y2',{0,0},'dof',{logical([0 1 1 1 1]),logical([1 0 0 0 0])},'row',{1,2});
P = emPlate(b,H,8,24,ABD,As,cons,I); P.grav = [0 -gs 0]; P.gravDead = true; P.lines = [4 0 0 0 -1 0]; P.analysis = 'buckle'; P.nmodes = 1;
e = NaN;
try
    e = plateSolve(P).buck.lambda(1)*b/Pex - 1;
    PQ = drPQ(P,emQ9(b,H,4,12)); for f = {'I','grav','gravDead','analysis','nmodes'}, PQ.(f{1}) = P.(f{1}); end
    e(2) = plateEigQ(PQ).buck.lambda(1)*b/Pex - 1; e = max(abs(e));
catch
end
end

function e = emNlWeight(a,ABD,As,I,g0)
% EM14: large deflection under the weight and under the equal pressure, grid and 4-node mesh
P = emPlate(a,a,8,8,ABD,As,blSS(a,a,'Simply supported (hard)'),I); P.stab = true; P.nlin = struct('on',true,'steps',3,'tol',1e-10,'maxit',30);
Pw = P; Pw.grav = [0 0 -2000*g0]; Pp = P; Pp.press = [-2000*g0*I(1) 0 0 a a]; e = 0;
for s = 1:2, Uw = emRun(Pw,s).U; Up = emRun(Pp,s).U; e = max(e,max(abs(Uw - Up))/max(abs(Up))); end
end

function m = emQ9(a,b,nx,ny)
% nine-node mesh of the rectangle 0..a x 0..b
[X,Q] = blGrid(a,b,nx,ny); m = plateQuad9(plateQuadMesh(X,Q));
end

function ok = emFiles()
% EM16: the case-study model file dd_lamsearch_24ply_hole.mat (saved with 3.1.0, before X105)
f = fullfile(fileparts(mfilename('fullpath')),'..','..','case_studies','dd_lamsearch_24ply_hole.mat'); M = loadModel(f);
m = modelImportOld(modelNew(),M.inputs); in = modelExportOld(m); [m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m); P = modelPlateInput(m);
ok = strcmp(modelHash(in),M.meta.hash) && ~m.plate.grav(1) && isempty(m.plate.masses) && ~any(isfield(P,{'grav','masses','mpatch'}));
m.plate.grav = [1 0 -9.81 0]; m.plate.masses = {true,'Point mass',10,20,10,20,2,'kg'; true,'Mass patch',0,0,50,50,3,'kg'};
in2 = modelExportOld(m); m2 = modelImportOld(modelNew(),in2);
ok = ok && isequal(m2.plate.grav,m.plate.grav) && isequal(m2.plate.masses,m.plate.masses) && ~strcmp(modelHash(in2),M.meta.hash);
end

function [e,ok] = emModules()
% EM17: GUI default model with gravity on and the pressure downwards; Monte Carlo with a lognormal load scale only
m = modelNew(); [m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m); r = m.res; m.plate.p = -1e-3; m.plate.grav = [1 0 0 -9.81];
P = modelPlateInput(m); rv = struct('kind','load','mat',[],'prop','','comp',[],'plies',[],'dist','lognormal','cov',0.10);
Mc = plateMonteCarlo(P,r.M,r.L,r.H,r.F,rv,12,struct('out',{{'w'}},'seed',3));
Pw = P; Pw.press = zeros(0,5); Pl = rmfield(P,'grav'); c = @(R) emCentre(R,P.a,P.b);
wW = c(plateSolve(Pw)); wL = c(plateSolve(Pl)); s = Mc.X(:,1);
e = max(abs(Mc.w - abs(wW + s*wL)))/abs(wL);
m.loads = [100 0 0 0 0 0]; f1 = modelLayupFE(m,[0 90 90 0]); m.plate.grav(1) = 0; f0 = modelLayupFE(m,[0 90 90 0]);
ok = strcmp(Mc.path,'per sample') && f1(2) ~= f0(2);
end
