function nBad = plateResultsView(fig)
% PLATERESULTSVIEW  Results > Plate from m.res.plate: report text, mode table, transient w(t), convergence table; nBad = result types
% not validated (for the status line).
% Module: gui (private)  |  used by: plateSolveCb, plateView, resultsView
m = getappdata(fig,'model'); pr = m.res.plate; tg = @(t) findall(fig,'Tag',t); nBad = 0;
if isempty(pr), set(tg('v3PlReport'),'Value',{'Model changed - press Solve (Analysis > Plate).'}); return; end
[o,nBad] = modelPlateText(m,pr,m.res.plateCv); set(tg('v3PlReport'),'Value',o);
if ~isempty(pr.eig)
    e = pr.eig; set(tg('v3PlEigTab'),'Data',[num2cell((1:numel(e.val))') num2cell(e.val(:)) e.titles(:)]);
end
if strcmp(pr.kind,'transient')
    tr = pr.Res.trans; ax = tg('v3PlTrAx'); cla(ax); plot(ax,tr.t,tr.wp,'LineWidth',1.4);
    yline(ax,tr.wst,'k--','static','LabelHorizontalAlignment','left'); xline(ax,tr.tpeak,'r:','peak'); grid(ax,'on');
    title(ax,'w(t) at the plate centre'); xlabel(ax,'time [s]'); ylabel(ax,'w [mm]');
end
if strcmp(pr.kind,'convergence'), set(tg('v3PlConvTab'),'Data',plateConvTable(pr.cv)); end
end
