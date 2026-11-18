function h = djSeq(code)
% half laminate (outer ply first) from a stack code: A = +-45, N = 90_2, Z = 0_2, each followed by its count (none = 1), e.g. 'A18N9Z9'
tk = regexp(code,'([ANZ])(\d*)','tokens'); h = [];
for k = 1:numel(tk)
    s = [45 -45]; if tk{k}{1} == 'N', s = [90 90]; elseif tk{k}{1} == 'Z', s = [0 0]; end
    c = 1; if ~isempty(tk{k}{2}), c = str2double(tk{k}{2}); end
    h = [h repmat(s,1,c)]; %#ok<AGROW>
end
end
