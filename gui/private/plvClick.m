function plvClick(fig,evt)
% PLVCLICK  a click on the 2-D field map: probe the shown field or query node and element there (list v3PlMapClick; the query
% point fields follow the click). A click outside the plate does nothing (old GUI onPlateClick modes 1 and 5).
% Module: gui (private)  |  used by: plvPage
xy = clickPoint(findall(fig,'Tag','v3PlFieldMap'),evt);
if ~plateOnPlate(getappdata(fig,'model').plate,xy(1),xy(2)), return; end
switch get(findall(fig,'Tag','v3PlMapClick'),'Value')
    case 'probe', plvProbe(fig,xy);
    case 'query', s = plvState(fig); s.q = xy; setappdata(fig,'plView',s); plvQuery(fig);
end
end
