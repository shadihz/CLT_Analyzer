function [cap,last] = ncampCaption(L,e,isEnv)
% Module: materials (private)  |  used by: ncampTable
% caption 'Table n-m: text' below the Env line L{e} (within 45 lines, before the next Env line): cap = {number, text}, last = line above it
cap = ''; last = min(numel(L),e + 45);
for k = e+1:last
    if isEnv(k), last = k - 1; return; end
    t = regexp(L{k},'^\s*Table\s+(\d+-\d+):\s*(.*?)\s*$','tokens','once');
    if ~isempty(t), cap = t; last = k - 1; return; end
end
end
