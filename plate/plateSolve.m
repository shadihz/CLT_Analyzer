function Res = plateSolve(P)
% Module: plate (public)  |  used by: <GUI>
% P: a,b,nx,ny,ABD,As, cons(struct x1,y1,x2,y2,dof,row), press[p x1 y1 x2 y2], pts[x y Fx Fy Fz Mbx Mby],
%    NM (6x1 hygrothermal resultants), stab (logical), cut (optional rows [1 x1 y1 x2 y2] rectangle, [2 xc yc r 0] circle or [3 xroot yroot alpha rho edge] V-notch, edge optional)
%    Steps (plate/private): solveMode, plateGeom, plateStiffness, plateLoads, plateConstraints, plateStab, plateMpc, then plateModal
%    or plateStaticSolve, plateSprings, plateReactions, plateStaticResult and plateBuckling.
%    P.sec (optional, roadmap E9): nonlinear in-plane shear, struct R, L, ro ([K n] per material row), steps: plateSecant; the
%    result then has Res.secant (secant ratio per element and ply, strains, iterations, load history). With P.nlin.on (X43) the
%    large-deflection path takes it (plateNLSolve, consistent tangent) and Res.secant holds the ratios of every Newton step (nlSecant).
[amode,isR,md.nlin,md.nlOn,md.trOn,md.secOn,md.nlSec] = solveMode(P);
g = plateGeom(P); nd = g.nd;
g.mesh = nlImperfection(P,g.mesh,g.edof,@(Pb) plateSolve(Pb).buck.W(:,:,1));   % initial imperfection w0 (X79): the lowest buckling mode
K = plateStiffness(P,g,isR);
[F,Fw] = plateLoads(P,g); if md.trOn && any(Fw), P.trans.Fw = Fw; end   % the weight is a dead load in the transient (X105)
[fixed,owner,mpc,warn] = plateConstraints(P,g);
[U0,wP] = prescribedU(P.cons,fixed,owner,@(cs) plateConstraints(setfield(P,'cons',cs),g)); warn = [warn wP];   % rigid edge motion (X96)
for k = find(g.orph)', fixed(5*(k-1)+(1:5)) = true; end   % nodes of removed elements carry no stiffness
if isR                                            % zigzag amplitudes follow the rotation flags of their node: psix with bx, psiy with by
    F = [F; zeros(2*g.nn,1)]; fz = [fixed(4:5:nd) | ~P.rzt.on(1), fixed(5:5:nd) | ~P.rzt.on(2)]';   % shortcut: off-node points of a support do not hold psi; supports along mesh lines are exact
    fixed = [fixed; fz(:)]; owner = [owner; zeros(2*g.nn,1)];
end
U0(end+1:numel(fixed)) = 0;
free = find(~fixed); map = zeros(numel(fixed),1); map(free) = 1:numel(free);
if isempty(free), error('All DOFs are constrained.'); end
if md.secOn                                       % nonlinear in-plane shear (roadmap E9): secant stiffness per element, load steps
    [st,sec] = plateSecant(P,g,md,F,fixed,free,map,mpc,amode,U0); K = st.K; Kf = st.Kf; uv = st.uv; ks = st.ks; mpc = st.mpc; Uf = st.Uf;
    tr = []; nlinfo = []; fintNL = []; warn = [warn sec.warn];
else
    dK = full(diag(K));
    [Kf,uv,ks] = plateStab(P,amode,fixed,dK,g,map,K(free,free));
    [Kf,mpc] = plateMpc(mpc,fixed,dK,map,Kf); [Fm,mpc] = mpcPrescribed(F,mpc,P.cons);
    if strcmp(amode,'modal'), Res = plateModal(P,g,Kf,free); return; end   % free vibration: no static solve
    [Uf,F,tr,nlinfo,fintNL,U0] = plateStaticSolve(P,g,md,K,Kf,F,free,map,U0,Fm);
end
U = U0; U(free) = Uf;                            % prescribed values on the fixed DOF (X96; at the peak in a transient)
springF = plateSprings(P,U,F,uv,ks);
if ~isempty(fintNL), Rf = fintNL - F; else, Rf = K*U - F; end   % large deflection, static or transient (X64)
rea = plateReactions(Rf,U,numel(P.cons),fixed,owner,mpc);
Res = plateStaticResult(P,g,struct('U',U,'F',F,'rea',rea,'fixed',fixed,'free',free,'nmpc',numel(mpc.act),'warn',{warn}, ...
    'springF',springF,'isR',isR,'nlOn',md.nlOn,'nlSec',md.nlSec,'trOn',md.trOn,'nlinfo',nlinfo,'tr',tr));
if md.secOn, Res.secant = sec; end
if any(Fw), Res.weight = weightSum(Fw,Res.X,Res.Y,P.grav); end   % weight, mass and its centre (X105)
if hasZones(P), Res.zone = zoneResult(P,g,U); end   % laminate zones (X33): zone and resultants per element
if strcmp(amode,'buckle'), Res.buck = plateBuckling(P,g,U,Kf,free); end   % linear buckling (reference = the static load case just solved)
end
