function L = aqSupports(L,P,clampSeg)
% Module: plate (private)  |  used by: plateAccuracyQ
% singular-location lines of the point supports that hold w, then of the clamped / fixed edges
if isfield(P,'cons')
    for r = 1:numel(P.cons)
        c = P.cons(r);
        if c.x1 == c.x2 && c.y1 == c.y2 && c.dof(3), L{end+1} = sprintf('  - point support at (%.1f, %.1f): the reaction and the moments next to it are singular.',c.x1,c.y1); end %#ok<AGROW>
    end
end
if ~isempty(clampSeg), L{end+1} = '  - clamped / fixed edges: the bending moment and the ply stresses change steeply in a thin layer next to the edge; the peak at element centroids keeps growing with refinement there.'; end
end
