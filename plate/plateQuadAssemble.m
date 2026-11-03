function [K,F,edof,info] = plateQuadAssemble(PQ)
% PLATEQUADASSEMBLE  global stiffness matrix and load vector of a plate on a general quadrilateral mesh (roadmap B2 / B3).
%   [K,F,edof,info] = plateQuadAssemble(PQ)   PQ.mesh (plateQuadMesh), PQ.ABD, PQ.As, optional PQ.press (rows [q x1 y1 x2 y2]: pressure on
%   the part of the plate inside the rectangle, tested at the Gauss points, as in plateSolve), PQ.pts (rows [x y Fx Fy Fz Mbx Mby], snapped
%   to the nearest node). PQ.NM (6 x 1 hygrothermal resultants) is applied like in plateSolve. PQ.ipatch (rows [qx qy x1 y1 x2 y2]: in-plane
%   force per area, like the pressure). PQ.lines (rows [edge s1 s2 qx qy qz], roadmap B8: force per length in plate axes on side 1 left,
%   2 right, 3 bottom, 4 top of the rectangle 0..a x 0..b, or of PQ.corners (4 x 2, four-sided outline: left = corner 1 -> 4, right = 2 -> 3,
%   bottom = 1 -> 2, top = 4 -> 3); s from the first corner of the side, s1 = s2 = 0 = the whole side; it acts on the mesh edges on that
%   side, so a hole or notch mouth that opens onto it carries nothing).
%   K sparse (5 DOF per node: u v w bx by), F load vector, edof (E x 20), info.snap = distance of every point load to its node [mm].
% Module: plate (public)  |  used by: plateSolveQ, validation
m = PQ.mesh; E = m.E; nn = m.nn; nd = 5*nn; g = 1/sqrt(3);
NMv = zeros(6,1); if isfield(PQ,'NM') && ~isempty(PQ.NM), NMv = PQ.NM(:); end      % hygrothermal resultants [N; M]: load = int B'*NM dA
edof = zeros(E,20); for i = 1:4, edof(:,5*(i-1) + (1:5)) = 5*(m.quads(:,i) - 1) + (1:5); end
Kall = zeros(20,20,E); F = zeros(nd,1); sl = zeros(0,7);                 % surface loads [qx qy qz x1 y1 x2 y2]
if isfield(PQ,'press') && ~isempty(PQ.press), sl = [sl; zeros(size(PQ.press,1),2) PQ.press]; end
if isfield(PQ,'ipatch') && ~isempty(PQ.ipatch), sl = [sl; PQ.ipatch(:,1:2) zeros(size(PQ.ipatch,1),1) PQ.ipatch(:,3:6)]; end
tol = 1e-9*max(m.a,m.b);
for e = 1:E
    xy = m.X(m.quads(e,:),:); Ke = zeros(20,20); fe = zeros(20,1);
    for xi = [-g g]
        for et = [-g g]
            [B,Bs,dJ] = plateQuadB(xy,xi,et); Ke = Ke + dJ*(B'*PQ.ABD*B + Bs'*PQ.As*Bs); fe = fe + dJ*(B'*NMv);
            if ~isempty(sl)
                N = plateQuadShape(xi,et); xg = N*xy(:,1); yg = N*xy(:,2);
                in = xg >= sl(:,4) - tol & xg <= sl(:,6) + tol & yg >= sl(:,5) - tol & yg <= sl(:,7) + tol;
                qg = sum(sl(in,1:3),1);
                for i = 1:4, fe(5*(i-1) + (1:3)) = fe(5*(i-1) + (1:3)) + qg'*N(i)*dJ; end
            end
        end
    end
    Kall(:,:,e) = Ke; F(edof(e,:)) = F(edof(e,:)) + fe;
end
I = repmat(permute(edof,[2 3 1]),1,20,1); J = repmat(permute(edof,[3 2 1]),20,1,1);
K = sparse(I(:),J(:),Kall(:),nd,nd); info.snap = zeros(0,1);
if isfield(PQ,'lines') && ~isempty(PQ.lines)
    if isfield(PQ,'corners') && ~isempty(PQ.corners), C = PQ.corners; else, C = [0 0; m.a 0; m.a m.b; 0 m.b]; end
    sd = [C(1,:) C(4,:); C(2,:) C(3,:); C(1,:) C(2,:); C(4,:) C(3,:)];          % sides 1 left, 2 right, 3 bottom, 4 top
    eg = sort([m.quads(:,[1 2]); m.quads(:,[2 3]); m.quads(:,[3 4]); m.quads(:,[4 1])],2);
    [eu,~,ic] = unique(eg,'rows'); bd = eu(accumarray(ic,1) == 1,:);              % boundary edges: in one element only
    for r = 1:size(PQ.lines,1)
        ln = PQ.lines(r,:); p0 = sd(ln(1),1:2); v = sd(ln(1),3:4) - p0; Ls = norm(v); tv = v/Ls;
        lo = min(ln(2:3)); hi = max(ln(2:3)); if lo == 0 && hi == 0, hi = Ls; end
        s = (m.X - p0)*tv'; dn = abs((m.X - p0)*[-tv(2); tv(1)]);
        for k = find(all(dn(bd) < tol,2))'                                         % mesh edges on this side
            i1 = bd(k,1); i2 = bd(k,2); if s(i2) < s(i1), [i1,i2] = deal(i2,i1); end
            t1 = s(i1); t2 = s(i2); p_ = max(lo,t1); q_ = min(hi,t2);
            if q_ <= p_, continue; end
            Lk = t2 - t1; I1 = ((t2 - p_)^2 - (t2 - q_)^2)/(2*Lk); I2 = ((q_ - t1)^2 - (p_ - t1)^2)/(2*Lk);   % linear shape functions, as in plateSolve
            F(5*(i1-1) + (1:3)) = F(5*(i1-1) + (1:3)) + I1*ln(4:6)';
            F(5*(i2-1) + (1:3)) = F(5*(i2-1) + (1:3)) + I2*ln(4:6)';
        end
    end
end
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
