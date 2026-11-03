function Rec = plateRecover(Res,R,L,F,NM)
% Module: plate (public)  |  used by: <GUI>
% Element-centroid resultants, ply stresses, interlaminar stresses and failure indices.
% Ply stress = Qbar*(eps_total - eps_hygrothermal_free); FI/SR for the criterion F.crit
% (SR scales ALL loads incl. hygrothermal ones together).
% Interlaminar shear: equilibrium integration  tau_xz = -int(d sigma_x/dx + d tau_xy/dy) dz ;
% peel stress from the third equilibrium equation (indicative, bottom face traction-free).
quad = isfield(Res,'quad') && Res.quad;           % result of plateSolveQ (general quadrilateral mesh)
n = numel(L.t);
if quad
    mesh = Res.mesh; E = mesh.E; nx = 0; ny = 0; mesh.xcE = mesh.xc(:); mesh.ycE = mesh.yc(:);
    if isfield(mesh,'Gq'), Gqx = mesh.Gq.x; Gqy = mesh.Gq.y; else, [Gqx,Gqy] = plateQuadGradient(mesh); end
else
    nx = Res.nx; ny = Res.ny; E = nx*ny;
    if isfield(Res,'mesh'), mesh = Res.mesh; else, mesh = plateMesh(struct('a',Res.a,'b',Res.b,'nx',nx,'ny',ny)); end
end
Ue = Res.U(Res.edof);                   % E x 20
if isfield(Res,'e6c'), e6 = Res.e6c; elseif quad, e6 = plateQuadStrain(Ue,mesh); else, e6 = plateElemStrain(Ue,mesh); end   % nonlinear result: strains incl. the von Karman term
act = true(E,1); if isfield(Res,'active'), act = Res.active(:); end
e6m = e6; e6m(~act,:) = NaN;            % masked copy for the gradients next to cutouts
rz = isfield(Res,'psx');                % refined zigzag result (roadmap D5): zeta = [psix,x psiy,y psix,y psiy,x] at the centroids
if rz
    nd4 = mesh.nodes; px = Res.psx(:); py = Res.psy(:); Zf = Res.rzt.Z.phi;
    gx_ = @(p) ((p(nd4(:,2)) - p(nd4(:,1))) + (p(nd4(:,3)) - p(nd4(:,4))))./(2*mesh.dxE);
    gy_ = @(p) ((p(nd4(:,4)) - p(nd4(:,1))) + (p(nd4(:,3)) - p(nd4(:,2))))./(2*mesh.dyE);
    zeta = [gx_(px) gy_(py) gy_(px) gx_(py)]; zetam = zeta; zetam(~act,:) = NaN;
    res6 = [e6 zeta]*Res.rzt.C(1:6,:)' - NM(:)';
else
    res6 = e6*R.ABD' - NM(:)';              % [N;M] = ABD*e - hygrothermal resultants
