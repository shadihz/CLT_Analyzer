function [fint,KT] = plateNLAssembleQ(U,mesh,ABD,As,act,edof,sec)
% Module: plate (private)  |  used by: plateNLSolve, quadSolve
% Internal force vector and tangent stiffness of a plate on a quadrilateral mesh (roadmap B3, von Karman geometric nonlinearity); same
% formulation as plateNLAssemble with the element geometry taken from mesh.pre (plateQuadPre): membrane strain = B_m d + 1/2 [w,x^2; w,y^2; 2 w,x w,y],
% fint = sum int (Bbar' [N;M] + Bs' Q) dA, KT = sum int (Bbar' ABD Bbar + Bs' As Bs + G' [Nx Nxy; Nxy Ny] G) dA.
% sec (optional, roadmap X44): T, rp of nonlinear in-plane shear, as in plateNLAssemble: one ABD per element from the ply secant ratios
% of its centre strain (von Karman term included) and the consistent tangent of the ratios (nlShearTangent). mesh.D0 (optional, X79):
% initial imperfection w0, the slopes are those of w + w0 (vkTotal).
E = mesh.E; nd = numel(U); pre = mesh.pre; ne = size(pre.B,2); d = edofU(U,edof); dc = reshape(d.',ne,1,E); d0 = imperfDof(mesh,d);   % ne = 20 (4-node) or 45 (9-node, X50)
fe = zeros(E,ne); Kall = zeros(ne,ne,E); A = ABD; gp = []; gl = isfield(mesh,'green');   % gl: finite membrane strain (X86)
if nargin > 6, [r,dr] = secantSlope(sec.T,sec.rp,plateNLStrainQ(d,mesh)); A = reshape(secantABD(sec.T,r).',6,6,E); end   % X44
for k = 1:size(pre.w,2)
    Bmb = pre.B(:,:,:,k); Bs = pre.Bs(:,:,:,k); Gm = pre.Gm(:,:,:,k); w = pre.w(:,k);
    G1 = permute(Gm(1,:,:),[3 2 1]); G2 = permute(Gm(2,:,:),[3 2 1]);      % E x ne
    [tx,ty,vk] = vkTotal(sum(d.*G1,2),sum(d.*G2,2),d0,G1,G2);         % slopes of w + w0 (X79)
    [vg,F] = glTerms(d,G1,G2,gl); e6 = reshape(pagemtimes(Bmb,dc),6,E).'; e6(:,1:3) = e6(:,1:3) + vk + vg;
    s = pageStress(e6,A); Q = reshape(pagemtimes(Bs,dc),2,E).'*As';
    Nxx = s(:,1); Nyy = s(:,2); Nxy = s(:,3); [fg,R1,R2,R3,Kgl] = glAdd(F,s);
    f1 = reshape(pagemtimes(Bmb,'transpose',reshape(s.',6,1,E),'none'),ne,E).' + reshape(pagemtimes(Bs,'transpose',reshape(Q.',2,1,E),'none'),ne,E).' ...
        + (tx.*Nxx + ty.*Nxy).*G1 + (ty.*Nyy + tx.*Nxy).*G2 + fg;
    fe = fe + w.*f1;
    Bbar = Bmb;
    Bbar(1,:,:) = Bbar(1,:,:) + permute(tx.*G1,[3 2 1]);
    Bbar(2,:,:) = Bbar(2,:,:) + permute(ty.*G2,[3 2 1]);
    Bbar(3,:,:) = Bbar(3,:,:) + permute(ty.*G1 + tx.*G2,[3 2 1]);
    Bbar(1,:,:) = Bbar(1,:,:) + permute(R1,[3 2 1]); Bbar(2,:,:) = Bbar(2,:,:) + permute(R2,[3 2 1]); Bbar(3,:,:) = Bbar(3,:,:) + permute(R3,[3 2 1]);
    Kp = pagemtimes(Bbar,'transpose',pagemtimes(A,Bbar),'none') + pagemtimes(Bs,'transpose',pagemtimes(As,Bs),'none');
    Nm = zeros(2,2,E); Nm(1,1,:) = Nxx; Nm(2,2,:) = Nyy; Nm(1,2,:) = Nxy; Nm(2,1,:) = Nxy;
    Kg = pagemtimes(Gm,'transpose',pagemtimes(Nm,Gm),'none');
    Kall = Kall + reshape(w,1,1,E).*(Kp + Kg) + reshape(w,1,1,E).*Kgl;
    if nargin > 6, gp = [gp struct('B',Bmb,'G1',G1,'G2',G2,'w',w)]; end %#ok<AGROW>
end
if nargin > 6, Kall = Kall + nlShearTangent(d,d0,gp,struct('B',pre.cB,'G1',pre.cG(:,:,1),'G2',pre.cG(:,:,2)),sec.T,dr,gl); end   % consistent tangent (X44)
if isfield(pre,'Kx'), fe = fe + reshape(pagemtimes(pre.Kx,dc),ne,E).'; Kall = Kall + pre.Kx; end   % triangles: the linear rest of the element (X63)
fe = fe.*act; Kall = Kall.*reshape(act,1,1,E);
fint = zeros(nd,1);
for i = 1:ne, fint = fint + accumarray(edof(:,i),fe(:,i),[nd 1]); end
I = repmat(permute(edof,[2 3 1]),1,ne,1); J = repmat(permute(edof,[3 2 1]),ne,1,1);
KT = sparse(I(:),J(:),Kall(:),nd,nd);
end
