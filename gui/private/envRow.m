function envRow(fig,g,spec)
% ENVROW  labels (row 1) and numeric fields (row 2) of a 2 x n grid g; spec rows: label, Tag, limits. Each field writes the model
% (modelEdit).
% Module: gui (private)  |  used by: guiStepLoads, envAdvancedBlock, guiStepAnalysis, mechAdvancedBlock
g.RowHeight = {'fit','fit'}; g.Padding = [0 0 0 0];
for k = 1:size(spec,1), lb = uilabel(g,'Text',spec{k,1},'WordWrap','on'); lb.Layout.Row = 1; lb.Layout.Column = k; end
for k = 1:size(spec,1)
    ed = uieditfield(g,'numeric','Tag',spec{k,2},'Limits',spec{k,3},'ValueChangedFcn',guarded(fig,@() modelEdit(fig,spec{k,2})));
    ed.Layout.Row = 2; ed.Layout.Column = k;
end
end
