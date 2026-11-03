function F = freeEdge(M,L,Nx,H,opt)
% FREEEDGE  interlaminar stresses near the free edges of a laminate strip under an axial load (roadmap E6).
%   F = freeEdge(M,L,Nx,H,opt)   quasi-3-D (generalized plane strain) model of the cross-section, Pipes and Pagano 1970:
%   u = ex x + U(y,z), v = V(y,z), w = W(y,z); ex from lamination theory under Nx [N/mm] (Ny = Nxy = 0) and the environment H.
%   Strip -b <= y <= b, full thickness; 4-node elements graded toward both edges and toward every ply face; 3-D ply stiffness
%   (E3 = E2, nu13 = nu12, nu23 = E2/(2 G23) - 1 unless the material has fields E3, nu13, nu23), rotated about z; free thermal and
%   moisture strains from cltAnalyze (through the thickness: alpha2, beta2).
%   opt: b (half width, default 10 x laminate thickness), ny (elements across each half width, 60), nz (per ply, 8),
%        h0 (averaging length, default the thinnest ply: Kim and Soni's average-stress criterion).
%   F.y, F.dy  element columns (centres, widths);  F.zi  interface depths;  F.sz, F.txz, F.tyz  stresses at every interface
%   (columns x interfaces; mean of the two element rows next to it);  F.szAvg  sz averaged over b - h0 <= y <= b;
%   F.far  sx, sy, txy per ply in the middle of the strip;  F.ex.  The stress at the edge itself is singular: quote F.szAvg.
% Module: core (public)  |  used by: <GUI>, <validation>
if nargin < 5, opt = struct(); end
n = numel(L.t); o = struct('b',10*sum(L.t),'ny',60,'nz',8,'h0',min(L.t)); f = fieldnames(opt);
for k = 1:numel(f), o.(f{k}) = opt.(f{k}); end
R = cltAnalyze(M,L,[Nx;0;0;0;0;0],0,H); Me = R.Me; ex = R.eps0(1); z = R.z;
xi = linspace(-1,1,2*o.ny + 1); yn = o.b*sign(xi).*(1 - (1 - abs(xi)).^2);              % fine at y = -b and y = b
zn = z(1); prow = zeros(0,1); s = (1 - cos(pi*(0:o.nz)/o.nz))/2;                        % fine at every ply face
for k = 1:n, zk = z(k) + (z(k+1) - z(k))*s; zn = [zn zk(2:end)]; prow = [prow; k*ones(o.nz,1)]; end %#ok<AGROW>
ny = numel(yn); nzr = numel(zn) - 1; nyc = ny - 1; nod = @(iy,iz) iy + (iz - 1)*ny; nd = 3*ny*numel(zn);
Cg = zeros(6,6,n); eF = zeros(6,n);
for k = 1:n
    i = L.mat(k); E1 = Me.E1(i)*1e3; E2 = Me.E2(i)*1e3; G12 = Me.G12(i)*1e3; G13 = Me.G13(i)*1e3; G23 = Me.G23(i)*1e3; v12 = Me.nu12(i);
    E3 = E2; if isfield(M,'E3'), E3 = M.E3(i)*1e3; end
    v13 = v12; if isfield(M,'nu13'), v13 = M.nu13(i); end
    v23 = E2/(2*G23) - 1; if isfield(M,'nu23'), v23 = M.nu23(i); end
    Sm = [1/E1 -v12/E1 -v13/E1 0 0 0; -v12/E1 1/E2 -v23/E2 0 0 0; -v13/E1 -v23/E2 1/E3 0 0 0; 0 0 0 1/G23 0 0; 0 0 0 0 1/G13 0; 0 0 0 0 0 1/G12];
    c = cosd(R.th(k)); sn = sind(R.th(k));                                                   % global [x y z yz xz xy] -> material [1 2 3 23 13 12]
    T = [c^2 sn^2 0 0 0 c*sn; sn^2 c^2 0 0 0 -c*sn; 0 0 1 0 0 0; 0 0 0 c -sn 0; 0 0 0 sn c 0; -2*c*sn 2*c*sn 0 0 0 c^2 - sn^2];
    Cg(:,:,k) = T'*(Sm\T); Cg(:,:,k) = (Cg(:,:,k) + Cg(:,:,k)')/2;
    eF(:,k) = [R.eHTply(1:2,k); Me.a2(i)*R.H.dT + Me.b2(i)*R.H.dC; 0; 0; R.eHTply(3,k)];
