function ws = fixture(name,ws)
% shared values of a validation group, computed once: the group runs when another group needs it first; fixture(name,ws) stores it
persistent cache
if strcmp(name,'reset'), cache = struct(); return; end
if isempty(cache), cache = struct(); end
if nargin > 1, cache.(name) = ws; return; end
if ~isfield(cache,name), [~,cache.(name)] = feval(str2func(['v_' name]),cell(0,7)); end
ws = cache.(name);
end
