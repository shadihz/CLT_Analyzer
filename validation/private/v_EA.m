function [rows,ws] = v_EA(rows)
% EA. Prescribed edge displacement (rigid platen / rail, roadmap X96): a constraint segment with the field disp = [u v w bx by]
%   moves the DOF it fixes by that value. Grid (plateSolve) and general mesh (plateSolveQ / plateEigQ); linear static, buckling, large
%   deflection, transient. References: the uniform edge load (same buckling load), closed forms of the uniform strip.
ws = struct(); a = 100; b = 60; d = 0.05;
E1 = 140e3; E2 = 10e3; n12 = 0.3; G = 5e3; h = 1; n21 = n12*E2/E1; Q = [E1 n12*E2 0; n12*E2 E2 0; 0 0 G*(1 - n12*n21)]/(1 - n12*n21);
ABD = [Q*h zeros(3); zeros(3) Q*h^3/12]; As = 5/6*G*h*eye(2); A = ABD(1:3,1:3);
% EA1 / EA2: stretch u = d of the right edge, w and rotations held on all edges; free lateral contraction (v held at one corner) or
% plane strain (v held on all edges): Rx = A* d / a b with A* = A11 - A12^2/A22, or A11
e = [eaStretch(a,b,ABD,As,d,A,false) eaStretch(a,b,ABD,As,d,A,true)]; nlE = e(2,:); e = e(1,:);
rows(end+1,:) = rec('EA1 rigid edge stretch u = d (grid and 4-node mesh; free lateral contraction and plane strain): edge reaction against A* d b / a and A11 d b / a (max |relative error|)',0, ...
    max(abs(e)),1e-9,sprintf('roadmap X96: %s',mat2str(e,2)));
rows(end+1,:) = rec('EA2 the EA1 stretch with large deflection (no w: von Karman equals the linear solve): edge reaction against the closed form (max |relative error|)',0, ...
    max(abs(nlE)),1e-8,sprintf('roadmap X96: %s',mat2str(nlE,2)));
% EA3 uniform end shortening = uniform edge load: SS plate, buckling load lambda |Rx| / b against lambda_q q (grid and 4-node mesh)
eb = zeros(1,0);
for s = 1:2
    P = eaSS(a,b,ABD,As); P.analysis = 'buckle'; P.nmodes = 2;
    Pq = P; Pq.lines = [2 0 0 -1 0 0]; Rq = eaRun(Pq,s);
    Pd = P; Pd.cons(2).dof(1) = true; Pd.cons(2).disp = [-d 0 0 0 0]; Rd = eaRun(Pd,s);
    eb(end+1) = Rd.buck.lambda(1)*abs(Rd.react(2,1))/b/Rq.buck.lambda(1) - 1; %#ok<AGROW>
end
rows(end+1,:) = rec('EA3 SS plate under uniform end shortening (rigid edge u = -d) and under the uniform edge load: same buckling load (grid, 4-node mesh; max |relative difference|)',0, ...
    max(abs(eb)),1e-6,sprintf('roadmap X96: %s',mat2str(eb,2)));
% EA4 transient (ramp history): the moved edge follows d f(t) at the peak; large deflection equals linear when w stays 0
et = [eaTrans(a,b,ABD,As,d,1) eaTrans(a,b,ABD,As,d,2)];
rows(end+1,:) = rec('EA4 transient with a rigid edge (ramp, grid and 4-node mesh): the edge u equals d f(t) at the peak, large deflection equals linear without w (max abs / relative error)',0, ...
    max(et),1e-8,sprintf('roadmap X96: %s',mat2str(et,2)));
% EA5 disp = 0 leaves the solution unchanged, bit for bit; a node held by two rows with different values warns
[dz,cw] = eaZero(a,b,ABD,As,d);
rows(end+1,:) = rec('EA5 zero prescribed displacement changes nothing (grid and 4-node mesh, max |dU|) and a node a rigid edge moves that a plain support also holds warns (both solvers)',0, ...
    max(dz) + ~cw,0,sprintf('roadmap X96: max |dU| %g, warning %d',max(dz),cw));
% EA6 X99: a prescribed displacement with nonlinear in-plane shear solves; a zero law (K = 0) gives the linear X96 solution
rows(end+1,:) = rec('EA6 a prescribed displacement with nonlinear in-plane shear (law K = 0) equals the linear rigid-edge solution (grid and 4-node mesh, max |dU| / max |U|; Inf = refused)',0, ...
    eaSecLinear(),1e-10,'roadmap X99 (X96: refused with plateSolve:prescribedSecant)');
