function plateShapeBlocks(fig,g)
% PLATESHAPEBLOCKS  the outline blocks of tab Shape & mesh (rows 6-11 of g): exact hole / notch mesh, four-sided plate, free
% outline with its vertex table.
% Module: gui (private)  |  used by: plateTabShape
L = [0 Inf];
uilabel(g,'Text','Exact mesh around one circular hole or one V-notch','FontWeight','bold');
b = uigridlayout(g,[4 4]); b.RowHeight = repmat({'fit'},1,4); b.ColumnWidth = {'fit','1x','fit','1x'}; b.Padding = [0 0 0 0];
h = plCtl(fig,b,'Exact mesh (one hole or one V-notch, no other cutout)','v3PlMap','box'); h.Layout.Column = [1 4];
plCtl(fig,b,'element order','v3PlOrder','drop',{{'4-node (MITC4)','9-node (MITC9)'},[4 9]});
plCtl(fig,b,'elements per x-side','v3PlMn1','num',[4 200]); plCtl(fig,b,'elements per y-side','v3PlMn2','num',[4 200]);
plCtl(fig,b,'radial layers','v3PlMnr','num',[2 100]); plCtl(fig,b,'radial grading','v3PlMgr','num',[0 10]);
uilabel(g,'Text','Four-sided plate (corner 1 = origin, corners counter-clockwise)','FontWeight','bold');
b = uigridlayout(g,[4 4]); b.RowHeight = repmat({'fit'},1,4); b.ColumnWidth = {'fit','1x','fit','1x'}; b.Padding = [0 0 0 0];
h = plCtl(fig,b,'Four-sided plate (uses nx, ny above, uniform)','v3PlQuad','box'); h.Layout.Column = [1 4];
plCtl(fig,b,'corner 2 x [mm]','v3PlQ2x','num',L); plCtl(fig,b,'corner 2 y [mm]','v3PlQ2y','num',L);
plCtl(fig,b,'corner 3 x [mm]','v3PlQ3x','num',L); plCtl(fig,b,'corner 3 y [mm]','v3PlQ3y','num',L);
plCtl(fig,b,'corner 4 x [mm]','v3PlQ4x','num',L); plCtl(fig,b,'corner 4 y [mm]','v3PlQ4y','num',L);
uilabel(g,'Text','Free outline (any polygon, holes from the cutout table; triangle mesh)','FontWeight','bold');
b = uigridlayout(g,[2 4]); b.RowHeight = {'fit','fit'}; b.ColumnWidth = {'fit','1x','fit','1x'}; b.Padding = [0 0 0 0];
h = plCtl(fig,b,'Free outline: vertices below (straight edges)','v3PlTri','box'); h.Layout.Column = [1 4];
plCtl(fig,b,'element size h [mm]','v3PlTriH','num',[0.01 Inf]); plCtl(fig,b,'element','v3PlTriEl','drop',{{'MITC3+ (bubble, recommended)','MITC3'},[1 0]});
v = uigridlayout(g,[1 2]); v.ColumnWidth = {'1x',140}; v.Padding = [0 0 0 0];
plTable(fig,v,'v3PlOutline',{'x [mm]','y [mm]'},{'numeric','numeric'},{'auto','auto'});
w = uigridlayout(v,[2 1]); w.RowHeight = {'fit','fit'}; w.Padding = [0 0 0 0];
uibutton(w,'Text','Add vertex','Tag','v3PlAddVertex','ButtonPushedFcn',guarded(fig,@() plateAction(fig,'addVertex')));
uibutton(w,'Text','Delete last vertex','Tag','v3PlDelVertex','ButtonPushedFcn',guarded(fig,@() plateAction(fig,'delVertex')));
end
