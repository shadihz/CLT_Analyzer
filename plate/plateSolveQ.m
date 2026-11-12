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
%   Steps (plate/private): quadConstraints, quadFrameT, quadStab, quadSolve, quadSprings, quadReactions.
% Module: plate (public)  |  used by: validation, <GUI>
refuseSecantQ(PQ);                                % nonlinear in-plane shear (E9) not on these meshes yet
m = PQ.mesh; nn = m.nn; nd = 5*nn; tol = 1e-6*max(m.a,m.b);
[K,F,edof,info] = plateQuadAssemble(PQ);
[owner,fixed,st,warnC] = quadConstraints(PQ,m,nd,tol);
[T,useT] = quadFrameT(st,nd);
if useT, Kp = T'*K*T; Fp = T'*F; else, Kp = K; Fp = F; end
free = find(~fixed);
[Kf,ks,inpl] = quadStab(PQ,K,Kp(free,free),free,nn);
[Up,m,nlOn,nlinfo,fintNL,tr] = quadSolve(PQ,m,Kf,Kp,Fp,free,edof,useT,nd,T);
U = T*Up; if ~isempty(tr), F = F*tr.ftp; end           % transient: the load at the time of the peak, for the reactions
if any(~isfinite(U)) || max(abs(U)) > 1e9 || contains(lower(lastwarn),'singular'), error('plateSolveQ:singular','The model is singular or unstable (rigid-body motion): check the supports.'); end
quadSprings(F,T,Up,free,inpl,ks,nd);
if nlOn, Rf = fintNL - F; else, Rf = K*U - F; end
if useT, Rp = T'*Rf; else, Rp = Rf; end
rea = quadReactions(Rp,owner,st.frame,numel(PQ.cons));
Res.mesh = m; Res.U = U; Res.F = F; Res.edof = edof; Res.nodes = m.quads; Res.X = m.X(:,1); Res.Y = m.X(:,2);
Res.u = U(1:5:end); Res.v = U(2:5:end); Res.w = U(3:5:end); Res.bx = U(4:5:end); Res.by = U(5:5:end);
Res.nd = nd; Res.nfixed = nnz(fixed); Res.nmpc = 0; Res.active = true(m.E,1); Res.a = m.a; Res.b = m.b; Res.react = rea; Res.consRow = [PQ.cons.row];
Res.sumLoad = [sum(F(1:5:end)) sum(F(2:5:end)) sum(F(3:5:end))]; Res.sumReact = sum(rea,1); Res.snap = info.snap; Res.quad = true; Res.warn = warnC;
if nlOn, Res.nl = nlinfo; Res.e6c = plateNLStrainQ(U(edof),m); end
if ~isempty(tr), Uh = zeros(nd,size(tr.Us,2)); Uh(free,:) = tr.Us; tr.Uhist = num2cell(T*Uh,1); Res.trans = rmfield(tr,{'Us','ftp'}); end   % saved states (full DOF, global axes) for playback
[Gx,Gy] = plateQuadGradient(m); Res.mesh.Gq = struct('x',Gx,'y',Gy);          % gradient operators for the interlaminar recovery (computed once)
end
