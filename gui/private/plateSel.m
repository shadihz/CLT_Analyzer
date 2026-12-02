function r = plateSel(fig,tag)
% PLATESEL  selected row numbers of plate table tag ([] when none; set by the tables' CellSelectionCallback).
% Module: gui (private)  |  used by: plateAction, platePreview
r = []; if isappdata(fig,['plSel_' tag]), r = getappdata(fig,['plSel_' tag]); end
end
