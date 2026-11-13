function [as,at,why] = quadAttract(P)
% Module: plate (private)  |  used by: plateScenarioQ
% grading attractors [from to] in (s, t) of the four-sided plate (X65): obtuse corners, point loads and point supports (inverse corner
% map), fixed or clamped sides. shortcut: every corner above 90 deg is graded whatever its edges (singular for simply supported
% sides, a few extra elements otherwise); upgrade with the corner eigenequations of Burton-Sinclair if that costs too much
C = P.corners; as = zeros(0,2); at = zeros(0,2); why = {}; sc = [0 1 1 0]; tc = [0 0 1 1];
for k = 1:4
    e1 = C(mod(k - 2,4) + 1,:) - C(k,:); e2 = C(mod(k,4) + 1,:) - C(k,:); ang = acosd(dot(e1,e2)/norm(e1)/norm(e2));
    if ang > 90 + 1e-6, as(end+1,:) = sc([k k]); at(end+1,:) = tc([k k]); why{end+1} = sprintf('obtuse corner (%.0f deg)',ang); end %#ok<AGROW>
end
xy = zeros(0,2); if isfield(P,'pts') && ~isempty(P.pts), xy = P.pts(any(abs(P.pts(:,3:7)) > 0,2),1:2); end
c = P.cons; if ~isempty(c), pt = [c.x1] == [c.x2] & [c.y1] == [c.y2]; cp = c(pt); cp = cp(arrayfun(@(q) q.dof(3),cp)); xy = [xy; [cp.x1]' [cp.y1]']; c = c(~pt); end
for k = 1:size(xy,1)
    st = cornerInv(C,xy(k,:)); as(end+1,:) = st([1 1]); at(end+1,:) = st([2 2]); why{end+1} = sprintf('point at (%g, %g)',xy(k,1),xy(k,2)); %#ok<AGROW>
end
[as2,at2,why2] = quadSideAttract(C,c); as = [as; as2]; at = [at; at2]; why = [why why2];
end
