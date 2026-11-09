function sg = sgPointSupports(P)
% Module: plate (private)  |  used by: plateSingularities
% point supports that hold w
sg = sgEmpty();
if ~isfield(P,'cons'), return; end
for r = 1:numel(P.cons)
    c = P.cons(r);
    if c.x1 == c.x2 && c.y1 == c.y2 && c.dof(3)
        sg(end+1) = struct('type','point support','x',c.x1,'y',c.y1,'r',0,'dev',NaN, ...
            'note','point support: the reaction and the moments next to it are singular'); %#ok<AGROW>
    end
end
end
