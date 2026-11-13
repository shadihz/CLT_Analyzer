function [as,at,why] = quadAttract(P)
% Module: plate (private)  |  used by: plateScenarioQ
% grading attractors [from to] in (s, t) of the four-sided plate (X65): singular corners (cornerAttract, X66), point loads and point
% supports (inverse corner map), fixed or clamped sides
C = P.corners; xy = zeros(0,2);
if isfield(P,'pts') && ~isempty(P.pts), xy = P.pts(any(abs(P.pts(:,3:7)) > 0,2),1:2); end
c = P.cons; if ~isempty(c), pt = [c.x1] == [c.x2] & [c.y1] == [c.y2]; cp = c(pt); cp = cp(arrayfun(@(q) q.dof(3),cp)); xy = [xy; [cp.x1]' [cp.y1]']; c = c(~pt); end
D = P.ABD(4:6,4:6); [as,at,why] = cornerAttract(C,c,D(1,2)/sqrt(D(1,1)*D(2,2)));   % shortcut: isotropic exponents with nu of the bending stiffness, upgrade for strongly orthotropic laminates
for k = 1:size(xy,1)
    st = cornerInv(C,xy(k,:)); as(end+1,:) = st([1 1]); at(end+1,:) = st([2 2]); why{end+1} = sprintf('point at (%g, %g)',xy(k,1),xy(k,2)); %#ok<AGROW>
end
[as2,at2,why2] = quadSideAttract(C,c); as = [as; as2]; at = [at; at2]; why = [why why2];
end
