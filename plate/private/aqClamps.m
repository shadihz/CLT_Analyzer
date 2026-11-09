function clampSeg = aqClamps(P)
% Module: plate (private)  |  used by: plateAccuracyQ
% clamped or fixed edge segments [x1 y1 x2 y2] (w, bx, by held along a line)
clampSeg = zeros(0,4);
if ~isfield(P,'cons'), return; end
for r = 1:numel(P.cons)
    c = P.cons(r);
    if c.dof(3) && c.dof(4) && c.dof(5) && hypot(c.x2 - c.x1,c.y2 - c.y1) > 0, clampSeg(end+1,:) = [c.x1 c.y1 c.x2 c.y2]; end %#ok<AGROW>
end
end
