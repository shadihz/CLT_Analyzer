function msg = matSaveMine(m)
% MATSAVEMINE  the imported project materials (those with statistics) into the user library file, read by materialLibrary at
% every start (old GUI saveUserLib). File: appdata cltUserLibrary, else <prefdir>/CLT_Analyzer_user_materials.csv.
% Module: gui (private)  |  used by: libAction
uf = getappdata(0,'cltUserLibrary'); if isempty(uf), uf = fullfile(prefdir,'CLT_Analyzer_user_materials.csv'); end
dm = m.mats; sel = ismember(dm(:,1),m.matStats.material);
if ~any(sel), error('No imported material in the project to save.'); end
r0 = cell(0,size(dm,2)); s0 = m.matStats([],:); if isfile(uf), [r0,s0] = importMaterialCSV(uf); end
keep = ~ismember(r0(:,1),dm(sel,1));
exportMaterialCSV(uf,[r0(keep,:); dm(sel,:)],[s0(ismember(s0.material,r0(keep,1)),:); m.matStats(ismember(m.matStats.material,dm(sel,1)),:)]);
msg = sprintf('Saved %d material(s) to your library (%s)',nnz(sel),uf);
end
