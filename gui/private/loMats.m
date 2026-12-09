function loMats(fig)
% LOMATS  the material list of Analysis > Layup optimisation follows the project's materials (by name; m.lo.mat keeps the row, back to
% 1 when that row is gone).
% Module: gui (private)  |  used by: modelView
dd = findall(fig,'Tag','v3OpMat'); if isempty(dd), return; end
m = getappdata(fig,'model'); n = size(m.mats,1);
if m.lo.mat > n, m.lo.mat = 1; setappdata(fig,'model',m); end
set(dd,'Items',m.mats(:,1),'ItemsData',1:n);
end
