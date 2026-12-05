function p = plateClickVertex(p,mode,x,y,o)
% PLATECLICKVERTEX  free-outline clicks: 'new' empties the outline (free outline on), 'vertex' appends the click (x, y >= 0; no
% zero-length edge; also outside the outline: the bounding box grows), 'move' puts the vertex nearest to o.from at the click
% (old GUI triNewOutline, triClickVertex, triDragStart / triDragEnd).
% Module: gui (private)  |  used by: plateClick
q = max([x y],0); d = p.outline;
switch mode
    case 'new'
        p.tri(1) = 1; p.outline = cell(0,2);
    case 'vertex'
        if ~p.tri(1), error('Add outline vertex: switch the free outline on first (Shape & mesh).'); end
        if isempty(d) || ~any(all(abs(cell2mat(d([1 end],:)) - q) < 1e-9,2)), p.outline = [d; num2cell(q)]; end
    otherwise
        if ~p.tri(1) || isempty(d), return; end
        C = cell2mat(d); [~,k] = min(hypot(C(:,1) - o.from(1),C(:,2) - o.from(2))); p.outline(k,:) = num2cell(q);
end
end
