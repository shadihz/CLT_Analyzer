function guiPlate(fig,parent)
% GUIPLATE  Analysis > Plate (plan W2b S4a, design board 3): four tabs Shape & mesh / Supports / Loads / Solve on the left, the
% model preview (outline, mesh, cutouts, supports, loads) with its click bar (plateClickCb) and the mesh summary on the right.
% Module: gui (private)  |  used by: guiStepAnalysis
g = uigridlayout(parent,[1 2]); g.ColumnWidth = {'1.1x','1x'}; g.Padding = [0 0 0 0];
tg = uitabgroup(g,'Tag','v3PlTabs');
plateTabShape(fig,uitab(tg,'Title','Shape & mesh'));
plateTabSupports(fig,uitab(tg,'Title','Supports'));
plateTabLoads(fig,uitab(tg,'Title','Loads'));
plateTabSolve(fig,uitab(tg,'Title','Solve'));
r = uigridlayout(g,[3 1]); r.RowHeight = {'fit','1x','fit'}; r.Padding = [0 0 0 0];
c = uigridlayout(r,[1 4]); c.ColumnWidth = {'1.6x','1.2x','fit','fit'}; c.Padding = [0 0 0 0]; T = plateTypes();
uidropdown(c,'Tag','v3PlClick','Items',{'Click on plate: no action','Click on plate: place point support','Click on plate: delete nearest support', ...
    'Click on plate: add point load','Click on plate: add outline vertex (free outline)','Click on plate: move outline vertex (press, drag, release)'}, ...
    'ItemsData',{'none','support','delete','load','vertex','move'});
uidropdown(c,'Tag','v3PlPlace','Items',T.ctypes([2 3 4 7]),'Value',T.ctypes{2},'Tooltip','type of a support placed by click');
uicheckbox(c,'Tag','v3PlSnap','Text','snap to node','Value',true,'Tooltip','grid: supports and point loads go to the nearest grid node; meshed outlines: supports always go to a mesh node');
uibutton(c,'Text','New outline','Tag','v3PlNewOutline','ButtonPushedFcn',guarded(fig,@() plateClickCb(fig,'new',[])));
ax = newAxes(r,'v3PlPreview',2,1); ax.ButtonDownFcn = @(~,e) guardRun(fig,@plateClickCb,{fig,'press',e});
try, disableDefaultInteractivity(ax); catch, end %#ok<NOCOMMA>
uilabel(r,'Tag','v3PlMeshInfo','Text','','WordWrap','on','FontAngle','italic');
plateView(fig);
end
