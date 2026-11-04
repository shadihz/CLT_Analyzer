function exportMaterialCSV(file,rows,stats)
% EXPORTMATERIALCSV  material table rows (and their statistics) to a long-layout CSV that importMaterialCSV reads back (roadmap F4).
%   exportMaterialCSV(file,rows,stats)  rows: material table rows (name + 25 values in table units); stats (optional): table from
%   importMaterialCSV (material, property, mean, sd, n, source); its SD, n and source are written next to the matching values.
% Module: materials (public)  |  used by: <GUI>, validation
P = {'E1','E2','G12','nu12','Xt','Xc','Yt','Yc','S','a1','a2','b1','b2','Tg0','rho','Zt','ILSS','GIc','GIIc','G13','G23','Ez','cell','K12','n12'};
U = {'GPa','GPa','GPa','','MPa','MPa','MPa','MPa','MPa','1e-6/K','1e-6/K','','','C','kg/m3','MPa','MPa','J/m2','J/m2','GPa','GPa','GPa','mm','MPa',''};
if nargin < 3 || isempty(stats), stats = table(cell(0,1),cell(0,1),zeros(0,1),zeros(0,1),zeros(0,1),cell(0,1),'VariableNames',{'material','property','mean','sd','n','source'}); end
fid = fopen(file,'w'); if fid < 0, error('exportMaterialCSV:write','Cannot write %s',file); end
cl = onCleanup(@() fclose(fid));
fprintf(fid,'material,property,value,sd,n,unit,source\n');
q = @(s) ['"' strrep(s,'"','""') '"'];
for m = 1:size(rows,1)
    for j = 1:25
        k = find(strcmp(stats.material,rows{m,1}) & strcmp(stats.property,P{j}),1); sd = ''; n = ''; src = '';
        if ~isempty(k)
            if ~isnan(stats.sd(k)), sd = num(stats.sd(k)); end
            if ~isnan(stats.n(k)), n = sprintf('%d',stats.n(k)); end
            src = stats.source{k};
        end
        fprintf(fid,'%s,%s,%s,%s,%s,%s,%s\n',q(rows{m,1}),P{j},num(rows{m,j+1}),sd,n,U{j},q(src));
    end
end
    function s = num(x)
        s = sprintf('%.15g',x); if str2double(s) ~= x, s = sprintf('%.17g',x); end   % shortest of the two that reads back exactly
    end
end
