function [names,rows,src] = libRows(m,scope)
% LIBROWS  materials of a library scope: names, value rows (table units, materialSchema order after the name) and source notes.
%   scope 'project' = the model's materials, 'library' = materialLibrary (with the user library), 'mine' = the user library only.
% Module: gui (private)  |  used by: libList, libForm
if strcmp(scope,'project')
    names = m.mats(:,1); rows = m.mats; src = repmat({'in project'},size(names)); return
end
la = materialLibrary(); sch = materialSchema();
if strcmp(scope,'mine'), la = la(strcmp(la(:,1),'User library'),:); end
names = la(:,2); rows = la(:,[2 sch.lib]); src = strcat(la(:,1),{' · '},la(:,24));
end
