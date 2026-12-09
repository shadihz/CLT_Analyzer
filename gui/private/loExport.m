function loExport(fig)
% LOEXPORT  the designs table of the shown layup optimisation as CSV (old GUI exportLayup).
% Module: gui (private)  |  used by: resultsPages
r = getappdata(fig,'model').res.lo;
if isempty(r) || ~r.ok, setStatus(fig,'Run the layup optimisation first.','error'); return; end
[f,p] = uiputfile('*.csv','Export optimisation','layup_optimisation.csv'); if isequal(f,0), return; end
vn = matlab.lang.makeUniqueStrings(matlab.lang.makeValidName(get(findall(fig,'Tag','v3OpTab'),'ColumnName')));   % the shown table's names, as the old GUI
try
    writetable(cell2table(r.data,'VariableNames',vn),fullfile(p,f));
catch ME
    setStatus(fig,['Warning: optimisation table not saved (' ME.message ')'],'error'); return
end
setStatus(fig,['Optimisation table saved to ' fullfile(p,f)],'ok');
end
