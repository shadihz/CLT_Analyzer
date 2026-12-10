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
rows(end+1,:) = rec('EA5 zero prescribed displacement changes nothing (grid and 4-node mesh, max |dU|) and a node held by two rows with different values warns (both solvers)',0, ...
    max(dz) + ~cw,0,sprintf('roadmap X96: max |dU| %g, warning %d',max(dz),cw));
% EA6 refused: nonlinear in-plane shear (secant path) with a nonzero prescribed displacement
P = eaStrip(a,b,ABD,As,d,false); P.sec = struct('R',[],'L',[],'ro',[],'steps',2); msg = '';
try, plateSolve(P); catch err, msg = err.identifier; end
rows(end+1,:) = rec('EA6 a prescribed displacement with nonlinear in-plane shear is refused with a message (plateSolve:prescribedSecant)',1, ...
    double(strcmp(msg,'plateSolve:prescribedSecant')),0,sprintf('roadmap X96: %s',msg));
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
