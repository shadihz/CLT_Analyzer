function s = hygList(T,names,prop)
% HYGLIST  the old comma list of a per-material property (k3, D3 or Mm of table T = m.matHyg) in material order; '' unless it is
% given for every material (the old format cannot say which material a partial list belongs to). Shortest text that reads back exactly.
% Module: gui (private)  |  used by: modelExportOld
s = ''; [in,k] = ismember(names(:),T.name); v = zeros(numel(names),1); v(in) = T.(prop)(k(in));
if isempty(v) || ~all(v > 0), return; end
t = arrayfun(@(x) sprintf('%.15g',x),v,'UniformOutput',false); w = str2double(t) ~= v;
t(w) = arrayfun(@(x) sprintf('%.17g',x),v(w),'UniformOutput',false); s = strjoin(t,', ');
end
