function platePreview(fig)
% PLATEPREVIEW  the model preview of Analysis > Plate: mesh lines, outline, cutouts, distributed loads, supports (selected rows
% highlighted), point loads (old GUI refreshPlatePlots before a solve: ppPreview, ppCutouts, ppDistLoads, ppConstraints).
% Module: gui (private)  |  used by: plateView
ax = findall(fig,'Tag','v3PlPreview'); p = getappdata(fig,'model').plate; A = p.a; B = p.b;
cla(ax); hold(ax,'on');
plPrevMesh(ax,p);
if p.tri(1), C = reshape(cell2mat(p.outline),[],2); plot(ax,C([1:end 1:min(1,end)],1),C([1:end 1:min(1,end)],2),'k-','LineWidth',1.5);
elseif p.quad(1), C = plateCorners(p); plot(ax,C([1:4 1],1),C([1:4 1],2),'k-','LineWidth',1.5);
else, plot(ax,[0 A A 0 0],[0 0 B B 0],'k-','LineWidth',1.5);
end
plPrevCuts(ax,p); plPrevDist(ax,p); plPrevCons(ax,p,plateSel(fig,'v3PlCons'));
for r = 1:size(p.pointLoads,1)
    plot(ax,p.pointLoads{r,1},p.pointLoads{r,2},'rp','MarkerSize',12,'MarkerFaceColor','y');
    text(ax,p.pointLoads{r,1},p.pointLoads{r,2},sprintf('  Fz=%g',p.pointLoads{r,5}),'FontSize',8,'Color',[.7 0 0]);
end
axis(ax,'equal'); xlim(ax,[-0.08*A 1.08*A]); ylim(ax,[-0.1*B 1.1*B]); box(ax,'on'); xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]');
title(ax,sprintf('Model: constraints and loads  (uniform pressure %g MPa)',p.p)); hold(ax,'off');
end
