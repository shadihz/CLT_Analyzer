function plateTabSupports(fig,tab)
% PLATETABSUPPORTS  tab Supports: presets, constraint table (type, region, segment, DOF flags), Add edge / Add point / Duplicate /
% Delete (the old GUI's Supports tab; clicks on the preview: guiPlate, plateClickCb); the displacement u0, v0 of the rigid edge rows (X96)
% and the pin offset e, h of the rigid rail rows (X98).
% Module: gui (private)  |  used by: guiPlate
T = plateTypes(); g = uigridlayout(tab,[5 1]); g.RowHeight = {'fit','fit','1x','fit','fit'};
p = uigridlayout(g,[1 3]); p.ColumnWidth = {'1x','fit','fit'}; p.Padding = [0 0 0 0];
uidropdown(p,'Tag','v3PlPreset','Items',T.presets,'ItemsData',1:numel(T.presets));
uibutton(p,'Text','Apply preset','Tag','v3PlPresetApply','ButtonPushedFcn',guarded(fig,@() plateAction(fig,'preset')));
uibutton(p,'Text','Clear all','Tag','v3PlClearC','ButtonPushedFcn',guarded(fig,@() plateAction(fig,'clearC')));
uilabel(g,'Text','Constraints (flags of an inclined edge are in the edge frame: u_t u_n w b_t b_n)','FontWeight','bold');
plTable(fig,g,'v3PlCons',{'On','Type','Region','x1 [mm]','y1 [mm]','x2 [mm]','y2 [mm]','u','v','w','bx','by'}, ...
    [{'logical',T.ctypes,T.cregions} repmat({'numeric'},1,4) repmat({'logical'},1,5)],{32,170,125,55,55,55,55,32,32,32,32,32});
plBtns(fig,g,{'Add edge','v3PlAddEdge','addEdge';'Add point','v3PlAddPointC','addPointC';'Duplicate','v3PlDupC','dupC';'Delete selected','v3PlDelC','delC'});
r = uigridlayout(g,[1 8]); r.ColumnWidth = {'fit','1x','fit','1x','fit','1x','fit','1x'}; r.Padding = [0 0 0 0];   % rigid edge motion (X96), rail pin (X98)
plCtl(fig,r,'Rigid edge u0 [mm]','v3PlRigidU','num',[-Inf Inf]); plCtl(fig,r,'v0 [mm]','v3PlRigidV','num',[-Inf Inf]);
plCtl(fig,r,'Rail pin e [mm]','v3PlRailE','num',[-Inf Inf]); plCtl(fig,r,'h [mm]','v3PlRailH','num',[-Inf Inf]);
end
