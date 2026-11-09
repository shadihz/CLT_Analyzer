function Res = plateSolve(P)
% Module: plate (public)  |  used by: <GUI>
% P: a,b,nx,ny,ABD,As, cons(struct x1,y1,x2,y2,dof,row), press[p x1 y1 x2 y2], pts[x y Fx Fy Fz Mbx Mby],
%    NM (6x1 hygrothermal resultants), stab (logical), cut (optional rows [1 x1 y1 x2 y2] rectangle, [2 xc yc r 0] circle or [3 xroot yroot alpha rho edge] V-notch, edge optional)
a = P.a; b = P.b; nx = P.nx; ny = P.ny;
mesh = plateMesh(P); xs = mesh.xs; ys = mesh.ys; ex = mesh.ex; ey = mesh.ey; nodes = mesh.nodes; nu_ = size(mesh.sizes,1);
nn = (nx+1)*(ny+1); nd = 5*nn; E = nx*ny; tol = 1e-7*max(a,b);
isR = isfield(P,'theory') && strcmpi(P.theory,'rzt');     % refined zigzag theory (roadmap D5): psix, psiy per node in a block after the 5*nn DOF; P.rzt = rztStiffness
if isR && ((isfield(P,'analysis') && ~strcmp(P.analysis,'static')) || (isfield(P,'nlin') && ~isempty(P.nlin) && P.nlin.on))
    error('plateSolve:theory','The refined zigzag theory (RZT) is available for the linear static analysis only (not for natural frequencies, buckling or large deflection yet): choose first-order shear (FSDT) as the plate theory on the Analysis tab for those.');
end
[X,Y] = ndgrid(xs,ys);
Kall = zeros(400,nu_);                                    % one element matrix per distinct element size
for q_ = 1:nu_, Ku_ = plateElemStiff(mesh.sizes(q_,1),mesh.sizes(q_,2),P.ABD,P.As); Kall(:,q_) = Ku_(:); end
edof = zeros(E,20);
for i = 1:4, edof(:,5*(i-1)+(1:5)) = 5*(nodes(:,i)-1) + (1:5); end
% ---- active elements: a cutout removes every element whose centroid lies inside it
active = true(E,1);
if isfield(P,'cut') && ~isempty(P.cut)
    xcE = mesh.xcE; ycE = mesh.ycE;
    for r = 1:size(P.cut,1)
        cu = P.cut(r,:);                 % [1 x1 y1 x2 y2] rectangle  |  [2 xc yc r 0] circle
        if cu(1) == 1
            ins = xcE >= min(cu(2),cu(4)) & xcE <= max(cu(2),cu(4)) & ycE >= min(cu(3),cu(5)) & ycE <= max(cu(3),cu(5));
        elseif cu(1) == 3                % [3 xroot yroot alpha rho edge] V-notch, staircase flanks
            gn = plateNotchOutline(a,b,cu(2),cu(3),cu(4),cu(5),cu(6:end));
            ins = inpolygon(xcE,ycE,gn.poly(:,1),gn.poly(:,2));
        else
            ins = (xcE-cu(2)).^2 + (ycE-cu(3)).^2 <= cu(4)^2;
        end
        active = active & ~ins;
    end
    if ~any(active), error('The cutouts remove the whole plate.'); end