end
e0 = [ex; 0; 0; 0; 0; 0]; g = [-1 1]/sqrt(3); I = zeros(144*nyc*nzr,1); J = I; V = I; fg = zeros(nd,1); q = 0;
dofE = zeros(nyc*nzr,12);
for iz = 1:nzr
    for iy = 1:nyc
        e = iy + (iz - 1)*nyc; nn = [nod(iy,iz) nod(iy+1,iz) nod(iy+1,iz+1) nod(iy,iz+1)]; dof = reshape([3*nn - 2; 3*nn - 1; 3*nn],1,[]); dofE(e,:) = dof;
        hy = (yn(iy+1) - yn(iy))/2; hz = (zn(iz+1) - zn(iz))/2; C = Cg(:,:,prow(iz)); Ke = zeros(12); fe = zeros(12,1);
        for a = g
            for bq = g
                B = elB(a,bq,hy,hz); Ke = Ke + B'*C*B*hy*hz; fe = fe - B'*C*(e0 - eF(:,prow(iz)))*hy*hz;
            end
        end
        [jj,ii] = meshgrid(dof,dof); I(q + (1:144)) = ii(:); J(q + (1:144)) = jj(:); V(q + (1:144)) = Ke(:); q = q + 144; fg(dof) = fg(dof) + fe;
    end
end
K = sparse(I,J,V,nd,nd); [~,ic] = min(abs(yn)); im = round(numel(zn)/2);
fix = [3*nod(ic,im) - 2, 3*nod(ic,im) - 1, 3*nod(ic,im), 3*nod(ny,im)];                     % rigid translations and the rotation about x
fr = setdiff(1:nd,fix); U = zeros(nd,1); U(fr) = K(fr,fr)\fg(fr);
sig = zeros(nyc*nzr,6);
for e = 1:nyc*nzr
    iy = mod(e - 1,nyc) + 1; iz = ceil(e/nyc); hy = (yn(iy+1) - yn(iy))/2; hz = (zn(iz+1) - zn(iz))/2;
    sig(e,:) = (Cg(:,:,prow(iz))*(elB(0,0,hy,hz)*U(dofE(e,:)) + e0 - eF(:,prow(iz))))';
end
F.y = ((yn(1:end-1) + yn(2:end))/2)'; F.dy = diff(yn)'; F.zi = z(2:end-1); F.ex = ex; F.b = o.b; F.h0 = o.h0;
F.sz = zeros(nyc,n - 1); F.txz = F.sz; F.tyz = F.sz; F.szAvg = zeros(1,n - 1); rows = @(r) (r - 1)*nyc + (1:nyc);
for k = 1:n - 1
    rb = find(prow == k,1,'last'); ra = rb + 1; S2 = (sig(rows(rb),:) + sig(rows(ra),:))/2;
    F.sz(:,k) = S2(:,3); F.tyz(:,k) = S2(:,4); F.txz(:,k) = S2(:,5);
    w = F.y >= o.b - o.h0; F.szAvg(k) = sum(F.sz(w,k).*F.dy(w))/sum(F.dy(w));
end
[~,jc] = min(abs(F.y)); F.far = struct('sx',zeros(n,1),'sy',zeros(n,1),'txy',zeros(n,1));
for k = 1:n, r = find(prow == k); r = r(ceil(numel(r)/2)); sk = sig((r - 1)*nyc + jc,:); F.far.sx(k) = sk(1); F.far.sy(k) = sk(2); F.far.txy(k) = sk(6); end
end
