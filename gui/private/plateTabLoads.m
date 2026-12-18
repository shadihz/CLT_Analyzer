function plateTabLoads(fig,tab)
% PLATETABLOADS  tab Loads: pressure, hygrothermal load, contact width (sandwich), point loads, patch and edge line loads (the old
% GUI's Loads tab); self-weight (gravity vector) and point masses / mass patches (roadmap X105).
% Module: gui (private)  |  used by: guiPlate
T = plateTypes(); g = uigridlayout(tab,[11 1]); g.RowHeight = {'fit','fit',110,'fit','fit',130,'fit','fit','fit',90,'fit'};
s = uigridlayout(g,[2 4]); s.RowHeight = {'fit','fit'}; s.ColumnWidth = {'fit','1x','fit','1x'}; s.Padding = [0 0 0 0];
plCtl(fig,s,'Pressure [MPa] (+z)','v3PlP','num',[-Inf Inf]); plCtl(fig,s,'contact width [mm] (sandwich)','v3PlContact','num',[0 Inf]);
h = plCtl(fig,s,'add the hygrothermal load (environment of step 2)','v3PlHygro','box'); h.Layout.Column = [1 4];
uilabel(g,'Text','Point loads','FontWeight','bold');
plTable(fig,g,'v3PlPts',{'x [mm]','y [mm]','Fx [N]','Fy [N]','Fz [N]','Mbx [N.mm]','Mby [N.mm]'},repmat({'numeric'},1,7),repmat({'auto'},1,7));
plBtns(fig,g,{'Add point load','v3PlAddPoint','addPoint';'Delete selected load','v3PlDelPoint','delPoint'});
uilabel(g,'Text','Patch and edge line loads','FontWeight','bold');
plTable(fig,g,'v3PlDist',{'On','Type','Edge','x1 | s1','y1','x2 | s2','y2','qx','qy','qz'}, ...
    [{'logical',T.qtypes,T.edges} repmat({'numeric'},1,7)],{32,190,65,55,55,55,55,55,55,55});
plBtns(fig,g,{'Add patch load','v3PlAddPatch','addPatch';'Add edge line load','v3PlAddEdgeLoad','addEdgeLoad';'Delete selected','v3PlDelDist','delDist'});
uilabel(g,'Text','Weight and masses (statics: weight m g; frequencies and transient: added mass)','FontWeight','bold');
w = uigridlayout(g,[1 7]); w.ColumnWidth = {'fit','fit','1x','fit','1x','fit','1x'}; w.Padding = [0 0 0 0];
h = plCtl(fig,w,'self-weight, gravity [m/s2]','v3PlGrav','box'); h.Tooltip = 'The weight of the plate (ply densities) and of the masses below; a plate standing on an edge gets in-plane weight (prestress for buckling).';
plCtl(fig,w,'gx','v3PlGravX','num',[-Inf Inf]); plCtl(fig,w,'gy','v3PlGravY','num',[-Inf Inf]); plCtl(fig,w,'gz','v3PlGravZ','num',[-Inf Inf]);
plTable(fig,g,'v3PlMass',{'On','Type','x1 | x','y1 | y','x2','y2','mass','unit'},{'logical',{'Point mass','Mass patch'},'numeric','numeric','numeric','numeric','numeric',{'kg','kg/m2'}},{32,95,55,55,55,55,60,55});
plBtns(fig,g,{'Add point mass','v3PlAddMass','addMass';'Add mass patch','v3PlAddMassPatch','addMassPatch';'Delete selected mass','v3PlDelMass','delMass'});
end
