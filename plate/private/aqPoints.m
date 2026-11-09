function L = aqPoints(L,P)
% Module: plate (private)  |  used by: plateAccuracyQ
% singular-location lines of the point loads with a non-zero force or moment
if ~isfield(P,'pts') || isempty(P.pts), return; end
for r = 1:size(P.pts,1)
    if any(abs(P.pts(r,3:7)) > 0), L{end+1} = sprintf('  - point load at (%.1f, %.1f): deflection, moments and stresses under the load are singular.',P.pts(r,1),P.pts(r,2)); end %#ok<AGROW>
end
end
