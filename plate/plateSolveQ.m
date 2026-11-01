function Res = plateSolveQ(PQ)
% PLATESOLVEQ  static analysis of a plate on a general quadrilateral mesh (roadmap B2 / B3); separate from plateSolve.
%   Res = plateSolveQ(PQ)  PQ.mesh (plateQuadMesh, plateHoleMesh or plateSkewMesh), PQ.ABD, PQ.As, PQ.cons (segment format of plateSolve: x1 y1 x2 y2 dof row),
%   PQ.press, PQ.pts, PQ.NM (see plateQuadAssemble), PQ.stab (weak in-plane springs, default true), PQ.nlin (large deflection).
%   A constraint acts on the mesh nodes that lie on its segment; a point constraint must coincide with a node.
%   Inclined edges: a constraint may carry the optional field tang = unit tangent [tx ty]; its flags dof then refer to the LOCAL frame of the
%   edge [u_t u_n w b_t b_n] (translations along / normal to the edge, rotations b_t = bx*tx + by*ty and b_n = -bx*ty + by*tx, i.e. the slope
%   components along and normal to the edge). A simply supported (hard) edge locks w and b_t. Where two edges with different tangents meet,
%   both components of the affected pair are locked. Large deflection is not available with inclined constraints.
%   Result: nodal vectors u v w bx by (nn x 1), X Y (nn x 1), nodes (E x 4), react (one row [Rx Ry Rz Mbx Mby] per constraint row, global
%   components), sumLoad, sumReact, nd, nfixed, nmpc (0), active, a, b, mesh, quad (true).
% Module: plate (public)  |  used by: validation, <GUI>
m = PQ.mesh; nn = m.nn; nd = 5*nn; tol = 1e-6*max(m.a,m.b);
[K,F,edof,info] = plateQuadAssemble(PQ);
nc = numel(PQ.cons); owner = zeros(nd,1); fixed = false(nd,1); warnC = {};
edgesM = sort([m.quads(:,[1 2]); m.quads(:,[2 3]); m.quads(:,[3 4]); m.quads(:,[4 1])],2);
frame = zeros(nn,2); has = false(nn,2); req = false(nn,2,2); conf = false(nn,2); ownP = zeros(nn,2,2); cConf = zeros(nn,2);   % pair 1 = u,v ; pair 2 = bx,by
for c = 1:nc
    s = PQ.cons(c); p1 = [s.x1 s.y1]; v = [s.x2 s.y2] - p1; L2 = dot(v,v);
    if L2 < tol^2
        d = hypot(m.X(:,1) - p1(1),m.X(:,2) - p1(2)); on = d < tol;
        if ~any(on), error('plateSolveQ:point','Constraint row %d: a point constraint must coincide with a mesh node (nearest node %.3g mm away).',s.row,min(d)); end
    else
        t = ((m.X(:,1) - p1(1))*v(1) + (m.X(:,2) - p1(2))*v(2))/L2;
        d = hypot(m.X(:,1) - (p1(1) + t*v(1)),m.X(:,2) - (p1(2) + t*v(2))); on = d < tol & t > -1e-9 & t < 1 + 1e-9;
    end
    idx = find(on); if L2 >= tol^2 && numel(idx) < 2, error('plateSolveQ:line','Constraint row %d: the line touches %d mesh node(s), so it would not act: on this mesh a support must follow mesh nodes (plate or notch edges).',s.row,numel(idx)); end
    if L2 >= tol^2                                               % touched nodes must be neighbours and reach the line ends, or the line only acts at those nodes
        [ts,o] = sort(t(idx)); ids = idx(o); gapOK = ismember(sort([ids(1:end-1) ids(2:end)],2),edgesM,'rows');
        if isfield(m,'notch'), mid = (m.X(ids(1:end-1),:) + m.X(ids(2:end),:))/2; gapOK = gapOK | inpolygon(mid(:,1),mid(:,2),m.notch.poly(:,1),m.notch.poly(:,2)); end   % the notch mouth is a real gap
        if ~all(gapOK) || ts(1) + 1 - ts(end) > max(diff(ts)), warnC{end+1} = sprintf('Support row %d acts only at %d mesh nodes, not along its whole line: on this mesh a support must follow mesh lines.',s.row,numel(idx)); end %#ok<AGROW>
    end
    phi = 0; if isfield(s,'tang') && ~isempty(s.tang), phi = mod(atan2(s.tang(2),s.tang(1)),pi); if phi > pi - 1e-12, phi = 0; end, end
    if s.dof(3), dd = 5*(idx - 1) + 3; fresh = owner(dd) == 0; owner(dd(fresh)) = c; fixed(dd) = true; end
    for p = 1:2
        lf = logical(s.dof(3*p - 2 + (0:1)));                    % pair 1: dof 1,2 ; pair 2: dof 4,5
        if ~any(lf), continue; end
        for n = idx'
            if ~has(n,p)
                has(n,p) = true; frame(n,p) = phi; req(n,p,:) = lf; ownP(n,p,lf) = c;
            elseif abs(frame(n,p) - phi) < 1e-9
                nw = lf(:) & ~squeeze(req(n,p,:)); req(n,p,:) = squeeze(req(n,p,:)) | lf(:); ownP(n,p,nw) = c;
            else
                conf(n,p) = true; cConf(n,p) = c;
            end
        end
    end
