function ab = plateSpan(P)
% PLATESPAN  extents [a b] in x and y of the plate input P (sides of the rectangle; for a four-sided plate its corners, for a free
% outline its vertices); [] when P has no size (a general mesh). Used by the 3-D matched transverse shear (roadmap X92).
% Module: plate (public)  |  used by: modelPlateInput, plateKeep, pmcOne, pmcFast
ab = []; if isfield(P,'a'), ab = [P.a P.b]; end
if isfield(P,'quadOn') && P.quadOn, ab = max(P.corners) - min(P.corners); end
if isfield(P,'triOn') && P.triOn, ab = max(P.outline) - min(P.outline); end
end
