function v = libByName(names,cols)
% LIBBYNAME  library columns cols (materialLibrary rows) of the materials with these names; 0 where a name is not in the library.
% Module: gui (private)  |  used by: matsUpgrade
lb = materialLibrary(''); [tf,ix] = ismember(names,lb(:,2)); v = zeros(numel(names),numel(cols)); v(tf,:) = cell2mat(lb(ix(tf),cols));
end
