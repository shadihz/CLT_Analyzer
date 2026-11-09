function [idx,w_] = quadConsNodes(s,m,tol,edgesM)
% Module: plate (private)  |  used by: quadConstraints
% mesh nodes on constraint s (a point must coincide with a node, a line must touch two or more); w_ warns when the touched nodes
% are not neighbours along the whole line (the support then acts only at those nodes)
w_ = ''; p1 = [s.x1 s.y1]; v = [s.x2 s.y2] - p1; L2 = dot(v,v);
if L2 < tol^2
    d = hypot(m.X(:,1) - p1(1),m.X(:,2) - p1(2)); on = d < tol;
    if ~any(on), error('plateSolveQ:point','Constraint row %d: a point constraint must coincide with a mesh node (nearest node %.3g mm away).',s.row,min(d)); end
else
    t = ((m.X(:,1) - p1(1))*v(1) + (m.X(:,2) - p1(2))*v(2))/L2;
    d = hypot(m.X(:,1) - (p1(1) + t*v(1)),m.X(:,2) - (p1(2) + t*v(2))); on = d < tol & t > -1e-9 & t < 1 + 1e-9;
end
idx = find(on); if L2 >= tol^2 && numel(idx) < 2, error('plateSolveQ:line','Constraint row %d: the line touches %d mesh node(s), so it would not act: on this mesh a support must follow mesh nodes (plate or notch edges).',s.row,numel(idx)); end
if L2 >= tol^2                                               % touched nodes must be neighbours and reach the line ends, or the line only acts at those nodes
    [ts,o] = sort(t(idx)); ids = idx(o); gapOK = ismember(sort([ids(1:end-1) ids(2:end)],2),edgesM,'rows');
    if isfield(m,'notch'), mid = (m.X(ids(1:end-1),:) + m.X(ids(2:end),:))/2; gapOK = gapOK | inpolygon(mid(:,1),mid(:,2),m.notch.poly(:,1),m.notch.poly(:,2)); end   % the notch mouth is a real gap
    if ~all(gapOK) || ts(1) + 1 - ts(end) > max(diff(ts)), w_ = sprintf('Support row %d acts only at %d mesh nodes, not along its whole line: on this mesh a support must follow mesh lines.',s.row,numel(idx)); end
end
end
