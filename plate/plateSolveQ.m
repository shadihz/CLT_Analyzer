function Res = plateSolveQ(PQ)
% PLATESOLVEQ  static analysis of a plate on a general quadrilateral mesh (roadmap B2 / B3); separate from plateSolve.
%   Res = plateSolveQ(PQ)  PQ.mesh (plateQuadMesh, plateHoleMesh or plateSkewMesh), PQ.ABD, PQ.As, PQ.cons (segment format of plateSolve: x1 y1 x2 y2 dof row),
%   PQ.press, PQ.pts, PQ.NM (see plateQuadAssemble), PQ.stab (weak in-plane springs, default true), PQ.nlin (large deflection),
%   PQ.analysis = 'transient' with PQ.trans and PQ.I as plateSolve (linear, Newmark; Res.trans as on the grid, the result at the peak).
%   A constraint acts on the mesh nodes that lie on its segment; a point constraint must coincide with a node.
%   Inclined edges: a constraint may carry the optional field tang = unit tangent [tx ty]; its flags dof then refer to the LOCAL frame of the
%   edge [u_t u_n w b_t b_n] (translations along / normal to the edge, rotations b_t = bx*tx + by*ty and b_n = -bx*ty + by*tx, i.e. the slope
%   components along and normal to the edge). A simply supported (hard) edge locks w and b_t. Where two edges with different tangents meet,
%   both components of the affected pair are locked. Large deflection is not available with inclined constraints.
%   Result: nodal vectors u v w bx by (nn x 1), X Y (nn x 1), nodes (E x 4), react (one row [Rx Ry Rz Mbx Mby] per constraint row, global
%   components), sumLoad, sumReact, nd, nfixed, nmpc (0), active, a, b, mesh, quad (true).
%   PQ.sec (optional, roadmap X44): nonlinear in-plane shear as in plateSolve (static analysis, with or without large deflection; Res.secant).
%   Steps (plate/private): quadConstraints, quadFrameT, quadSecant, quadStab, quadSolve, quadSprings, quadReactions, quadResultNL.
% Module: plate (public)  |  used by: validation, <GUI>
refuseSecantQ(PQ);                                % nonlinear in-plane shear (E9): static analysis only
m = PQ.mesh; nn = m.nn; nd = 5*nn; tol = 1e-6*max(m.a,m.b);
[K,F,edof,info] = plateQuadAssemble(PQ);
m = nlImperfection(PQ,m,edof,@(Pb) plateEigQ(Pb).buck.W(:,1));   % initial imperfection w0 (X79): the lowest buckling mode
[owner,fixed,st,warnC] = quadConstraints(PQ,m,nd,tol);
[T,useT] = quadFrameT(st,nd);
[U0,wP] = prescribedU(PQ.cons,fixed,owner,@(cs) quadConstraints(setfield(PQ,'cons',cs),m,nd,tol)); warnC = [warnC wP];   % rigid edge motion (X96), edge frames
if useT, Kp = T'*K*T; Fp = T'*F; else, Kp = K; Fp = F; end
if isfield(PQ,'trans') && any(info.Fw), PQ.trans.Fw = info.Fw; if useT, PQ.trans.Fw = T'*info.Fw; end, end   % the weight is a dead load in the transient (X105)
free = find(~fixed);
[K,Kp,sec] = quadSecant(PQ,K,Kp,Fp,free,edof,T,useT,U0);   % nonlinear in-plane shear without large deflection (X44): the secant stiffness
[Kf,ks,inpl] = quadStab(PQ,K,Kp(free,free),free,nn);
[Up,m,nlOn,nlinfo,fintNL,tr] = quadSolve(PQ,m,Kf,Kp,Fp,free,edof,useT,nd,T,U0);
U = T*Up; if ~isempty(tr), F = (F - info.Fw)*tr.ftp + info.Fw; Res.trans = rmfield(tr,'ftp'); end
if ~isempty(nlinfo), F = F*nlinfo.lambda(end); end   % the load of the last step (an arc-length path may end below the full load, X91)   % transient: the load at the peak (reactions), saved states (playback)
if any(~isfinite(U)) || max(abs(U)) > 1e9 || contains(lower(lastwarn),'singular'), error('plateSolveQ:singular','The model is singular or unstable (rigid-body motion): check the supports.'); end
quadSprings(F,T,Up,free,inpl,ks,nd);
if ~isempty(fintNL), Rf = fintNL - F; else, Rf = K*U - F; end   % large deflection, static or transient (fint at the peak, X64)
if useT, Rp = T'*Rf; else, Rp = Rf; end
rea = quadReactions(Rp,owner,st,numel(PQ.cons));
Res.mesh = m; Res.U = U; Res.F = F; Res.edof = edof; Res.nodes = m.quads; Res.X = m.X(:,1); Res.Y = m.X(:,2);
Res.u = U(1:5:end); Res.v = U(2:5:end); Res.w = U(3:5:end); Res.bx = U(4:5:end); Res.by = U(5:5:end);
Res.nd = nd; Res.nfixed = nnz(fixed); Res.nmpc = 0; Res.active = true(m.E,1); Res.a = m.a; Res.b = m.b; Res.react = rea; Res.consRow = [PQ.cons.row];
Res.sumLoad = [sum(F(1:5:end)) sum(F(2:5:end)) sum(F(3:5:end))]; Res.sumReact = sum(rea,1); Res.snap = info.snap; Res.quad = true; Res.warn = warnC;
if any(info.Fw), Res.weight = weightSum(info.Fw,Res.X,Res.Y,PQ.grav); end   % weight, mass and its centre (X105)
Res = quadResultNL(Res,PQ,nlOn,nlinfo,sec);    % large deflection (Res.nl, Res.e6c) and nonlinear in-plane shear (Res.secant, X44)
Res = quadGradients(Res,m);                    % gradient operators for the interlaminar recovery (left out on a 1 x 1 mesh)
end
