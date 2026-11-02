function [K,F,edof,info] = plateQuadAssemble(PQ)
% PLATEQUADASSEMBLE  global stiffness matrix and load vector of a plate on a general quadrilateral mesh (roadmap B2 / B3).
%   [K,F,edof,info] = plateQuadAssemble(PQ)   PQ.mesh (plateQuadMesh), PQ.ABD, PQ.As, optional PQ.press (rows [q x1 y1 x2 y2]: pressure on
%   the part of the plate inside the rectangle, tested at the Gauss points, as in plateSolve), PQ.pts (rows [x y Fx Fy Fz Mbx Mby], snapped
%   to the nearest node). PQ.NM (6 x 1 hygrothermal resultants) is applied like in plateSolve. Edge line loads and in-plane patch loads are not supported on quadrilateral meshes yet.
%   K sparse (5 DOF per node: u v w bx by), F load vector, edof (E x 20), info.snap = distance of every point load to its node [mm].
% Module: plate (public)  |  used by: plateSolveQ, validation
m = PQ.mesh; E = m.E; nn = m.nn; nd = 5*nn; g = 1/sqrt(3);
if isfield(PQ,'lines') && ~isempty(PQ.lines), error('plateQuadAssemble:loads','Edge line loads are not supported on quadrilateral meshes yet.'); end
if isfield(PQ,'ipatch') && ~isempty(PQ.ipatch), error('plateQuadAssemble:loads','In-plane patch loads are not supported on quadrilateral meshes yet.'); end
NMv = zeros(6,1); if isfield(PQ,'NM') && ~isempty(PQ.NM), NMv = PQ.NM(:); end      % hygrothermal resultants [N; M]: load = int B'*NM dA
edof = zeros(E,20); for i = 1:4, edof(:,5*(i-1) + (1:5)) = 5*(m.quads(:,i) - 1) + (1:5); end
Kall = zeros(20,20,E); F = zeros(nd,1); press = zeros(0,5); if isfield(PQ,'press') && ~isempty(PQ.press), press = PQ.press; end
tol = 1e-9*max(m.a,m.b);
for e = 1:E
    xy = m.X(m.quads(e,:),:); Ke = zeros(20,20); fe = zeros(20,1);
    for xi = [-g g]
        for et = [-g g]
            [B,Bs,dJ] = plateQuadB(xy,xi,et); Ke = Ke + dJ*(B'*PQ.ABD*B + Bs'*PQ.As*Bs); fe = fe + dJ*(B'*NMv);
            if ~isempty(press)
                N = plateQuadShape(xi,et); xg = N*xy(:,1); yg = N*xy(:,2); qg = 0;
                for r = 1:size(press,1)
                    if xg >= press(r,2) - tol && xg <= press(r,4) + tol && yg >= press(r,3) - tol && yg <= press(r,5) + tol, qg = qg + press(r,1); end
                end
                for i = 1:4, fe(5*(i-1) + 3) = fe(5*(i-1) + 3) + qg*N(i)*dJ; end
            end
        end
    end
    Kall(:,:,e) = Ke; F(edof(e,:)) = F(edof(e,:)) + fe;
end
I = repmat(permute(edof,[2 3 1]),1,20,1); J = repmat(permute(edof,[3 2 1]),20,1,1);
K = sparse(I(:),J(:),Kall(:),nd,nd); info.snap = zeros(0,1);
if isfield(PQ,'pts') && ~isempty(PQ.pts)
    for r = 1:size(PQ.pts,1)
        [d2,n] = min((m.X(:,1) - PQ.pts(r,1)).^2 + (m.X(:,2) - PQ.pts(r,2)).^2); info.snap(end+1,1) = sqrt(d2);
        hN = sqrt(min(m.area(any(m.quads == n,2)))); inMesh = sqrt(d2) <= 0.5*hN;       % on or next to a node: covers points on a curved rim, just outside its straight element sides
        xq = reshape(m.X(m.quads,1),[],4); yq = reshape(m.X(m.quads,2),[],4); cand = find(PQ.pts(r,1) >= min(xq,[],2) & PQ.pts(r,1) <= max(xq,[],2) & PQ.pts(r,2) >= min(yq,[],2) & PQ.pts(r,2) <= max(yq,[],2));
        for e = transpose(cand)
            inMesh = inMesh || inpolygon(PQ.pts(r,1),PQ.pts(r,2),xq(e,:),yq(e,:));
        end
        if ~inMesh, error('plateQuadAssemble:pointLoad','Point load %d at (%g, %g) is not on the plate (in a hole or notch, or outside): there is no material there. Move it.',r,PQ.pts(r,1),PQ.pts(r,2)); end
        F(5*(n-1) + (1:5)) = F(5*(n-1) + (1:5)) + PQ.pts(r,3:7)';
    end
end
end
