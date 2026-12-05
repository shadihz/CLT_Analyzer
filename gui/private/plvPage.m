function plvPage(fig,pg)
% PLVPAGE  the controls of Results > Plate: field maps (plan W2b S4b): field, ply, surface, colour scale, mode; 3-D view, scale, bands,
% min/max, view preset; layers colouring, depth, thickness factor, cut; the 2-D map and the 3-D view; path, query; animation.
% Module: gui (private)  |  used by: resultsPages
g = uigridlayout(pg,[6 1]); g.RowHeight = {'fit','fit','fit','1x','fit','fit'}; g.Padding = [0 0 0 0]; g.RowSpacing = 4;
r = plvRow(g,5); plvCtl(fig,r,'v3PlField',plvFieldNames(),1:30); plvCtl(fig,r,'v3PlPly',{'Critical ply (per element)'},0);
plvCtl(fig,r,'v3PlSurf',{'Bottom surface','Top surface'},[1 2]); plvCtl(fig,r,'v3PlCS',{'Colours: consistent','Colours: full range','Colours: symmetric about 0'},1:3);
plvCtl(fig,r,'v3PlEig',{'(run Natural frequencies or Buckling first)'},1);
r = plvRow(g,5); plvCtl(fig,r,'v3PlView3',{'True deformed shape (z vertical)','Height map (z = field)','Real thickness (layers)'},1:3);
plvNum(fig,r,'v3PlScale3','scale (0 = auto)',[0 Inf]); plvCtl(fig,r,'v3PlBands','Bands',[]); plvCtl(fig,r,'v3PlMark','Min/max',[]);
plvCtl(fig,r,'v3PlView3p',{'View: iso','View: top','View: front (x-z)','View: side (y-z)','View: keep mine','View: from below'},1:6);
r = plvRow(g,5); plvCtl(fig,r,'v3PlSolidCol',{'Layers: ply','Layers: fibre angle','Layers: field (top at z)'},1:3);
plvNum(fig,r,'v3PlSolidZ','z [mm] (empty = top)',[-Inf Inf]); plvNum(fig,r,'v3PlExag','thick x (0 = auto)',[0 Inf]);
plvCtl(fig,r,'v3PlCut',{'No cut','Cut: keep x <=','Cut: keep y <='},1:3); plvNum(fig,r,'v3PlCutAt','cut at [mm]',[-Inf Inf]);
a = uigridlayout(g,[1 2]); a.Padding = [0 0 0 0]; newAxes(a,'v3PlAx3',1,2);
ax = newAxes(a,'v3PlFieldMap',1,1); ax.ButtonDownFcn = @(~,e) guardRun(fig,@plvClick,{fig,e}); try, disableDefaultInteractivity(ax); catch, end %#ok<NOCOMMA>
plvTools(fig,g);
end