end
for p = 1:2                                                                  % conflicting frames: lock both global components
    for n = find(conf(:,p))'
        frame(n,p) = 0; has(n,p) = true; req(n,p,:) = true;
        for q = 1:2, if ownP(n,p,q) == 0, ownP(n,p,q) = cConf(n,p); end, end
    end
end
for p = 1:2
    for q = 1:2
        nodes = find(has(:,p) & req(:,p,q)); dd = 5*(nodes - 1) + (p == 1)*q + (p == 2)*(3 + q);
        owner(dd) = squeeze(ownP(nodes,p,q)); fixed(dd) = true;
    end
end
rotN = find(any(abs(frame) > 1e-12,2)); Ti = 1:nd; Tj = 1:nd; Tv = ones(1,nd);   % frame transformation  U = T*U' (identity without inclined constraints)
for p = 1:2
    for n = find(abs(frame(:,p)) > 1e-12 & has(:,p))'
        i1 = 5*(n - 1) + 3*(p - 1) + 1; i2 = i1 + 1; cs = cos(frame(n,p)); sn = sin(frame(n,p));
        Tv([i1 i2]) = cs; Ti = [Ti i1 i2]; Tj = [Tj i2 i1]; Tv = [Tv -sn sn];
    end
end
useT = ~isempty(rotN); T = sparse(Ti,Tj,Tv,nd,nd);
if useT, Kp = T'*K*T; Fp = T'*F; else, Kp = K; Fp = F; end
free = find(~fixed); Kf = Kp(free,free); ks = 0; inpl = [];
if ~isfield(PQ,'stab') || PQ.stab
    inpl = find(ismember(free,[5*(0:nn-1)' + 1; 5*(0:nn-1)' + 2])); dK = full(diag(K)); ks = 1e-9*mean(dK(1:5:end));   % as plateSolve; the maximum would follow the tiniest element of a graded mesh
    Kf = Kf + sparse(inpl,inpl,ks*ones(numel(inpl),1),numel(free),numel(free));
end
lastwarn(''); Up = zeros(nd,1); nlOn = isfield(PQ,'nlin') && ~isempty(PQ.nlin) && isfield(PQ.nlin,'on') && PQ.nlin.on;   % large-deflection path (von Karman)
if nlOn
    if useT, error('plateSolveQ:nlInclined','Large deflection is not available with constraints on inclined edges yet.'); end
    if isfield(PQ,'NM') && any(PQ.NM(:) ~= 0), error('plateSolveQ:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
    m.pre = plateQuadPre(m);
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - Kp(free,free),Fp(free),free,nd,m,PQ.ABD,PQ.As,true(m.E,1),edof,PQ.nlin); Up(free) = Uf;
else
    Up(free) = Kf\Fp(free);
