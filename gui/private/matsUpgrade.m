function d = matsUpgrade(d)
% MATSUPGRADE  a material table of an older model file padded to the current 30 columns (old GUI apMaterials): G13 = G12 and
% G23 = E2/2.8 before those inputs existed, no sandwich core data, the old name lookup as Ramberg-Osgood K, n, library Puck p+ / p-,
% beta and in-situ flag by name (else 0).
% Module: gui (private)  |  used by: modelImportOld
if size(d,2) == 20, for r = 1:size(d,1), d(r,21:22) = {d{r,4}, d{r,3}/2.8}; end, end
if size(d,2) == 22, d(:,23:24) = {0}; end
if size(d,2) == 24, ro = shearLawData(d(:,1)); ro(isnan(ro)) = 0; d(:,25:26) = num2cell(ro); end
if size(d,2) == 26, d(:,27:28) = num2cell(libByName(d(:,1),29:30)); end
if size(d,2) == 28, d(:,29:30) = num2cell(libByName(d(:,1),31:32)); end
end
