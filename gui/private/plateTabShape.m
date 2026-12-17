function plateTabShape(fig,tab)
% PLATETABSHAPE  tab Shape & mesh: plate size, mesh and grading, mesh mode, cutouts and notches, exact hole / notch mesh,
% four-sided plate, free outline (the old GUI's Geometry & mesh tab).
% Module: gui (private)  |  used by: guiPlate
T = plateTypes(); g = uigridlayout(tab,[14 1]); g.RowHeight = {'fit','fit','fit',110,'fit','fit','fit','fit','fit','fit',100,'fit',90,'fit'}; g.Scrollable = 'on';
gr = {{'uniform','fine at start','fine at end','fine at both ends','fine in the middle'},{'uniform','start','end','ends','centre'}};
s = uigridlayout(g,[5 4]); s.RowHeight = repmat({'fit'},1,5); s.ColumnWidth = {'fit','1x','fit','1x'}; s.Padding = [0 0 0 0];
plCtl(fig,s,'a (x) [mm]','v3PlA','num',[1 Inf]); plCtl(fig,s,'b (y) [mm]','v3PlB','num',[1 Inf]);
plCtl(fig,s,'elements nx','v3PlNx','num',[2 100]); plCtl(fig,s,'elements ny','v3PlNy','num',[2 100]);
plCtl(fig,s,'grading in x','v3PlGx','drop',gr); plCtl(fig,s,'grading in y','v3PlGy','drop',gr); plCtl(fig,s,'size ratio','v3PlGr','num',[1 50]);
plCtl(fig,s,'mesh','v3PlMesh','drop',{{'manual','auto: scenario','auto: error target'},{'manual','scenario','error'}});
plCtl(fig,s,'target error [%]','v3PlTarget','num',[0.5 50]);
uilabel(g,'Text','Cutouts (elements whose centre lies inside are removed)','FontWeight','bold');
plTable(fig,g,'v3PlCuts',{'On','Shape','x1 | xc | root x','y1 | yc | root y','x2 | radius | angle [deg]','y2 | root rad.'}, ...
    {'logical',T.cutShapes,'numeric','numeric','numeric','numeric'},{28,108,62,62,72,62});
c = uigridlayout(g,[1 2]); c.ColumnWidth = {'1x',170}; c.Padding = [0 0 0 0];
plBtns(fig,c,{'Add rectangle','v3PlAddRect','addRect';'Add circular hole','v3PlAddHole','addHole';'Delete selected','v3PlDelCut','delCut'});
uidropdown(c,'Tag','v3PlCutPreset','Items',{'Cutout presets...','L-shaped plate','Plate with central opening','Plate with central circular hole', ...
    'Notch at the left edge','V-notch at the left edge'},'ItemsData',0:5,'ValueChangedFcn',guarded(fig,@() plateAction(fig,'cutPreset')));
plateShapeBlocks(fig,g);
uilabel(g,'Text','Laminate zones (ply drops, X33): elements whose centre lies inside take the block repeated (material and ply t of layer 1); grid mesh, static and buckling','FontWeight','bold','WordWrap','on');
plTable(fig,g,'v3PlZones',{'On','x1','y1','x2','y2','block angles','repeats'},{'logical','numeric','numeric','numeric','numeric','char','numeric'},{28,52,52,52,52,120,56});
c = uigridlayout(g,[1 2]); c.ColumnWidth = {'fit','fit'}; c.Padding = [0 0 0 0];
plBtns(fig,c,{'Add zone','v3PlAddZone','addZone';'Delete selected','v3PlDelZone','delZone'});
end
