function plPrevOverlay(ax,p,sel)
% PLPREVOVERLAY  outline, cutouts, distributed loads, supports (selected rows sel highlighted) and point loads of the plate inputs p
% on axes ax, with equal axes around the plate (the preview and the 2-D field map; old GUI refreshPlatePlots).
% Module: gui (private)  |  used by: platePreview, plvMap
A = p.a; B = p.b; hold(ax,'on');
if p.tri(1), C = reshape(cell2mat(p.outline),[],2); plot(ax,C([1:end 1:min(1,end)],1),C([1:end 1:min(1,end)],2),'k-','LineWidth',1.5);
elseif p.quad(1), C = plateCorners(p); plot(ax,C([1:4 1],1),C([1:4 1],2),'k-','LineWidth',1.5);
else, plot(ax,[0 A A 0 0],[0 0 B B 0],'k-','LineWidth',1.5);
end
plPrevCuts(ax,p); plPrevDist(ax,p); plPrevCons(ax,p,sel);
for r = 1:size(p.pointLoads,1)
    plot(ax,p.pointLoads{r,1},p.pointLoads{r,2},'rp','MarkerSize',12,'MarkerFaceColor','y');
    text(ax,p.pointLoads{r,1},p.pointLoads{r,2},sprintf('  Fz=%g',p.pointLoads{r,5}),'FontSize',8,'Color',[.7 0 0]);
end
axis(ax,'equal'); xlim(ax,[-0.08*A 1.08*A]); ylim(ax,[-0.1*B 1.1*B]); box(ax,'on'); xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); hold(ax,'off');
set(ax.Children,'HitTest','off');                                % clicks reach the axes (plateClickCb, plvClick)
end
