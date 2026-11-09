function sg = sgPointLoads(P)
% Module: plate (private)  |  used by: plateSingularities
% point loads with a non-zero force or moment
sg = sgEmpty();
if ~isfield(P,'pts') || isempty(P.pts), return; end
for r = 1:size(P.pts,1)
    if any(abs(P.pts(r,3:7)) > 0)
        sg(end+1) = struct('type','point load','x',P.pts(r,1),'y',P.pts(r,2),'r',0,'dev',NaN, ...
            'note','point load: deflection, moments and stresses under the load are singular'); %#ok<AGROW>
    end
end
end
