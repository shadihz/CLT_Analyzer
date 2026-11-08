function [R,skipped] = completeSets(R)
% Module: materials (private)  |  used by: importMaterialPDF
% keep the materials / environments that have all of E1 E2 G12 nu12 Xt Xc Yt Yc S; skipped: the others with what they miss
need = {'E1','E2','G12','nu12','Xt','Xc','Yt','Yc','S'}; [grp,~,ig] = unique(strcat({R.mat},'|',{R.env}),'stable');
okG = arrayfun(@(g) all(ismember(need,{R(ig == g).prop})),1:numel(grp));
skipped = arrayfun(@(g) sprintf('%s (missing %s)',strrep(grp{g},'|',' '),strjoin(setdiff(need,{R(ig == g).prop},'stable'),' ')),find(~okG),'UniformOutput',false);
R = R(okG(ig));
end
