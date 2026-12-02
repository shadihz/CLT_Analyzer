function d = plateActVertex(d,act)
% PLATEACTVERTEX  free-outline vertices: add one midway on the closing edge (no zero-length edge) or delete the last (at least
% three stay; old GUI triVertex).
% Module: gui (private)  |  used by: plateAction
if strcmp(act,'addVertex') && ~isempty(d), d(end+1,:) = num2cell((cell2mat(d(end,:)) + cell2mat(d(1,:)))/2);
elseif strcmp(act,'delVertex') && size(d,1) > 3, d(end,:) = [];
end
end