end
Rec.Nx = res6(:,1); Rec.Ny = res6(:,2); Rec.Nxy = res6(:,3);
Rec.Mx = res6(:,4); Rec.My = res6(:,5); Rec.Mxy = res6(:,6);
Rec.xc = mesh.xcE; Rec.yc = mesh.ycE;
n2 = 2*n;
eHTp = repelem(R.eHTply,1,2); if isfield(R,'eHTsurf'), eHTp = R.eHTsurf; end   % free strain per ply surface (a temperature gradient varies within a ply)
if ~any(NM(:)), eHTp = 0*eHTp; end   % hygrothermal load not applied to the plate: no free strain either, or stresses would not sum to N, M
Rec.sg1 = zeros(E,n2); Rec.sg2 = Rec.sg1; Rec.st12 = Rec.sg1;
Rec.sgx = Rec.sg1; Rec.sgy = Rec.sg1; Rec.stxy = Rec.sg1; FI = Rec.sg1; SR = Rec.sg1; MG = Rec.sg1;
Rec.ep1 = Rec.sg1; Rec.ep2 = Rec.sg1; Rec.gp12 = Rec.sg1;           % ply-axis strains (fibre, transverse, shear)
for k = 1:n
    c = cosd(R.th(k)); s = sind(R.th(k));
    Tk  = [c^2, s^2, 2*c*s; s^2, c^2, -2*c*s; -c*s, c*s, c^2-s^2];
    Tek = [c^2, s^2, c*s; s^2, c^2, -c*s; -2*c*s, 2*c*s, c^2-s^2];
    F2 = F;
    if F.crit == 6 && F.mech.geo, F2.mech.leVec = geomLe(Rec.xc,Rec.yc,Res.a,Res.b,R.th(k)); end
    for j = 1:2
        r = 2*(k-1)+j; zz = R.z(k+j-1);
        em  = e6(:,1:3) + zz*e6(:,4:6) - eHTp(:,r)';   % stress-producing strain (x-y)
        if rz, fx_ = Zf(k+j-1,1); fy_ = Zf(k+j-1,2); em = em + zeta*[fx_ 0 0; 0 fy_ 0; 0 0 fx_; 0 0 fy_]; end   % + Phi(z) zeta
        sxy = em*R.Qb(:,:,k)';
        s12 = sxy*Tk'; e12 = em*Tek';
        Rec.sgx(:,r) = sxy(:,1); Rec.sgy(:,r) = sxy(:,2); Rec.stxy(:,r) = sxy(:,3);
        Rec.sg1(:,r) = s12(:,1); Rec.sg2(:,r) = s12(:,2); Rec.st12(:,r) = s12(:,3);
        Rec.ep1(:,r) = e12(:,1); Rec.ep2(:,r) = e12(:,2); Rec.gp12(:,r) = e12(:,3);
        mr = L.mat(k)*ones(E,1);
        if F.crit == 6
            [FI(:,r),SR(:,r),~,fim] = failMech(s12,zeros(E,3),e12,zeros(E,3),mr,R.Me,F2);
            [~,MG(:,r)] = max(fim,[],2);
        else
            [FI(:,r),SR(:,r)] = failCalc(s12,zeros(E,3),e12,zeros(E,3),mr,R.Me,F,F.crit);
        end
    end
end
Rec.FIply = zeros(E,n);
for k = 1:n, Rec.FIply(:,k) = max(FI(:,2*k-1:2*k),[],2); end
[Rec.FImax,Rec.crit] = max(Rec.FIply,[],2);
[~,rowmax] = max(FI,[],2);
Rec.SRmin = min(SR,[],2);
Rec.FI = FI; Rec.SR = SR;

