function [K,F,edof,info] = plateQuadAssemble(PQ)
% PLATEQUADASSEMBLE  global stiffness matrix and load vector of a plate on a general quadrilateral mesh (roadmap B2 / B3).
%   [K,F,edof,info] = plateQuadAssemble(PQ)   PQ.mesh (plateQuadMesh), PQ.ABD, PQ.As, optional PQ.press (rows [q x1 y1 x2 y2]: pressure on
%   the part of the plate inside the rectangle, tested at the Gauss points, as in plateSolve), PQ.pts (rows [x y Fx Fy Fz Mbx Mby], snapped
%   to the nearest node). PQ.NM (6 x 1 hygrothermal resultants) is applied like in plateSolve. PQ.ipatch (rows [qx qy x1 y1 x2 y2]: in-plane
%   force per area, like the pressure). PQ.lines (rows [edge s1 s2 qx qy qz], roadmap B8: force per length in plate axes on side 1 left,
%   2 right, 3 bottom, 4 top of the rectangle 0..a x 0..b, or of PQ.corners (4 x 2, four-sided outline: left = corner 1 -> 4, right = 2 -> 3,
%   bottom = 1 -> 2, top = 4 -> 3); s from the first corner of the side, s1 = s2 = 0 = the whole side; it acts on the mesh edges on that
%   side, so a hole or notch mouth that opens onto it carries nothing).
%   PQ.ABDe (optional, E x 36, roadmap X44): one ABD per element (nonlinear in-plane shear), used instead of PQ.ABD.
%   PQ.grav [gx gy gz] [mm/s2] (roadmap X105): the weight of the plate (PQ.I), its mass patches PQ.mpatch [mu x1 y1 x2 y2] [tonne/mm2]
%   and point masses PQ.masses [x y m] [tonne], consistent mass times the gravity field (info.Fw, part of F).
%   K sparse (5 DOF per node: u v w bx by), F load vector, edof (E x 20), info.snap = distance of every point load to its node [mm].
% Module: plate (public)  |  used by: plateSolveQ, validation
%   Steps (plate/private): quadSurfaceLoads, quadElement per element, quadEdgeLoads, quadPointLoads.
m = PQ.mesh; E = m.E; nn = m.nn; nd = 5*nn;
[sl,NMv] = quadSurfaceLoads(PQ);
[C,elemFn] = quadElementType(m); ne = 5*size(C,2);             % 4-node MITC4 or 9-node MITC9 (roadmap B5)
edof = zeros(E,ne); for i = 1:size(C,2), edof(:,5*(i-1) + (1:5)) = 5*(C(:,i) - 1) + (1:5); end
Kall = zeros(ne,ne,E); F = zeros(nd,1);
tol = 1e-9*max(m.a,m.b);
for e = 1:E
    if isfield(PQ,'ABDe'), PQ.ABD = reshape(PQ.ABDe(e,:),6,6); end   % nonlinear in-plane shear: the secant ABD of the element (X44)
    [Ke,fe] = elemFn(m.X(C(e,:),:),PQ,NMv,sl,tol);
    Kall(:,:,e) = Ke; F(edof(e,:)) = F(edof(e,:)) + fe;
end
I = repmat(permute(edof,[2 3 1]),1,ne,1); J = repmat(permute(edof,[3 2 1]),ne,1,1);
K = sparse(I(:),J(:),Kall(:),nd,nd); info.snap = zeros(0,1);
if isfield(PQ,'lines') && ~isempty(PQ.lines), F = quadEdgeLoads(F,PQ,m,tol); end
if isfield(PQ,'pts') && ~isempty(PQ.pts), [F,info.snap] = quadPointLoads(F,PQ.pts,m); end
info.Fw = weightLoad(PQ,nd,@() quadMass(PQ,m),'plateQuadAssemble'); F = F + info.Fw;   % weight under PQ.grav (roadmap X105)
end
