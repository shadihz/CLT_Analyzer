function [rows,ws] = v_D(rows)
% D. material library sanity
lib = materialLibrary(); bad = 0;
for k = 1:size(lib,1)
    v = cell2mat(lib(k,[3:5 7:11 17:21]));
    if any(v <= 0) || lib{k,6}^2*lib{k,4}/lib{k,3} >= 1, bad = bad + 1; end
end
rows(end+1,:) = rec('D1 library: materials with non-physical data',0,bad,0,'count');
ws = struct();
end
