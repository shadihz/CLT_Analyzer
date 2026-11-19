function [fint,KT] = plateNLAssembleQ(U,mesh,ABD,As,act,edof)
% Module: plate (private)  |  used by: plateNLSolve
% Internal force vector and tangent stiffness of a plate on a quadrilateral mesh (roadmap B3, von Karman geometric nonlinearity); same
% formulation as plateNLAssemble with the element geometry taken from mesh.pre (plateQuadPre): membrane strain = B_m d + 1/2 [w,x^2; w,y^2; 2 w,x w,y],
% fint = sum int (Bbar' [N;M] + Bs' Q) dA, KT = sum int (Bbar' ABD Bbar + Bs' As Bs + G' [Nx Nxy; Nxy Ny] G) dA.
E = mesh.E; nd = numel(U); pre = mesh.pre; ne = size(pre.B,2); d = edofU(U,edof); dc = reshape(d.',ne,1,E);   % ne = 20 (4-node) or 45 (9-node, X50)
fe = zeros(E,ne); Kall = zeros(ne,ne,E);
for k = 1:size(pre.w,2)
    Bmb = pre.B(:,:,:,k); Bs = pre.Bs(:,:,:,k); Gm = pre.Gm(:,:,:,k); w = pre.w(:,k);
    G1 = permute(Gm(1,:,:),[3 2 1]); G2 = permute(Gm(2,:,:),[3 2 1]);      % E x ne
    tx = sum(d.*G1,2); ty = sum(d.*G2,2);
    e6 = reshape(pagemtimes(Bmb,dc),6,E).'; e6(:,1:3) = e6(:,1:3) + 0.5*[tx.^2, ty.^2, 2*tx.*ty];
    s = e6*ABD'; Q = reshape(pagemtimes(Bs,dc),2,E).'*As';
    Nxx = s(:,1); Nyy = s(:,2); Nxy = s(:,3);
    f1 = reshape(pagemtimes(Bmb,'transpose',reshape(s.',6,1,E),'none'),ne,E).' + reshape(pagemtimes(Bs,'transpose',reshape(Q.',2,1,E),'none'),ne,E).' ...
        + (tx.*Nxx + ty.*Nxy).*G1 + (ty.*Nyy + tx.*Nxy).*G2;
    fe = fe + w.*f1;
    Bbar = Bmb;
    Bbar(1,:,:) = Bbar(1,:,:) + permute(tx.*G1,[3 2 1]);
    Bbar(2,:,:) = Bbar(2,:,:) + permute(ty.*G2,[3 2 1]);
    Bbar(3,:,:) = Bbar(3,:,:) + permute(ty.*G1 + tx.*G2,[3 2 1]);
    Kp = pagemtimes(Bbar,'transpose',pagemtimes(ABD,Bbar),'none') + pagemtimes(Bs,'transpose',pagemtimes(As,Bs),'none');
    Nm = zeros(2,2,E); Nm(1,1,:) = Nxx; Nm(2,2,:) = Nyy; Nm(1,2,:) = Nxy; Nm(2,1,:) = Nxy;
    Kg = pagemtimes(Gm,'transpose',pagemtimes(Nm,Gm),'none');
    Kall = Kall + reshape(w,1,1,E).*(Kp + Kg);
end
if isfield(pre,'Kx'), fe = fe + reshape(pagemtimes(pre.Kx,dc),ne,E).'; Kall = Kall + pre.Kx; end   % triangles: the linear rest of the element (X63)
fe = fe.*act; Kall = Kall.*reshape(act,1,1,E);
fint = zeros(nd,1);
for i = 1:ne, fint = fint + accumarray(edof(:,i),fe(:,i),[nd 1]); end
I = repmat(permute(edof,[2 3 1]),1,ne,1); J = repmat(permute(edof,[3 2 1]),ne,1,1);
KT = sparse(I(:),J(:),Kall(:),nd,nd);
end
