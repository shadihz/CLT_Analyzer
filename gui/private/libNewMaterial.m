function [m,nm] = libNewMaterial(m)
% LIBNEWMATERIAL  append a blank project material 'Material n' (first free n) with the materialSchema defaults (old GUI addMat).
% Module: gui (private)  |  used by: libAction
sch = materialSchema(); n = size(m.mats,1) + 1;
while any(strcmp(m.mats(:,1),sprintf('Material %d',n))), n = n + 1; end
nm = sprintf('Material %d',n); m.mats(end+1,:) = [{nm} {sch.def}];
end
