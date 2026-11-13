function P = stPoints(P)
% Module: plate (private)  |  used by: plateMeshAdaptQ, adaptMeshQ
% the parameter lines s, t of the four-sided plate pass through every point support (roadmap X62), so the point stays a node of the
% adapted mesh: (s, t) of the point by Newton steps on the bilinear corner map x(s,t) of plateSkewMesh; P.map follows P.st
c = P.cons; if ~isempty(c), c = c([c.x1] == [c.x2] & [c.y1] == [c.y2]); end
C = P.corners;
for k = 1:numel(c)
    st = [0.5 0.5];
    for it = 1:20                                                    % x = (1-s)(1-t)C1 + s(1-t)C2 + s t C3 + (1-s) t C4
        s = st(1); t = st(2); x = (1-s)*(1-t)*C(1,:) + s*(1-t)*C(2,:) + s*t*C(3,:) + (1-s)*t*C(4,:);
        J = [(1-t)*(C(2,:) - C(1,:)) + t*(C(3,:) - C(4,:)); (1-s)*(C(4,:) - C(1,:)) + s*(C(3,:) - C(2,:))]';
        st = st - (J\(x - [c(k).x1 c(k).y1])')';
    end
    P.st = {uniquetol([P.st{1} st(1)],1e-12),uniquetol([P.st{2} st(2)],1e-12)};
end
P.map = [numel(P.st{1}) numel(P.st{2})] - 1;
end
