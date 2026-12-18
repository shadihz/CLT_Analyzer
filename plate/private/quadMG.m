function [M,Kg] = quadMG(m,I,N0)
% Module: plate (private)  |  used by: quadMass, quadBuckle
% global consistent mass matrix M (inertias I = [I0 I1 I2] of plateInertia, or one row per element (roadmap X105); [] = not wanted) and geometric stiffness matrix Kg (N0 =
% E x 3 membrane forces [Nx Ny Nxy] per element; [] = not wanted) of a general mesh: 4-node, 9-node or triangle (quadPoints).
% DOF per node [u v w bx by]; Kg acts on w only, as in plateGeomUnit of the rectangular grid
C = quadElementType(m); nen = size(C,2); ne = 5*nen; E = m.E; nd = 5*m.nn; iw = 3:5:ne;
edof = zeros(E,ne); for i = 1:nen, edof(:,5*(i - 1) + (1:5)) = 5*(C(:,i) - 1) + (1:5); end
Ma = zeros(ne,ne,E); Ga = Ma; if isempty(I), I = zeros(1,3); end
Ml = @(i) [i(1) 0 0 i(2) 0; 0 i(1) 0 0 i(2); 0 0 i(1) 0 0; i(2) 0 0 i(3) 0; 0 i(2) 0 0 i(3)];
if isempty(N0), N0 = zeros(E,3); end
for e = 1:E
    [N,Gx,Gy,w] = quadPoints(m.X(C(e,:),:));
    Ma(:,:,e) = kron((N.*w)'*N,Ml(I(min(e,end),:)));
    Ga(iw,iw,e) = N0(e,1)*(Gx.*w)'*Gx + N0(e,2)*(Gy.*w)'*Gy + N0(e,3)*((Gx.*w)'*Gy + (Gy.*w)'*Gx);
end
ii = repmat(permute(edof,[2 3 1]),1,ne,1); jj = repmat(permute(edof,[3 2 1]),ne,1,1);
M = sparse(ii(:),jj(:),Ma(:),nd,nd); Kg = sparse(ii(:),jj(:),Ga(:),nd,nd);
end
