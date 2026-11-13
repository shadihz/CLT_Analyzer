function P = stPoints(P)
% Module: plate (private)  |  used by: plateMeshAdaptQ, adaptMeshQ
% the parameter lines s, t of the four-sided plate pass through every point support (roadmap X62), so the point stays a node of the
% adapted mesh: (s, t) of the point by Newton steps on the bilinear corner map x(s,t) of plateSkewMesh; P.map follows P.st
c = P.cons; if ~isempty(c), c = c([c.x1] == [c.x2] & [c.y1] == [c.y2]); end
C = P.corners;
for k = 1:numel(c)
    st = cornerInv(C,[c(k).x1 c(k).y1]);
    P.st = {uniquetol([P.st{1} st(1)],1e-12),uniquetol([P.st{2} st(2)],1e-12)};
end
P.map = [numel(P.st{1}) numel(P.st{2})] - 1;
end