end
aE = double(active(:))';                                  % 1 x E : element on/off
used = false(nn,1); used(unique(nodes(active,:))) = true; orph = ~used;     % nodes that only belong to removed elements
orphM = reshape(orph,nx+1,ny+1);
iK = reshape(kron(edof,ones(20,1))',400*E,1);
jK = reshape(kron(edof,ones(1,20))',400*E,1);
K = sparse(iK,jK,reshape(Kall(:,mesh.sizeId).*aE,400*E,1),nd,nd);
if isR
    Kz = zeros(784,nu_); for q_ = 1:nu_, Ku_ = rztElemStiff(mesh.sizes(q_,1),mesh.sizes(q_,2),P.rzt.C,P.rzt.S); Kz(:,q_) = Ku_(:); end
    edofZ = [edof zeros(E,8)]; for i = 1:4, edofZ(:,20 + 2*(i-1) + (1:2)) = nd + 2*(nodes(:,i)-1) + (1:2); end
    K = sparse(reshape(kron(edofZ,ones(28,1))',784*E,1),reshape(kron(edofZ,ones(1,28))',784*E,1),reshape(Kz(:,mesh.sizeId).*aE,784*E,1),nd + 2*nn,nd + 2*nn);
end

%% loads
F = zeros(nd,1); warn = {}; gq = 1/sqrt(3);
for r = 1:size(P.press,1)
    pr = P.press(r,:);
    if pr(1) == 0, continue; end
    if pr(2) <= tol && pr(3) <= tol && pr(4) >= a-tol && pr(5) >= b-tol
        for i = 1:4
            F = F + accumarray(5*(nodes(:,i)-1)+3,pr(1)*mesh.dxE.*mesh.dyE/4.*aE',[nd 1]);
        end
    else
        for xi = [-gq gq]
            for et = [-gq gq]
                N = shp(xi,et,1,1);
                xc = mesh.xcE + mesh.hxE*xi; yc = mesh.ycE + mesh.hyE*et;
                inside = xc >= pr(2) & xc <= pr(4) & yc >= pr(3) & yc <= pr(5);
                for i = 1:4
                    F = F + accumarray(5*(nodes(:,i)-1)+3,pr(1)*N(i)*mesh.hxE.*mesh.hyE.*(inside.*aE'),[nd 1]);
                end
            end
        end
    end
end
for r = 1:size(P.ipatch,1)
    q = P.ipatch(r,:);          % [qx qy x1 y1 x2 y2]  force per area
    for xi = [-gq gq]
        for et = [-gq gq]
            N = shp(xi,et,1,1);
            xc = mesh.xcE + mesh.hxE*xi; yc = mesh.ycE + mesh.hyE*et;
            inside = xc >= q(3) & xc <= q(5) & yc >= q(4) & yc <= q(6);
            for i = 1:4
                F = F + accumarray(5*(nodes(:,i)-1)+1,q(1)*N(i)*mesh.hxE.*mesh.hyE.*(inside.*aE'),[nd 1]) ...
                      + accumarray(5*(nodes(:,i)-1)+2,q(2)*N(i)*mesh.hxE.*mesh.hyE.*(inside.*aE'),[nd 1]);
            end
        end
    end
end
for r = 1:size(P.lines,1)
    ln = P.lines(r,:);          % [edge s1 s2 qx qy qz]  force per length (1 L,2 R,3 B,4 T)
    ed = ln(1); lo = min(ln(2),ln(3)); hi = max(ln(2),ln(3));
    if ed <= 2, tn = ys; Lt_ = b; else, tn = xs; Lt_ = a; end
    if lo == 0 && hi == 0, hi = Lt_; end
    for k = 1:numel(tn)-1
        t1 = tn(k); t2 = tn(k+1); p_ = max(lo,t1); q_ = min(hi,t2);
        if q_ <= p_, continue; end
        switch ed                                                % element next to this edge segment
            case 1, e_ = 1 + (k-1)*nx;
            case 2, e_ = nx + (k-1)*nx;
            case 3, e_ = k;
            otherwise, e_ = k + (ny-1)*nx;
        end
        if ~active(e_), continue; end                            % edge belongs to a cutout
        Lk = t2 - t1;
        I1 = ((t2-p_)^2 - (t2-q_)^2)/(2*Lk); I2 = ((q_-t1)^2 - (p_-t1)^2)/(2*Lk);
        switch ed
            case 1, i1 = 1 + (k-1)*(nx+1);          i2 = 1 + k*(nx+1);
            case 2, i1 = k*(nx+1);                  i2 = (k+1)*(nx+1);
            case 3, i1 = k;                         i2 = k+1;
            otherwise, i1 = k + ny*(nx+1);          i2 = k + 1 + ny*(nx+1);
        end
        F(5*(i1-1)+(1:3)) = F(5*(i1-1)+(1:3)) + I1*ln(4:6)';
        F(5*(i2-1)+(1:3)) = F(5*(i2-1)+(1:3)) + I2*ln(4:6)';
    end
end
for r = 1:size(P.pts,1)
    x = P.pts(r,1); y = P.pts(r,2);
    if x < -tol || x > a+tol || y < -tol || y > b+tol
        error('plateSolve:pointLoad','Point load %d at (%g, %g) is outside the plate: there is no material there. Move it.',r,x,y);
    end
    [iex,iey,xiL,etL,onMat] = plateLocateActive(mesh,active,nx,a,b,x,y,tol);
    if ~onMat, error('plateSolve:pointLoad','Point load %d at (%g, %g) is in a cutout: there is no material there. Move it.',r,x,y); end
    N = shp(xiL,etL,1,1);
    nd4 = nodes(iex+(iey-1)*nx,:);
    for i = 1:4
        dofs = 5*(nd4(i)-1)+(1:5);
        F(dofs) = F(dofs) + N(i)*P.pts(r,3:7)';
    end
end
if any(P.NM ~= 0)
    fe = zeros(20,nu_);
    for xi = [-gq gq]
        for et = [-gq gq]
            for q_ = 1:nu_, hxq = mesh.sizes(q_,1)/2; hyq = mesh.sizes(q_,2)/2; Bmb = plateB(xi,et,hxq,hyq); fe(:,q_) = fe(:,q_) + Bmb'*P.NM(:)*hxq*hyq; end
        end
    end
    for i = 1:20, F = F + accumarray(edof(:,i),fe(i,mesh.sizeId)'.*aE',[nd 1]); end
end

%% constraints
fixed = false(nd,1); owner = zeros(nd,1);
mDofs = {}; mW = {}; mOwn = []; mD = [];
for c = 1:numel(P.cons)
    cs = P.cons(c); p1 = [cs.x1 cs.y1]; p2 = [cs.x2 cs.y2]; L = norm(p2-p1);
    if any(~isfinite([p1 p2])), warn{end+1} = sprintf('C%d has invalid coordinates.',cs.row); continue; end %#ok<AGROW>
    if L < tol, t = 0; else, t = linspace(0,1,ceil(L/(0.5*min([mesh.dxv mesh.dyv])))+1); end
    if L >= tol                                   % every mesh node on the segment is constrained exactly (graded meshes)
        dv_ = p2 - p1; tn_ = ((X(:)-p1(1))*dv_(1) + (Y(:)-p1(2))*dv_(2))/(L*L);
        dn_ = hypot(X(:) - (p1(1) + tn_*dv_(1)), Y(:) - (p1(2) + tn_*dv_(2)));
        on_ = dn_ < tol & tn_ > -1e-9 & tn_ < 1 + 1e-9;
        t = uniquetol([t, min(max(tn_(on_),0),1)'],1e-12);
    end
    for s = 1:numel(t)
        pt = p1 + t(s)*(p2-p1);
        if pt(1) < -tol || pt(1) > a+tol || pt(2) < -tol || pt(2) > b+tol
            warn{end+1} = sprintf('C%d lies (partly) outside the plate; that part is ignored.',cs.row); continue; %#ok<AGROW>
        end
        pt = min(max(pt,0),[a b]);
        [~,ix] = min(abs(xs-pt(1))); [~,iy] = min(abs(ys-pt(2)));
        if abs(pt(1)-xs(ix)) < tol && abs(pt(2)-ys(iy)) < tol
            n = ix + (iy-1)*(nx+1);
            if L < tol && ~any(any(nodes(active,:) == n,2)), error('plateSolve:pointSupport','Point support C%d at (%g, %g) is in a cutout: there is no material there. Move it.',cs.row,pt(1),pt(2)); end
            for d = find(cs.dof)
                k = 5*(n-1)+d;
                if ~fixed(k), owner(k) = c; end
                fixed(k) = true;
            end
        else
            [iex,iey,xiL,etL] = plateLocate(mesh,pt(1),pt(2)); onMat = active(iex+(iey-1)*nx);
            if L < tol, [iex,iey,xiL,etL,onMat] = plateLocateActive(mesh,active,nx,a,b,pt(1),pt(2),tol); end
            if ~onMat
                if L < tol, error('plateSolve:pointSupport','Point support C%d at (%g, %g) is in a cutout: there is no material there. Move it.',cs.row,pt(1),pt(2)); end
                warn{end+1} = sprintf('C%d has a point inside a cutout (ignored there).',cs.row); continue; %#ok<AGROW>
            end
            Nw = shp(xiL,etL,1,1);
            nd4 = nodes(iex+(iey-1)*nx,:);
            for d = find(cs.dof)
                mDofs{end+1} = 5*(nd4-1)+d; mW{end+1} = Nw; mOwn(end+1) = c; mD(end+1) = d; %#ok<AGROW>
            end
        end
    end
end
for k = find(orph)', fixed(5*(k-1)+(1:5)) = true; end      % nodes of removed elements carry no stiffness
if isR                                            % zigzag amplitudes follow the rotation flags of their node: psix with bx, psiy with by
    F = [F; zeros(2*nn,1)]; fz = [fixed(4:5:nd) | ~P.rzt.on(1), fixed(5:5:nd) | ~P.rzt.on(2)]';   % shortcut: off-node points of a support do not hold psi; supports along mesh lines are exact
    fixed = [fixed; fz(:)]; owner = [owner; zeros(2*nn,1)];
end
free = find(~fixed); map = zeros(numel(fixed),1); map(free) = 1:numel(free);
if isempty(free), error('All DOFs are constrained.'); end
amode = 'static'; if isfield(P,'analysis'), amode = P.analysis; end
dK = full(diag(K));
Kf = K(free,free); Ff = F(free);
if P.stab && ~strcmp(amode,'modal')
    uv = find(~fixed(1:nd) & (mod((1:nd)'-1,5) < 2));
    du_ = dK(1:5:end); ks = 1e-9*mean(du_(used));
    Kf = Kf + sparse(map(uv),map(uv),ks,numel(free),numel(free));
end
I = []; J = []; V = []; act = zeros(0,1); mAl = zeros(1,numel(mDofs));
for m = 1:numel(mDofs)
    dm0 = mDofs{m}(:); w0 = mW{m}(:);
    keep = ~fixed(dm0) & w0 > 1e-12;
    dm = dm0(keep); wm = w0(keep);
    if isempty(dm), continue; end
    al = 1e8*mean(dK(dm)); ii = map(dm);
    [Ii,Jj] = ndgrid(ii,ii); kk = al*(wm*wm');
    I = [I; Ii(:)]; J = [J; Jj(:)]; V = [V; kk(:)]; %#ok<AGROW>
    act(end+1,1) = m; %#ok<AGROW>
    mDofs{m} = dm; mW{m} = wm; mAl(m) = al;
end
if ~isempty(I), Kf = Kf + sparse(I,J,V,numel(free),numel(free)); end

%% free vibration (no static solve needed)
if strcmp(amode,'modal')
    Mall = zeros(400,nu_);
    for q_ = 1:nu_, Mu_ = plateElemMass(mesh.sizes(q_,1),mesh.sizes(q_,2),P.I); Mall(:,q_) = Mu_(:); end
    Mm = sparse(iK,jK,reshape(Mall(:,mesh.sizeId).*aE,400*E,1),nd,nd); Mf = Mm(free,free);
    nmk = max(1,min(P.nmodes,numel(free)-12)); sh = 1;
    [V,d] = eigPairs(Kf + sh*Mf,Mf,nmk+8,'smallest');
    lam = d - sh; fq = sqrt(max(lam,0))/(2*pi);
    keep = find(fq > 0.01); nrig = numel(fq) - numel(keep);
    keep = keep(1:min(nmk,numel(keep)));
    W = zeros(nx+1,ny+1,numel(keep)); typ = cell(1,numel(keep));
    for q = 1:numel(keep)
        phi = zeros(nd,1); phi(free) = V(:,keep(q));
        wv = phi(3:5:end); ip = hypot(phi(1:5:end),phi(2:5:end));
        if norm(wv) >= norm(ip)
            typ{q} = 'bending'; W(:,:,q) = reshape(wv/max(abs(wv)),nx+1,ny+1);
        else
            typ{q} = 'in-plane'; W(:,:,q) = reshape(ip/max(ip),nx+1,ny+1);
        end
    end
    for q = 1:numel(keep), Wq = W(:,:,q); Wq(orphM) = NaN; W(:,:,q) = Wq; end
    Res.a = a; Res.b = b; Res.nx = nx; Res.ny = ny; Res.nd = nd; Res.X = X; Res.Y = Y; Res.mesh = mesh;
    Res.modal = struct('f',fq(keep),'W',W,'type',{typ},'nrigid',nrig);
    return
end

%% solve
lastwarn('');
nlOn = strcmp(amode,'static') && isfield(P,'nlin') && ~isempty(P.nlin) && isfield(P.nlin,'on') && P.nlin.on;   % large-deflection path
if nlOn && any(P.NM(:) ~= 0), error('plateSolve:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
trOn = strcmp(amode,'transient');                 % roadmap E7: linear transient response, Newmark average acceleration
if trOn && isfield(P,'nlin') && ~isempty(P.nlin) && isfield(P.nlin,'on') && P.nlin.on
    error('plateSolve:transient','The transient analysis is linear: switch large deflection off.');
end
if trOn
    Mall = zeros(400,nu_);
    for q_ = 1:nu_, Mu_ = plateElemMass(mesh.sizes(q_,1),mesh.sizes(q_,2),P.I); Mall(:,q_) = Mu_(:); end
    Mm = sparse(iK,jK,reshape(Mall(:,mesh.sizeId).*aE,400*E,1),nd,nd);
    pr_ = [a b]/2; if isfield(P.trans,'probe') && ~isempty(P.trans.probe), pr_ = P.trans.probe; end
    [~,np_] = min((X(:) - pr_(1)).^2 + (Y(:) - pr_(2)).^2); ip_ = map(5*(np_ - 1) + 3);
    U0_ = zeros(numel(free),1); if isfield(P.trans,'U0') && ~isempty(P.trans.U0), U0_ = P.trans.U0(free); end
    [tr,Uf,ftp] = plateNewmark(Kf,Mm(free,free),Ff,U0_,ip_,P.trans);
    F = F*ftp;                                    % the load at the time of the peak, for the reactions below
else
if nlOn
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - K(free,free),Ff,free,nd,mesh,P.ABD,P.As,aE(:) > 0,edof,P.nlin);
else
    Uf = Kf\Ff;                                   % linear solution (unchanged path)
end
end
wmsg = lastwarn;
if any(~isfinite(Uf)) || max(abs(Uf)) > 1e9 || contains(lower(wmsg),'singular')
    error(['Model is under-constrained (rigid-body motion). Provide w-supports at >= 3 non-collinear ' ...
        'points (or an edge + a point) and restrain in-plane motion, or keep in-plane stabilisation on.']);
end
U = zeros(numel(fixed),1); U(free) = Uf;

%% in-plane loads must be carried by constraints, not by the weak stabilisation springs
springF = [0 0];
if P.stab && ~strcmp(amode,'modal')
    ux = uv(mod(uv-1,5) == 0); vy = uv(mod(uv-1,5) == 1);
    springF = -ks*[sum(U(ux)) sum(U(vy))];           % force the springs exert on the plate
end
Lip = [sum(F(1:5:end)) sum(F(2:5:end))];
if norm(Lip) > 1e-9*(1+norm(F)) && norm(springF) > 1e-3*norm(Lip)
    error(['In-plane loads (net Fx = %.4g N, Fy = %.4g N) are not carried by any in-plane constraint - only the weak ' ...
        'stabilisation springs hold the plate, so the displacements and stresses would be meaningless. Constrain u and v ' ...
        'on a support (type "Fixed (all DOF)" or "In-plane fixed (u,v)"); note that "Clamped" locks only w, bx, by.'],Lip(1),Lip(2));
end

%% reactions
if nlOn, Rf = fintNL - F; else, Rf = K*U - F; end
nc = numel(P.cons); rea = zeros(nc,5);
for k = find(fixed)'
    if owner(k) == 0, continue; end
    d = mod(k-1,5)+1; rea(owner(k),d) = rea(owner(k),d) + Rf(k);
end
for q = 1:numel(act)
    m = act(q); viol = mW{m}'*U(mDofs{m});
    rea(mOwn(m),mD(m)) = rea(mOwn(m),mD(m)) - mAl(m)*viol;
end
if isR, psi = U(nd+1:end); U = U(1:nd); F = F(1:nd); end   % the result keeps the FSDT layout; the zigzag amplitudes go to psx, psy
Res.a = a; Res.b = b; Res.nx = nx; Res.ny = ny; Res.nd = nd; Res.X = X; Res.Y = Y; Res.mesh = mesh;
Res.u = reshape(U(1:5:end),nx+1,ny+1); Res.v = reshape(U(2:5:end),nx+1,ny+1);
Res.w = reshape(U(3:5:end),nx+1,ny+1); Res.bx = reshape(U(4:5:end),nx+1,ny+1);
Res.by = reshape(U(5:5:end),nx+1,ny+1);
Res.u(orphM) = NaN; Res.v(orphM) = NaN; Res.w(orphM) = NaN; Res.bx(orphM) = NaN; Res.by(orphM) = NaN;
Res.active = active; Res.orphan = orphM;
Res.U = U; Res.F = F; Res.edof = edof; Res.nodes = nodes; Res.react = rea; Res.consRow = [P.cons.row];
Res.sumLoad = [sum(F(1:5:end)) sum(F(2:5:end)) sum(F(3:5:end))];
if nlOn, Res.nl = nlinfo; Res.e6c = plateNLStrain(U(edof),mesh); end
Res.sumReact = [sum(rea(:,1)) sum(rea(:,2)) sum(rea(:,3))];
Res.springF = springF; Res.nfixed = nnz(fixed) - 5*nnz(orph); Res.nmpc = numel(act); Res.warn = unique(warn);
if isR, Res.psx = reshape(psi(1:2:end),nx+1,ny+1); Res.psy = reshape(psi(2:2:end),nx+1,ny+1); Res.rzt = P.rzt; Res.nd = nd + 2*nn; end
if trOn                                            % transient: keep the saved states (full DOF vectors) for playback
    Uh = zeros(numel(fixed),size(tr.Us,2)); Uh(free,:) = tr.Us; tr.Uhist = num2cell(Uh(1:nd,:),1); Res.trans = rmfield(tr,'Us');
end

%% linear buckling (reference = the static load case just solved)
if strcmp(amode,'buckle')
    r6 = plateElemStrain(U(edof),mesh)*P.ABD' - P.NM(:)'; N0 = r6(:,1:3); N0(~active,:) = 0;
    if max(abs(N0(:))) < 1e-9
        error('No in-plane prestress: apply in-plane loads (edge line / in-plane patch) before the buckling analysis.');
    end
    GxxA = zeros(400,nu_); GyyA = GxxA; GxyA = GxxA;
    for q_ = 1:nu_, [g1_,g2_,g3_] = plateGeomUnit(mesh.sizes(q_,1),mesh.sizes(q_,2)); GxxA(:,q_) = g1_(:); GyyA(:,q_) = g2_(:); GxyA(:,q_) = g3_(:); end
    vv = N0(:,1).*GxxA(:,mesh.sizeId)' + N0(:,2).*GyyA(:,mesh.sizeId)' + N0(:,3).*GxyA(:,mesh.sizeId)';
    Kg = sparse(iK,jK,reshape(vv',400*E,1),nd,nd); Kgf = Kg(free,free);
    nmk = max(1,min(P.nmodes,numel(free)-12));
    [V,mu] = eigPairs(-Kgf,Kf,nmk+4,'largest');
    pos = find(mu > 1e-12); lamb = 1./mu(pos); [lamb,ix] = sort(lamb); pos = pos(ix);
    nb = min(nmk,numel(pos)); Wb = zeros(nx+1,ny+1,nb);
    for q = 1:nb
        phi = zeros(nd,1); phi(free) = V(:,pos(q)); wv = phi(3:5:end);
        Wq = reshape(wv/max(abs(wv)),nx+1,ny+1); Wq(orphM) = NaN; Wb(:,:,q) = Wq;
    end
    Res.buck = struct('lambda',lamb(1:nb),'W',Wb,'N0ext',[min(N0(:,1)) min(N0(:,2)) max(abs(N0(:,3)))]);
end
end
