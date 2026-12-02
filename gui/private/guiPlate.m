function guiPlate(fig,parent)
% GUIPLATE  Analysis > Plate (plan W2b S4a, design board 3): four tabs Shape & mesh / Supports / Loads / Solve on the left, the
% model preview (outline, mesh, cutouts, supports, loads) and the mesh summary on the right.
% Module: gui (private)  |  used by: guiStepAnalysis
g = uigridlayout(parent,[1 2]); g.ColumnWidth = {'1.1x','1x'}; g.Padding = [0 0 0 0];
tg = uitabgroup(g,'Tag','v3PlTabs');
plateTabShape(fig,uitab(tg,'Title','Shape & mesh'));
plateTabSupports(fig,uitab(tg,'Title','Supports'));
plateTabLoads(fig,uitab(tg,'Title','Loads'));
plateTabSolve(fig,uitab(tg,'Title','Solve'));
r = uigridlayout(g,[2 1]); r.RowHeight = {'1x','fit'}; r.Padding = [0 0 0 0];
newAxes(r,'v3PlPreview',1,1);
uilabel(r,'Tag','v3PlMeshInfo','Text','','WordWrap','on','FontAngle','italic');
plateView(fig);
end
