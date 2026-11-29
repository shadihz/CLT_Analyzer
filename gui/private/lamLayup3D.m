function lamLayup3D(ax,L,sel)
% LAMLAYUP3D  exploded view of the layers with fibre lines and the axis-1 arrow; sel = highlighted layer (0 = all).
% Module: gui (private)  |  used by: lamLayupViews
cla(ax); hold(ax,'on'); deg = char(176);
n = numel(L.t); gap = min(0.25,2/n);
for q = 1:n
    zk = (q-1)*gap; c = angColor(L.th(q)); isSel = (sel == 0) || (sel == q);
    if isSel, fa = 0.55; ec = [.15 .15 .15]; else, fa = 0.06; ec = [.7 .7 .7]; c = [.8 .8 .8]; end
    patch(ax,'XData',[-.5 .5 .5 -.5],'YData',[-.5 -.5 .5 .5],'ZData',zk*ones(1,4),'FaceColor',c,'FaceAlpha',fa,'EdgeColor',ec,'LineWidth',1+(sel==q));
    if ~isSel, continue; end
    XY = fibreLines(L.th(q),0.1);
    if ~isempty(XY), plot3(ax,XY(:,1),XY(:,2),(zk+0.004)*ones(size(XY,1),1),'Color',0.45*c,'LineWidth',1.1); end
    quiver3(ax,0,0,zk+0.006,0.38*cosd(L.th(q)),0.38*sind(L.th(q)),0,0,'Color','k','LineWidth',2,'MaxHeadSize',0.6);
    text(ax,0.62,-0.5,zk,sprintf('L%d  %g%s',q,L.th(q),deg),'FontSize',9);
end
quiver3(ax,-.8,-.8,0,.35,0,0,0,'r','LineWidth',2,'MaxHeadSize',.6);
quiver3(ax,-.8,-.8,0,0,.35,0,0,'Color',[0 .5 0],'LineWidth',2,'MaxHeadSize',.6);
text(ax,-.42,-.8,0,'x','Color','r','FontWeight','bold'); text(ax,-.8,-.42,0,'y','Color',[0 .5 0],'FontWeight','bold');
ax.DataAspectRatio = [1 1 1]; ax.XLim = [-.95 .95]; ax.YLim = [-.95 .95]; ax.ZLim = [-0.1 (n-1)*gap+0.15];
ax.ZTick = (0:n-1)*gap; ax.ZTickLabel = arrayfun(@(q) sprintf('L%d',q),1:n,'UniformOutput',false);
xlabel(ax,'x'); ylabel(ax,'y'); zlabel(ax,'layer (exploded, not to scale)');
title(ax,'Exploded view - fibre direction of each layer (arrow = axis 1)');
grid(ax,'on'); box(ax,'on'); view(ax,-35,28); hold(ax,'off');
end