end
U = T*Up;
if any(~isfinite(U)) || max(abs(U)) > 1e9 || contains(lower(lastwarn),'singular'), error('plateSolveQ:singular','The model is singular or unstable (rigid-body motion): check the supports.'); end
Fsp = zeros(nd,1); Fsp(free(inpl)) = ks*Up(free(inpl)); Fsp = T*Fsp; springF = [sum(Fsp(1:5:end)) sum(Fsp(2:5:end))];   % in-plane loads must be carried by constraints, not by the weak springs
Lip = [sum(F(1:5:end)) sum(F(2:5:end))];
if norm(Lip) > 1e-9*(1 + norm(F)) && norm(springF) > 1e-3*norm(Lip)
    error('plateSolveQ:inplane','In-plane loads (net Fx = %.4g N, Fy = %.4g N) are not carried by any in-plane constraint - only the weak stabilisation springs hold the plate. Constrain u and v on a support (type "Fixed (all DOF)" or "In-plane fixed (u,v)"); note that "Clamped" locks only w, bx, by.',Lip(1),Lip(2));
end
if nlOn, Rf = fintNL - F; else, Rf = K*U - F; end
if useT, Rp = T'*Rf; else, Rp = Rf; end
rea = zeros(nc,5);
for dd = find(owner > 0)'
    c = owner(dd); k = mod(dd - 1,5) + 1; n = ceil(dd/5);
    if k == 3, rea(c,3) = rea(c,3) + Rp(dd);
    elseif k <= 2, ph = frame(n,1); rea(c,1:2) = rea(c,1:2) + Rp(dd)*[cos(ph) sin(ph)]*(k == 1) + Rp(dd)*[-sin(ph) cos(ph)]*(k == 2);
    else, ph = frame(n,2); rea(c,4:5) = rea(c,4:5) + Rp(dd)*[cos(ph) sin(ph)]*(k == 4) + Rp(dd)*[-sin(ph) cos(ph)]*(k == 5);
    end
end
Res.mesh = m; Res.U = U; Res.F = F; Res.edof = edof; Res.nodes = m.quads; Res.X = m.X(:,1); Res.Y = m.X(:,2);
Res.u = U(1:5:end); Res.v = U(2:5:end); Res.w = U(3:5:end); Res.bx = U(4:5:end); Res.by = U(5:5:end);
Res.nd = nd; Res.nfixed = nnz(fixed); Res.nmpc = 0; Res.active = true(m.E,1); Res.a = m.a; Res.b = m.b; Res.react = rea; Res.consRow = [PQ.cons.row];
Res.sumLoad = [sum(F(1:5:end)) sum(F(2:5:end)) sum(F(3:5:end))]; Res.sumReact = sum(rea,1); Res.snap = info.snap; Res.quad = true; Res.warn = warnC;
for r = 1:numel(info.snap)                                                      % a load far from any node (inside a hole, off the plate) moved a long way
    [~,ie] = min((m.xc - PQ.pts(r,1)).^2 + (m.yc - PQ.pts(r,2)).^2);
    if info.snap(r) > sqrt(m.area(ie)), Res.warn{end+1} = sprintf('Point load %d moved %.3g mm to the nearest node: it lies in a cutout or off the plate.',r,info.snap(r)); end
end
if nlOn, Res.nl = nlinfo; Res.e6c = plateNLStrainQ(U(edof),m); end
[Gx,Gy] = plateQuadGradient(m); Res.mesh.Gq = struct('x',Gx,'y',Gy);          % gradient operators for the interlaminar recovery (computed once)
end
