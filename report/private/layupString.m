function s = layupString(L,C)
% Module: report (private)  |  used by: buildReport
n = numel(L.t);
parts = arrayfun(@(x) sprintf('%g',x),L.th(:)','UniformOutput',false);
if numel(unique(L.mat)) > 1
    parts = cellfun(@(p,m) sprintf('%s_m%d',p,m),parts,num2cell(L.mat(:)'),'UniformOutput',false);
end
s = ['[' strjoin(parts,'/') ']'];
if C.symGeom && n > 1
    if mod(n,2) == 0
        s = [s '  =  [' strjoin(parts(1:n/2),'/') ']s'];
    else
        s = [s '  =  [' strjoin(parts(1:(n+1)/2),'/') ']s  (middle ply counted once)'];
    end
end
end
