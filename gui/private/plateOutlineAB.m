function p = plateOutlineAB(p)
% PLATEOUTLINEAB  a, b = the bounding box while the four-sided plate or the free outline is on (the exact mesh is then off); the
% rectangle a, b is kept in p.rectAB and comes back when the outline is switched off (old GUI syncOutlineSize).
% Module: gui (private)  |  used by: plateSync
kept = isfield(p,'rectAB') && ~isempty(p.rectAB);
if p.quad(1) || p.tri(1)
    p.map(1) = 0;
    if ~kept, p.rectAB = [p.a p.b]; end
    if p.quad(1), C = plateCorners(p); else, C = reshape(cell2mat(p.outline),[],2); end
    p.a = max([1; C(:,1)]); p.b = max([1; C(:,2)]);
elseif kept
    p.a = p.rectAB(1); p.b = p.rectAB(2); p.rectAB = [];
end
end
