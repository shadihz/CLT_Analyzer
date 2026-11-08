function [rows,stats,info] = recordsToMaterials(R)
% Module: materials (private)  |  used by: importMaterialPDF
% table-document records -> material table rows through importMaterialCSV (units, checks, estimates); info.B: the document's B-basis
% values in table units
tmp = [tempname '.csv']; fid = fopen(tmp,'w'); cl = onCleanup(@() delete(tmp));
q = @(s) ['"' strrep(s,'"','""') '"']; f = @(x) strrep(sprintf('%.15g',x),'NaN','');
fprintf(fid,'material,environment,property,value,sd,n,unit,source\n');
for k = 1:numel(R)
    fprintf(fid,'%s,%s,%s,%.15g,%s,%s,%s,%s\n',q(R(k).mat),q(R(k).env),R(k).prop,R(k).mean,f(R(k).sd),f(R(k).n),R(k).unit,q(R(k).src));
end
fclose(fid);
[rows,stats,info] = importMaterialCSV(tmp);
kB = find(~isnan([R.B])); u = {R(kB).unit}; fac = ones(1,numel(kB));
fac(strcmp(u,'ksi')) = unitFactor('str','ksi'); fac(strcmp(u,'Msi')) = unitFactor('mod','Msi');
info.B = table(strcat({R(kB).mat},' (',{R(kB).env},')')',{R(kB).prop}',([R(kB).B].*fac)','VariableNames',{'material','property','B'});
end
