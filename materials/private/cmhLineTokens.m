function [tok,j] = cmhLineTokens(s,after,pat,ec)
% Module: materials (private)  |  used by: cmhMoisture
% tokens (regexp pat) after the first occurrence of 'after' in line s, and the column j (centre ec) nearest each token
o = strfind(s,after); o = o(1) + numel(after) - 1;
[tok,a,b] = regexp(s(o+1:end),pat,'match','start','end'); c = (a + b)/2 + o;
j = zeros(1,numel(tok)); for i = 1:numel(tok), [~,j(i)] = min(abs(ec - c(i))); end
end
