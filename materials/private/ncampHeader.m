function [tk,c,g,gn] = ncampHeader(L,e)
% Module: materials (private)  |  used by: ncampTable
% environments of an Env line, their centre columns, column groups (a repeated environment starts one) and the group names above
[tk,a,b] = regexp(L{e},'[A-Z]{3}','match','start','end'); c = (a + b)/2;
g = ones(1,numel(tk)); for k = 2:numel(tk), g(k) = g(k-1) + any(strcmp(tk(g(1:k-1) == g(k-1)),tk{k})); end
ng = g(end); gn = repmat({''},1,ng);
for k = e-1:-1:max(1,e-3)                                             % group names: the first line above with text
    s = strtrim(L{k}); if isempty(s), continue; end
    p = strtrim(regexp(s,'\s{2,}','split')); if numel(p) == ng, gn = p; end
    break
end
end
