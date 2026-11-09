function holeCutCheck(P)
% Module: plate (private)  |  used by: plateSolveHole
% exactly one circular hole or V-notch; a hole inside the plate with a clear margin to every edge
if ~isfield(P,'cut') || size(P.cut,1) ~= 1 || ~ismember(P.cut(1,1),[2 3])
    error('plateSolveHole:cut','The mapped mesh needs exactly one circular hole or one V-notch and no other cutout.');
end
c = P.cut(1,:); cx = c(2); cy = c(3); r = c(4); isNotch = c(1) == 3;
if ~isNotch && (~(r > 0) || min([cx cy P.a - cx P.b - cy]) <= 1.05*r)
    error('plateSolveHole:place','The hole (radius %.3g) must lie inside the plate with a clear margin of at least 5 %% of the radius to every edge.',r);
end
end
