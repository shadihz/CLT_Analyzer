function ok = plateOnPlate(p,x,y)
% PLATEONPLATE  the point (x, y) lies on the plate: the rectangle a x b, and inside the four-sided outline or the free outline
% when one is on (old GUI clickOnPlate).
% Module: gui (private)  |  used by: plateClick, plvClick
ok = x >= 0 && x <= p.a && y >= 0 && y <= p.b;
if ok && p.quad(1), C = plateCorners(p); ok = inpolygon(x,y,C(:,1),C(:,2)); end
if ok && p.tri(1), C = reshape(cell2mat(p.outline),[],2); ok = size(C,1) >= 3 && inpolygon(x,y,C(:,1),C(:,2)); end
end