% EA7 GUI: a 'Rigid edge (prescribed u, v)' row takes u, v flags and moves by plate.rigidDisp; other rows carry no displacement
m = modelNew(); [m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m); m.plate.rigidDisp = [-0.2 0.1]; T = 'Rigid edge (prescribed u, v)';
m.plate.constraints(2,2) = {T}; m.plate.constraints(2,8:12) = num2cell(logical(typeFlags(T,'v')));
P = modelPlateInput(m); c2 = P.cons([P.cons.row] == 2); ok = isequal(c2.disp,[-0.2 0.1 0 0 0]) && isequal(c2.dof,logical([1 1 0 0 0])) && all(arrayfun(@(c) ~any(c.disp),P.cons([P.cons.row] ~= 2)));
rows(end+1,:) = rec('EA7 GUI: a rigid edge support row holds u, v and carries plate.rigidDisp as its prescribed displacement; the other rows none',1,double(ok),0,'roadmap X96');
% EA8 X95: a V-notch on an outline edge with the free outline off is refused with a message that names the cause
m.plate.cutouts = {true,'V-notch on outline edge 2',300,100,60,1}; msg = '';
try, modelPlateInput(m); catch err, msg = err.message; end
rows(end+1,:) = rec('EA8 a V-notch on outline edge k with the free outline off is refused naming the cause (free outline, or an edge notch)',1, ...
    double(contains(msg,'free outline') && contains(msg,'edge notch')),0,sprintf('roadmap X95: %s',msg));
% EA9 X100: 'Rigid edge (normal only)' holds the normal motion only (u on a vertical edge, v on a horizontal one) and moves it by
% plate.rigidDisp; a platen stretch then lets the plate contract freely: edge reaction A* d b / a (EA1 closed form) via the GUI model
rows(end+1,:) = rec('EA9 GUI rigid edge, normal only: flags u (vertical edge) / v (horizontal edge), prescribed rigidDisp; platen stretch with free lateral contraction against A* d b / a (relative error)',0, ...
    eaNormalOnly(),1e-8,'roadmap X100');
