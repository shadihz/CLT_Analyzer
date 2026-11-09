function Res = plateSolve(P)
% Module: plate (public)  |  used by: <GUI>
% P: a,b,nx,ny,ABD,As, cons(struct x1,y1,x2,y2,dof,row), press[p x1 y1 x2 y2], pts[x y Fx Fy Fz Mbx Mby],
%    NM (6x1 hygrothermal resultants), stab (logical), cut (optional rows [1 x1 y1 x2 y2] rectangle, [2 xc yc r 0] circle or [3 xroot yroot alpha rho edge] V-notch, edge optional)
%    Steps (plate/private): solveMode, plateGeom, plateStiffness, plateLoads, plateConstraints, plateStab, plateMpc, then plateModal
%    or plateStaticSolve, plateSprings, plateReactions, plateStaticResult and plateBuckling.
[amode,isR,md.nlin,md.nlOn,md.trOn] = solveMode(P);
g = plateGeom(P); nd = g.nd;
K = plateStiffness(P,g,isR);
F = plateLoads(P,g);
[fixed,owner,mpc,warn] = plateConstraints(P,g);
for k = find(g.orph)', fixed(5*(k-1)+(1:5)) = true; end   % nodes of removed elements carry no stiffness
if isR                                            % zigzag amplitudes follow the rotation flags of their node: psix with bx, psiy with by
    F = [F; zeros(2*g.nn,1)]; fz = [fixed(4:5:nd) | ~P.rzt.on(1), fixed(5:5:nd) | ~P.rzt.on(2)]';   % shortcut: off-node points of a support do not hold psi; supports along mesh lines are exact
    fixed = [fixed; fz(:)]; owner = [owner; zeros(2*g.nn,1)];
end
free = find(~fixed); map = zeros(numel(fixed),1); map(free) = 1:numel(free);
if isempty(free), error('All DOFs are constrained.'); end
dK = full(diag(K));
[Kf,uv,ks] = plateStab(P,amode,fixed,dK,g,map,K(free,free));
[Kf,mpc] = plateMpc(mpc,fixed,dK,map,Kf);
if strcmp(amode,'modal'), Res = plateModal(P,g,Kf,free); return; end   % free vibration: no static solve
[Uf,F,tr,nlinfo,fintNL] = plateStaticSolve(P,g,md,K,Kf,F,free,map);
U = zeros(numel(fixed),1); U(free) = Uf;
springF = plateSprings(P,U,F,uv,ks);
if md.nlOn, Rf = fintNL - F; else, Rf = K*U - F; end
rea = plateReactions(Rf,U,numel(P.cons),fixed,owner,mpc);
Res = plateStaticResult(P,g,struct('U',U,'F',F,'rea',rea,'fixed',fixed,'free',free,'nmpc',numel(mpc.act),'warn',{warn}, ...
    'springF',springF,'isR',isR,'nlOn',md.nlOn,'trOn',md.trOn,'nlinfo',nlinfo,'tr',tr));
if strcmp(amode,'buckle'), Res.buck = plateBuckling(P,g,U,Kf,free); end   % linear buckling (reference = the static load case just solved)
end