% ---- interlaminar stresses and delamination index at the n-1 interfaces
Rec.txz = zeros(E,max(n-1,0)); Rec.tyz = Rec.txz; Rec.sz = Rec.txz; Rec.FIdel = Rec.txz; Rec.GI = Rec.txz; Rec.GII = Rec.txz;
Rec.delMax = zeros(E,1); Rec.delIf = ones(E,1);
if n > 1
    Gc = cell(1,6); dxF = Gc; dyF = Gc;
    for q = 1:6
        if quad
            dxF{q} = Gqx*e6m(:,q); dyF{q} = Gqy*e6m(:,q);
        else
            Gc{q} = reshape(e6m(:,q),nx,ny); dxF{q} = ddx(Gc{q},mesh.xcv); dyF{q} = ddy(Gc{q},mesh.ycv);
        end
    end
    axe = [dxF{1}(:) dxF{2}(:) dxF{3}(:)]; bxe = [dxF{4}(:) dxF{5}(:) dxF{6}(:)];
    aye = [dyF{1}(:) dyF{2}(:) dyF{3}(:)]; bye = [dyF{4}(:) dyF{5}(:) dyF{6}(:)];
    accx = zeros(E,1); accy = zeros(E,1);
    if rz
        zxe = zeros(E,4); zye = zxe;
        for q = 1:4, Gz = reshape(zetam(:,q),nx,ny); zxe(:,q) = reshape(ddx(Gz,mesh.xcv),[],1); zye(:,q) = reshape(ddy(Gz,mesh.ycv),[],1); end
    end
    for k = 1:n-1
        dz = R.z(k+1) - R.z(k); dz2 = (R.z(k+1)^2 - R.z(k)^2)/2;
        fx = (axe*dz + bxe*dz2)*R.Qb(:,:,k)'; fy = (aye*dz + bye*dz2)*R.Qb(:,:,k)';
        if rz                                                       % + integral of Phi over the ply (phi is linear in a ply)
            ix = dz*(Zf(k,1) + Zf(k+1,1))/2; iy = dz*(Zf(k,2) + Zf(k+1,2))/2; Pint = [ix 0 0; 0 iy 0; 0 0 ix; 0 0 iy];
            fx = fx + zxe*Pint*R.Qb(:,:,k)'; fy = fy + zye*Pint*R.Qb(:,:,k)';
        end
        accx = accx - (fx(:,1) + fy(:,3)); accy = accy - (fx(:,3) + fy(:,2));
        Rec.txz(:,k) = accx; Rec.tyz(:,k) = accy;
    end
    szp = zeros(E,1); divp = zeros(E,1);
    for k = 1:n-1
        if quad
            dv = Gqx*Rec.txz(:,k) + Gqy*Rec.tyz(:,k);
        else
            dv = ddx(reshape(Rec.txz(:,k),nx,ny),mesh.xcv) + ddy(reshape(Rec.tyz(:,k),nx,ny),mesh.ycv);
        end
        Rec.sz(:,k) = szp - 0.5*(divp + dv(:))*(R.z(k+1) - R.z(k));
        szp = Rec.sz(:,k); divp = dv(:);
    end
    Zt = zeros(1,n-1); Il = Zt;
    for k = 1:n-1
        Zt(k) = min(R.Me.Zt(L.mat(k)),R.Me.Zt(L.mat(k+1)));
        Il(k) = min(R.Me.ILSS(L.mat(k)),R.Me.ILSS(L.mat(k+1)));
    end
    sp = max(Rec.sz,0); tt = hypot(Rec.txz,Rec.tyz);
    % interface energy release rate estimate (N/mm; x1e3 = J/m^2): strain energy of a process zone of
    % length lz loaded by the interlaminar stresses,  G_I = sz+^2*lz/(2*E3),  G_II = tau^2*lz/(2*G13)
    GIcv = zeros(1,n-1); GIIcv = GIcv; E3v = GIcv; G13v = GIcv; lz = GIcv;
    for k = 1:n-1
        a1 = L.mat(k); a2 = L.mat(k+1);
        GIcv(k) = min(R.Me.GIc(a1),R.Me.GIc(a2)); GIIcv(k) = min(R.Me.GIIc(a1),R.Me.GIIc(a2));
        E3v(k) = min(R.Me.E2(a1),R.Me.E2(a2))*1e3; G13v(k) = min(R.Me.G13(a1),R.Me.G13(a2))*1e3;
        lz(k) = F.mech.zl; if lz(k) <= 0, lz(k) = min(R.z(k+1)-R.z(k),R.z(k+2)-R.z(k+1)); end
    end
    Rec.GI = sp.^2.*lz./(2*E3v); Rec.GII = tt.^2.*lz./(2*G13v);
    Gt = Rec.GI + Rec.GII; xm = Rec.GII./max(Gt,realmin);
    Gc = GIcv + (GIIcv - GIcv).*xm.^F.mech.eta;                 % Benzeggagh-Kenane mixed-mode toughness
    switch F.mech.crit(6)
        case 1, Rec.FIdel = sqrt((sp./Zt).^2 + (tt./Il).^2);
        case 2, Rec.FIdel = max(sp./Zt,tt./Il);
        case 3, Rec.FIdel = sp./Zt + tt./Il;
        otherwise, Rec.FIdel = sqrt(Gt./Gc);                    % linearised energy index (FI = 1/SR)
    end
    [Rec.delMax,Rec.delIf] = max(Rec.FIdel,[],2);
end
% ---- governing mechanism (mechanism-based criterion only)
Rec.mechGov = zeros(E,1);
if F.crit == 6
    Rec.mechGov = MG(sub2ind(size(MG),(1:E)',rowmax));
    if F.mech.on(6) && n > 1
        dom = Rec.delMax > Rec.FImax;
        Rec.FImax(dom) = Rec.delMax(dom); Rec.mechGov(dom) = 6;
        Rec.SRmin = min(Rec.SRmin,1./max(Rec.delMax,eps));
    end
end
% ---- removed elements (cutouts): no values
if any(~act)
    fl = {'Nx','Ny','Nxy','Mx','My','Mxy','sg1','sg2','st12','ep1','ep2','gp12','sgx','sgy','stxy','FI','SR','FIply','FImax','SRmin', ...
          'txz','tyz','sz','FIdel','GI','GII','delMax'};
    for q = 1:numel(fl), Rec.(fl{q})(~act,:) = NaN; end
    Rec.crit(~act) = 1; Rec.delIf(~act) = 1; Rec.mechGov(~act) = 0;
end
end
