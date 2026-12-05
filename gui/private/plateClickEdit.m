function p = plateClickEdit(p,mode,x,y,o)
% PLATECLICKEDIT  place a point support of type o.type at (x, y), delete the support nearest to it (within 5 % of the larger plate
% side), or add a point load there (Fz = 100 N) (old GUI clickEdit).
% Module: gui (private)  |  used by: plateClick
switch mode
    case 'support'
        p.constraints(end+1,:) = plateCRow(p,o.type,'Segment / point',[x y x y],'p');
    case 'delete'
        dc = p.constraints; if isempty(dc), return; end
        d = arrayfun(@(r) ptSegDist([x y],cell2mat(dc(r,4:7))),1:size(dc,1)); [dm,k] = min(d);
        if dm < 0.05*max(p.a,p.b), p.constraints(k,:) = []; end
    otherwise
        p.pointLoads(end+1,:) = {x,y,0,0,100,0,0};
end
end
