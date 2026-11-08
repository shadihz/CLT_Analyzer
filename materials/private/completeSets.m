function [R,skipped] = completeSets(R)
% Module: materials (private)  |  used by: importMaterialPDF
% keep the materials / environments that have all required properties (materialSchema); skipped: the others with what they miss
sch = materialSchema(); need = {sch([sch.required]).prop}; [grp,~,ig] = unique(strcat({R.mat},'|',{R.env}),'stable');
okG = arrayfun(@(g) all(ismember(need,{R(ig == g).prop})),1:numel(grp));
skipped = arrayfun(@(g) sprintf('%s (missing %s)',strrep(grp{g},'|',' '),strjoin(setdiff(need,{R(ig == g).prop},'stable'),' ')),find(~okG),'UniformOutput',false);
R = R(okG(ig));
end
