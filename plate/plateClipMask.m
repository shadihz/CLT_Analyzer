function act = plateClipMask(Res,cut)
% PLATECLIPMASK  active elements left after a section cut (roadmap C2, C5): one rule for every 3D view.
%   act = plateClipMask(Res,cut)  cut = [axis value] keeps the elements whose centre has x (axis 1) or y (axis 2) <= value; [] keeps all.
% Module: plate (public)  |  used by: <GUI>, plateSolid, validation
act = true(size(Res.nodes,1),1); if isfield(Res,'active'), act = logical(Res.active(:)); end
if ~isempty(cut)
    xy = {Res.X(:),Res.Y(:)}; c = xy{cut(1)}; act = act & mean(c(Res.nodes),2) <= cut(2);
end
end