% EA10-EA13 X98: rigid rail = a support segment whose nodes move as one rigid line (tangential motion uniform, normal motion linear:
% the rail rotates freely) and whose reference point rail = [xm ym] (the fixture's load pin) holds u, v (flags 1, 2) at disp(1:2)
[kin,ref,eq] = eaRailKin();
rows(end+1,:) = rec('EA10 rigid rail (grid): rail nodes move as a rigid line, the reference point moves by its prescribed value, the reactions balance (max relative residual)',0, ...
    max([kin ref eq]),1e-6,sprintf('roadmap X98: rigid %.1e, reference %.1e, balance %.1e',kin,ref,eq));
eb = [eaRailBeam(0) eaRailBeam(100)];
rows(end+1,:) = rec('EA11 in-plane cantilever 200 x 20 mm, tip rail free to rotate, pin at the tip (e = 0) or on a rigid arm e = 100 mm: tip force against Timoshenko beam theory (max |relative error|)',0, ...
    max(abs(eb)),0.02,sprintf('roadmap X98: %s',mat2str(eb,2)));
rows(end+1,:) = rec('EA12 a rail off the grid lines (plateSolve:railSegment) and a rail on the general mesh (plateSolveQ:rail) are refused with a message',2, ...
    eaRailRefuse(),0,'roadmap X98');
rows(end+1,:) = rec('EA13 GUI rigid rail rows: reference point from plate.railArm [e h] (outward normal, counter-clockwise tangent), point-symmetric motion from plate.rigidDisp, railArm kept by save and open',1, ...
    eaRailGui(),0,'roadmap X98');
% EA14-EA17 X99: rigid edge (prescribed u = d) with nonlinear in-plane shear (Hahn law of group BI) on a [+-45]s plate
[e14,r14,eNl] = eaSecUniform();
rows(end+1,:) = rec(sprintf('EA14 [+-45]s plate stretched by a rigid edge u = d = a eps_x(cltSecant, Nx = 60 N/mm), free contraction: edge reaction / b = 60 (Hahn 1973 law through cltSecant; grid and 4-node mesh, max |relative error|; smallest secant ratio %.2f)',r14),0, ...
    max(e14),1e-6,sprintf('roadmap X99: %s',mat2str(e14,2)));
rows(end+1,:) = rec('EA15 the EA14 plate with a central hole r = 20 (grid): the nodal reactions of the rigid edge, applied as point loads (load control), give the same displacements (max |dU| / max |U|)',0, ...
    eaSecReplay(),1e-6,'roadmap X99: deformation theory, the final state does not depend on the path');
rows(end+1,:) = rec('EA16 EA14 with large deflection (no w: von Karman equals the linear solve): edge reaction / b = 60 (grid and 4-node mesh, max |relative error|)',0, ...
    max(eNl),1e-6,sprintf('roadmap X99: %s',mat2str(eNl,2)));
rows(end+1,:) = rec('EA17 grid against 4-node mesh with the rigid edge and nonlinear shear, on a plate with a pressure (bending and membrane), linear geometry and large deflection (max |dU| / max |U|)',0, ...
    eaSecGridQuad(),1e-8,'roadmap X99 (as DR1 for loads)');
% EA18-EA21 X99: the transient takes the mass coupling M_fc U0 f'' of the moving supports (support excitation of a SS plate)
e18 = [eaBase(1,'cf',24) eaBase(2,'cf',24)];
rows(end+1,:) = rec('EA18 SS square plate 24 x 24, all edges move with w = W (1 - cos Omega t), Omega = w11 / 2.5: centre w against the Kirchhoff modal closed form (m, n odd to 15; grid and 4-node mesh, max error / max relative motion)',0, ...
    max(e18),0.01,sprintf('roadmap X99: %s; restated: planned 12 x 12 at 2 %%, where the mesh frequency error (0.7 %%) dominates the phase (12 x 12: 6.0 %% with the coupling, 5.3 %% without); the coupling is a mesh-size effect, EA19 tests it',mat2str(e18,2)));
e19 = [eaBase(1,'rel',12) eaBase(2,'rel',12) eaBase(1,'reld',12)];
rows(end+1,:) = rec('EA19 the EA18 plate 12 x 12: support motion W f(t) = rigid translation + the plate on fixed supports under the uniform inertia pressure -rho h W f''''(t) (same mesh; grid and 4-node mesh, and the grid with 2 %% Rayleigh damping: then also -a0 rho h W f''(t); max |difference| / max relative motion)',0, ...
    max(e19),2e-3,sprintf('roadmap X99: %s (M r = consistent pressure load: exact up to the Newmark acceleration of f)',mat2str(e19,2)));
e20 = [eaBase(1,'slow',12) eaBase(2,'slow',12)];
rows(end+1,:) = rec('EA20 the EA18 plate moved by a smooth ramp over 20 periods: the centre ends at W (quasi-static limit; grid and 4-node mesh, max |relative error|)',0, ...
    max(e20),5e-3,sprintf('roadmap X99: %s',mat2str(e20,2)));
rows(end+1,:) = rec('EA21 EA19 with large deflection and W / h = 1e-3 (von Karman terms negligible) against the linear fixed-support inertia pressure (grid, max |difference| / max relative motion)',0, ...
    eaBase(1,'nlrel',12),2e-3,'roadmap X99: the coupling reaches the large-deflection branch');
% EA22 / EA23 X99: order-free rule at a node held by two rows: a nonzero prescribed value wins over a plain support (0); two
% different nonzero values are refused
rows(end+1,:) = rec('EA22 rigid edge u = d and a bottom edge holding u = 0 share the corner: the same solution with the rows in either order, corner u = d (grid and 4-node mesh, max |dU| + |u_corner - d|)',0, ...
    eaOrder(a,b,ABD,As,d),1e-12,'roadmap X99 (X96: the first row won)');
rows(end+1,:) = rec('EA23 two rigid edges that move a shared corner to different values are refused with a message naming both rows (plateSolve:prescribedConflict), with the same value they solve without a warning (grid and 4-node mesh: count of the four)',4, ...
    eaClash(a,b,ABD,As,d),0,'roadmap X99 (X96: warning, the first row won)');
end


function [ML,LA,RA,roI,HI] = eaSecMat()
% the Hahn-law laminate of group BI: T300/5208 [45 -45 -45 45], K = 100 MPa, n = 5
ML = libraryMaterial('T300/5208 carbon/epoxy'); HI = defaultEnv(); roI = [100 5];
LA = makeLaminate(ML,ML.name{1},[45 -45 -45 45],0.25); RA = cltAnalyze(ML,LA,zeros(6,1),0,HI);
end

function P = eaSecPlate(d,ro)
% 200 x 100 plate, grid 8 x 4: left edge u = 0, right edge u = d (rigid edge, normal only), w at three corners, v at (0,0)
[~,LA,RA] = eaSecMat(); a = 200; b = 100; P = biPlate(RA,LA,a,b,8,4,ro); fu = logical([1 0 0 0 0]);
P.cons = struct('x1',{0,a,0,a,0},'y1',{0,0,0,0,b},'x2',{0,a,0,a,0},'y2',{b,b,0,0,b},'dof',{fu,fu,logical([0 1 1 0 0]),logical([0 0 1 0 0]),logical([0 0 1 0 0])}, ...
    'row',{1,2,3,4,5},'disp',{[],[d 0 0 0 0],[],[],[]});
end

function d = eaSecD()
% end displacement of the uniform state Nx = 60 N/mm on a = 200 (cltSecant, Hahn law)
[ML,LA,~,roI,HI] = eaSecMat(); C = cltSecant(ML,LA,[60;0;0;0;0;0],HI,roI); d = 200*C.eps0(1);
end

function e = eaSecLinear()
% EA6: max |dU| / max |U| of law K = 0 against no law, rigid edge d, grid and 4-node mesh; Inf when refused
e = Inf; P = eaSecPlate(eaSecD(),[0 0]); P0 = rmfield(P,'sec'); r = zeros(1,2);
try
    for s = 1:2, U = eaRun(P,s).U; U0 = eaRun(P0,s).U; r(s) = max(abs(U - U0))/max(abs(U0)); end
    e = max(r);
catch
end
end

function [e,rmin,eNl] = eaSecUniform()
% EA14 / EA16: relative errors of the edge reaction / b against 60 (linear geometry, large deflection), grid and 4-node mesh; Inf when refused
e = Inf(1,2); eNl = e; rmin = NaN; [~,~,~,roI] = eaSecMat(); P = eaSecPlate(eaSecD(),roI); b = P.b;
for s = 1:2
    try, R = eaRun(P,s); e(s) = abs(R.react(2,1)/b/60 - 1); rmin = min(R.secant.ratio,[],'all'); catch, end
    Pn = P; Pn.nlin = struct('on',true,'steps',4,'tol',1e-11,'maxit',30);
    try, R = eaRun(Pn,s); eNl(s) = abs(R.react(2,1)/b/60 - 1); catch, end
end
end

function e = eaSecReplay()
% EA15: rigid edge u = d as one point row per right-edge node (their reactions = nodal forces), then the same plate under those
% forces as point loads with the right edge free (load control); max |dU| / max |U|. Inf when refused
e = Inf; [~,~,~,roI] = eaSecMat(); P = eaSecPlate(eaSecD(),roI); P.nx = 16; P.ny = 8; P.cut = [2 100 50 20 0];
y = linspace(0,P.b,P.ny + 1); Pd = P; c2 = P.cons(2); Pd.cons(2) = [];
for j = 1:numel(y), c2.y1 = y(j); c2.y2 = y(j); c2.row = 5 + j; Pd.cons(end+1) = c2; end
try, Rd = plateSolve(Pd); catch, return; end
Pl = P; Pl.cons(2) = []; Fx = Rd.react(end - numel(y) + 1:end,1);
Pl.pts = [P.a*ones(numel(y),1) y(:) Fx(:) zeros(numel(y),4)]; Rl = plateSolve(Pl);
e = max(abs(Rl.U - Rd.U))/max(abs(Rd.U));
end

function e = eaSecGridQuad()
% EA17: rigid edge d plus a pressure (bending with the membrane state), linear geometry and large deflection: grid against the
% 4-node mesh of the same grid; max |dU| / max |U|. Inf when refused
e = Inf; [~,~,~,roI] = eaSecMat(); P = eaSecPlate(eaSecD(),roI); P.press = [1e-5 0 0 P.a P.b]; r = zeros(1,2);
Pn = P; Pn.nlin = struct('on',true,'steps',4,'tol',1e-11,'maxit',30); Ps = {P,Pn};
try
    for k = 1:2, Ug = eaRun(Ps{k},1).U; Uq = eaRun(Ps{k},2).U; r(k) = max(abs(Ug - Uq))/max(abs(Ug)); end
    e = max(r);
catch
end
end

function P = eaBeam(e,dy)
% in-plane cantilever a x b (isotropic, E 70 GPa, nu 0.3, t 1 mm): left edge fixed, right edge a rigid rail with its pin at
% (a + e, b/2 + dy) holding u = 0, v = 0.1 mm; w and rotations held on the rail nodes
a = 200; b = 20; E = 70e3; nu = 0.3; Q = E/(1 - nu^2)*[1 nu 0; nu 1 0; 0 0 (1 - nu)/2]; ABD = [Q zeros(3); zeros(3) Q/12]; As = 5/6*E/2/(1 + nu)*eye(2);
P = struct('a',a,'b',b,'nx',100,'ny',10,'xs',[],'ys',[],'ABD',ABD,'As',As,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1), ...
    'lines',zeros(0,6),'ipatch',zeros(0,6),'stab',false,'analysis','static','nmodes',2,'I',[0 0 0]);
P.cons = struct('x1',{0,a},'y1',{0,0},'x2',{0,a},'y2',{b,b},'dof',{true(1,5),true(1,5)},'row',{1,2},'disp',{[],[0 0.1 0 0 0]}, ...
    'rail',{[],[a + e, b/2 + dy]});
end

function [kin,ref,eq] = eaRailKin()
% EA10: residual of a rigid-line fit of the rail nodes, of the pin motion, and of the vertical force balance
P = eaBeam(50,5); R = plateSolve(P); k = abs(R.X(:) - P.a) < 1e-9; y = R.Y(k); u = R.u(k); v = R.v(k); s = max(abs([u; v]));
c = [ones(nnz(k),1) y]\u; kin = max([abs([ones(nnz(k),1) y]*c - u); abs(v - mean(v))])/s;   % u linear in y, v uniform
th = -c(2); um = c(1) + c(2)*P.cons(2).rail(2); vm = mean(v) + th*(P.cons(2).rail(1) - P.a);  % rigid motion at the pin
ref = max(abs([um vm] - P.cons(2).disp(1:2)))/0.1; eq = abs(sum(R.react(:,2)))/abs(R.react(2,2));
end

function e = eaRailBeam(arm)
% EA11: relative error of the tip pin force against the Timoshenko cantilever with a rigid arm: v = F (a^3/3 + e a^2 + e^2 a)/EI + F a/(kGA)
P = eaBeam(arm,0); R = plateSolve(P); a = P.a; b = P.b; E = 70e3; G = E/2.6; I = b^3/12;
F = 0.1/((a^3/3 + arm*a^2 + arm^2*a)/(E*I) + a/(5/6*G*b));
e = abs(R.react(2,2))/F - 1;
end

function n = eaRailRefuse()
% EA12: number of the two refusals that come with the expected identifier
P = eaBeam(0,0); P.cons(2).x2 = P.a - 5; ids = {'',''};
try, plateSolve(P); catch err, ids{1} = err.identifier; end
P = eaBeam(0,0); P.nx = 20; P.ny = 4;
try, eaRun(P,2); catch err, ids{2} = err.identifier; end
n = strcmp(ids{1},'plateSolve:railSegment') + strcmp(ids{2},'plateSolveQ:rail');
end

function ok = eaRailGui()
% EA13: right and left edge rail rows of a GUI model -> reference points and motions; railArm survives modelExportOld / modelImportOld
T = 'Rigid rail (free rotation)'; m = modelNew(); [m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
a = m.plate.a; b = m.plate.b; m.plate.railArm = [-10 30]; m.plate.rigidDisp = [0.1 0.2];
m.plate.constraints(1,2) = {T}; m.plate.constraints(1,8:12) = num2cell(logical(typeFlags(T,'v')));
m.plate.constraints(2,2) = {T}; m.plate.constraints(2,8:12) = num2cell(logical(typeFlags(T,'v')));
P = modelPlateInput(m); cR = P.cons([P.cons.row] == 2); cL = P.cons([P.cons.row] == 1);
ok = isequal(cR.rail,[a - 10, b/2 + 30]) && isequal(cL.rail,[10, b/2 - 30]) && isequal(cR.disp,[0.1 0.2 0 0 0]) && ...
    isequal(cL.disp,[-0.1 -0.2 0 0 0]) && isequal(cR.dof,logical([1 1 0 0 0])) && isempty(P.cons([P.cons.row] == 3).rail);
m2 = modelImportOld(modelNew(),modelExportOld(m)); ok = ok && isequal(m2.plate.railArm,[-10 30]);
end

function e = eaNormalOnly()
% EA9: Inf when a flag or the prescribed displacement is wrong, else the relative error of the platen reaction
T = 'Rigid edge (normal only)'; d = 0.05; m = modelNew(); [m.res.R,m.res.L,m.res.M,m.res.H,m.res.F] = modelLaminate(m);
a = m.plate.a; b = m.plate.b; m.plate.rigidDisp = [d 0.3]; m.plate.p = 0; m.plate.stab = false;
C = @(ty,rg,xy) [{true,ty,rg} num2cell(xy) num2cell(logical(typeFlags(ty,char('h' + 14*(xy(1) == xy(3))))))];   % 'v' on a vertical edge
m.plate.constraints = [C('Clamped','Left edge (x=0)',[0 0 0 b]); C('Roller (in-plane normal)','Left edge (x=0)',[0 0 0 b]); ...
    C('Clamped','Right edge (x=a)',[a 0 a b]); C(T,'Right edge (x=a)',[a 0 a b]); C('Clamped','Bottom edge (y=0)',[0 0 a 0]); ...
    C('Clamped','Top edge (y=b)',[0 b a b]); C('Custom (use DOF flags)','Segment / point',[0 0 0 0])];
m.plate.constraints(end,8:12) = {false true false false false};
P = modelPlateInput(m); c4 = P.cons([P.cons.row] == 4); fh = typeFlags(T,'h');
if ~isscalar(c4) || ~isequal(c4.dof,logical([1 0 0 0 0])) || ~isequal(c4.disp,[d 0.3 0 0 0]) || ~isequal(fh,logical([0 1 0 0 0])), e = Inf; return; end
s = modelPlateSolve(m,'static'); A = m.res.R.ABD(1:3,1:3);
e = abs(s.Res.react(4,1)/((A(1,1) - A(1,2)^2/A(2,2))*d/a*b) - 1);
end


function P = eaStrip(a,b,ABD,As,d,ps)
% strip 0..a x 0..b: w and rotations held on all edges, left edge u = 0, right edge u = d; v held at the corner (0,0) or on all edges (ps)
c = logical([0 0 1 1 1]); fu = c; fu(1) = true; fv = c; fv(2) = ps;
P = struct('a',a,'b',b,'nx',10,'ny',6,'xs',[],'ys',[],'ABD',ABD,'As',As,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1), ...
    'lines',zeros(0,6),'ipatch',zeros(0,6),'stab',false,'analysis','static','nmodes',2,'I',[0 0 0]);
P.cons = struct('x1',{0,a,0,0},'y1',{0,0,0,b},'x2',{0,a,a,a},'y2',{b,b,0,b},'dof',{fu,fu,fv,fv},'row',{1,2,3,4}, ...
    'disp',{[],[d 0 0 0 0],[],[]});
if ~ps, P.cons(end+1) = struct('x1',0,'y1',0,'x2',0,'y2',0,'dof',logical([0 1 0 0 0]),'row',5,'disp',[]); end
end

function P = eaSS(a,b,ABD,As)
% simply supported (hard) plate, left edge u held, v held at the corner (0,0); the right edge row 2 takes the load
fv = typeFlags('Simply supported (hard)','v'); fh = typeFlags('Simply supported (hard)','h'); fl = fv; fl(1) = true;
P = struct('a',a,'b',b,'nx',12,'ny',8,'xs',[],'ys',[],'ABD',ABD,'As',As,'press',zeros(0,5),'pts',zeros(0,7),'NM',zeros(6,1), ...
    'lines',zeros(0,6),'ipatch',zeros(0,6),'stab',false,'analysis','static','nmodes',2,'I',[0 0 0]);
P.cons = struct('x1',{0,a,0,0,0},'y1',{0,0,0,b,0},'x2',{0,a,a,a,0},'y2',{b,b,0,b,0},'dof',{fl,fv,fh,fh,logical([0 1 0 0 0])}, ...
    'row',{1,2,3,4,5},'disp',{[],[],[],[],[]});
end

function R = eaRun(P,s)
% s = 1: grid (plateSolve); s = 2: 4-node general mesh of the same grid (plateSolveQ, or plateEigQ for buckling)
if s == 1, R = plateSolve(P); return; end
PQ = drPQ(P,drMesh(P.a,P.b,P.nx,P.ny,4,0));
for f = {'analysis','nmodes','I','trans'}, if isfield(P,f{1}), PQ.(f{1}) = P.(f{1}); end, end
if strcmp(P.analysis,'buckle'), R = plateEigQ(PQ); else, R = plateSolveQ(PQ); end
end

function r = eaStretch(a,b,ABD,As,d,A,ps)
% EA1 / EA2 relative errors of the stretch reaction: rows linear / large deflection, columns grid / 4-node mesh
Rref = (A(1,1) - ~ps*A(1,2)^2/A(2,2))*d/a*b; r = zeros(2,2); nlo = struct('on',true,'steps',2,'tol',1e-10,'maxit',20);
for s = 1:2
    P = eaStrip(a,b,ABD,As,d,ps); R = eaRun(P,s); r(1,s) = R.react(2,1)/Rref - 1;
    P.nlin = nlo; R = eaRun(P,s); r(2,s) = R.react(2,1)/Rref - 1;
end
end

function et = eaTrans(a,b,ABD,As,d,s)
% EA4 on solver s: |edge u - d f(t_peak)| and the relative difference of the in-plane DOF, large deflection against linear
P = eaStrip(a,b,ABD,As,d,false); P.analysis = 'transient'; P.I = [1.6e-9 0 1.6e-9/12]; P.trans = struct('hist','ramp','td',2e-4,'T',3e-4,'dt',1e-5,'zeta',0);
P.press = [1e-8 0 0 a b];                          % a tiny pressure gives the probe a w history (the peak time)
R = eaRun(P,s); ix = find(abs(R.X(:) - a) < 1e-9); f = R.trans.f(abs(R.trans.t - R.trans.tpeak) < 1e-12);
et = max(abs(R.U(5*(ix - 1) + 1) - d*f(1)));
P.nlin = struct('on',true,'tol',1e-10,'maxit',20); Rn = eaRun(P,s); iu = sort([1:5:numel(R.U) 2:5:numel(R.U)]);
et(2) = max(abs(Rn.U(iu) - R.U(iu)))/max(abs(R.U(iu)));
end

function [dz,cw] = eaZero(a,b,ABD,As,d)
% EA5: max |dU| with all disp = 0 against no disp (both solvers); cw = the conflict warning appears on both solvers
dz = zeros(1,2); cw = true;
for s = 1:2
    P = eaSS(a,b,ABD,As); P.press = [0.01 0 0 a b]; R0 = eaRun(P,s);
    for c = 1:numel(P.cons), P.cons(c).disp = zeros(1,5); end
    dz(s) = max(abs(eaRun(P,s).U - R0.U));
    P = eaStrip(a,b,ABD,As,d,true); P.cons(3).dof(1) = true;   % the bottom edge holds u = 0 at the moved corner (a,0)
    R = eaRun(P,s); cw = cw && any(contains(R.warn,'prescribed'));
end
end

function e = eaBase(s,mode,n)
% EA18-EA21: SS square plate a = 200, h = 2 (isotropic aluminium), n x n, all edges hold u, v, w and move in w as W f(t) (table);
% f = 1 - cos(Omega t), Omega = w11 / 2.5 (zero start). 'cf': centre w against W f + sum q_mn, q_mn = -G W Omega^2 / (w^2 - Omega^2)
% (cos Omega t - cos w t), G = 16 / (pi^2 m n); 'rel': against W f + the fixed plate under the pressure -rho h W f''(t); 'nlrel':
% 'rel' with large deflection on the moving plate (W / h = 1e-3); 'reld': 'rel' with zeta = 0.02 (reference: plus the pressure
% -a0 rho h W f'(t) of the Rayleigh term a0 M); 'slow': smooth ramp over 20 T1, error of the end state.
% Solver s = 1 grid, 2 = 4-node mesh
a = 200; h = 2; E = 70e3; nu = 0.3; rho = 2.7e-9; W = 0.1; if strcmp(mode,'nlrel'), W = 2e-3; end
Q = E/(1 - nu^2)*[1 nu 0; nu 1 0; 0 0 (1 - nu)/2]; D = E*h^3/12/(1 - nu^2); wmn = @(m,k) pi^2*(m^2 + k^2)/a^2*sqrt(D/(rho*h));
T1 = 2*pi/wmn(1,1); td = 2.5*T1; Om = 2*pi/td; dt = T1/80; t = (0:dt:td + 2*dt)'; f = 1 - cos(Om*t);
if strcmp(mode,'slow'), td = 20*T1; t = (0:dt:td + 2*dt)'; f = (1 - cos(pi*min(t,td)/td))/2; end
fu = logical([1 1 1 0 0]); dW = [0 0 W 0 0];
P = struct('a',a,'b',a,'nx',n,'ny',n,'xs',[],'ys',[],'ABD',[Q*h zeros(3); zeros(3) Q*h^3/12],'As',5/6*E/2/(1 + nu)*h*eye(2),'press',zeros(0,5), ...
    'pts',zeros(0,7),'NM',zeros(6,1),'lines',zeros(0,6),'ipatch',zeros(0,6),'stab',false,'analysis','transient','nmodes',2,'I',[rho*h 0 rho*h^3/12]);
P.cons = struct('x1',{0,a,0,0},'y1',{0,0,0,a},'x2',{0,a,a,a},'y2',{a,a,0,a},'dof',{fu,fu,fu,fu},'row',{1,2,3,4},'disp',{dW,dW,dW,dW});
P.trans = struct('hist','table','table',[t f],'td',td,'T',td,'dt',dt,'zeta',0.02*strcmp(mode,'reld')); Pf = P;
if strcmp(mode,'nlrel'), P.nlin = struct('on',true,'tol',1e-8,'maxit',30); end
R = eaRun(P,s); wp = R.trans.wp(:); tt = R.trans.t(:); wr = wp - W*(1 - cos(Om*tt));
switch mode
    case 'slow', e = abs(wp(end)/W - 1); return
    case 'cf'
        q = 0*tt;
        for m = 1:2:15, for k = 1:2:15, w = wmn(m,k); q = q - 16/(pi^2*m*k)*W*Om^2/(w^2 - Om^2)*(cos(Om*tt) - cos(w*tt))*sin(m*pi/2)*sin(k*pi/2); end, end
    otherwise
        for c = 1:4, Pf.cons(c).disp = []; end
        Pf.press = [-rho*h*W*Om^2 0 0 a a]; Pf.trans.table = [t cos(Om*t)]; q = eaRun(Pf,s).trans.wp(:);
        Pf.press(1) = -R.trans.ray(1)*rho*h*W*Om; Pf.trans.table = [t sin(Om*t)]; if strcmp(mode,'reld'), q = q + eaRun(Pf,s).trans.wp(:); end
end
e = max(abs(wr - q))/max(abs(q));
end

function e = eaOrder(a,b,ABD,As,d)
% EA22: rows 1-4 of eaStrip (right edge moves u = d) with the bottom edge holding u as well, solved in the order 1 2 3 4 and 3 1 2 4
e = 0;
for s = 1:2
    P = eaStrip(a,b,ABD,As,d,true); P.cons(3).dof(1) = true; R1 = eaRun(P,s); P.cons = P.cons([3 1 2 4]); R2 = eaRun(P,s);
    ic = 5*(find(abs(R1.X(:) - a) < 1e-9 & abs(R1.Y(:)) < 1e-9) - 1) + 1;
    e = max(e,max(abs(R1.U - R2.U)) + abs(R1.U(ic) - d));
end
end

function n = eaClash(a,b,ABD,As,d)
% EA23: the bottom edge moves u = 2 d and holds the corner the right edge moves by d: refusals with the identifier and both rows
% named; with u = d at both: no warning for the shared corner (row 2)
n = 0;
for s = 1:2
    P = eaStrip(a,b,ABD,As,d,true); P.cons(3).dof(1) = true; P.cons(3).disp = [2*d 0 0 0 0];
    try, eaRun(P,s); catch err, n = n + (strcmp(err.identifier,'plateSolve:prescribedConflict') && contains(err.message,'C2') && contains(err.message,'C3')); end
    P.cons(3).disp = [d 0 0 0 0]; n = n + ~any(startsWith(eaRun(P,s).warn,'C2:'));   % C3 warns at (0,0), where the left edge holds u = 0
end
end
