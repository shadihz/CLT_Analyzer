function ok = loBoundable(p)
% LOBOUNDABLE  the closed-form buckling and first-ply factors bound the FE values of plate p from above (roadmap X32b): a rectangle
% (grid mesh) without cutouts or laminate zones whose supports hold w with no rotation besides the simply supported hard type.
% Module: gui (private)  |  used by: loRerank
on = @(t) isempty(t) || ~any(cell2mat(t(:,1)));
c = p.constraints(cell2mat(p.constraints(:,1)),:); fl = cell2mat(c(:,8:12));
ss = strcmp(c(:,2),'Simply supported (hard)') | ~any(fl(:,4:5),2);
ok = on(p.cutouts) && on(p.zones) && ~p.quad(1) && ~p.tri(1) && all(ss);
end
