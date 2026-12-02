function ri = plateMatchEdge(p,xy)
% PLATEMATCHEDGE  region of a constraint segment: plate edge 1-4 when it coincides with one (four-sided plate: its corners),
% 5 = segment / point (old GUI matchEdgeG).
% Module: gui (private)  |  used by: plateEditC
if ~p.quad(1), ri = matchEdge(xy,p.a,p.b); return; end
ri = 5;
for k = 1:4
    e = plateEdgeXY(p,k); tl = 1e-9*max(1,max(abs(e)));
    if all(abs(xy - e) < tl) || all(abs(xy([3 4 1 2]) - e) < tl), ri = k; return; end
end
end
