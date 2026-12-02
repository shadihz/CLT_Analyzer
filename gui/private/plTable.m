function t = plTable(fig,g,tag,cols,fmt,widths)
% PLTABLE  an editable plate table (Tag) in grid g: edits go to plateTableEdit (through the guard), the selected rows to appdata
% plSel_<Tag>.
% Module: gui (private)  |  used by: plateTabShape, plateTabSupports, plateTabLoads
t = uitable(g,'Tag',tag,'ColumnName',cols,'ColumnEditable',true(1,numel(cols)),'ColumnFormat',fmt,'ColumnWidth',widths, ...
    'CellEditCallback',@(~,ev) guardRun(fig,@plateTableEdit,{fig,tag,ev}), ...
    'CellSelectionCallback',@(~,ev) setappdata(fig,['plSel_' tag],unique(ev.Indices(:,1))'));
end
