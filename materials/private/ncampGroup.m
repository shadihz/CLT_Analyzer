function gi = ncampGroup(gn,p,sel)
% Module: materials (private)  |  used by: ncampTable
% column group to read: shear at 5 % strain for S; the selected data kind (normalized / measured), else measured, else the first
kind = repmat({''},1,numel(gn)); kind(contains(lower(gn),'normal')) = {'normalized'}; kind(contains(lower(gn),'measured')) = {'measured'};
ok = true(1,numel(gn)); if strcmp(p,'S'), ok = contains(gn,'5%'); end
if any(ok & strcmp(kind,sel)), ok = ok & strcmp(kind,sel); elseif any(ok & strcmp(kind,'measured')), ok = ok & strcmp(kind,'measured'); end
gi = find(ok,1);
end
