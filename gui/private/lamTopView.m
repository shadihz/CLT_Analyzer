function lamTopView(ax,L,M,sel)
% LAMTOPVIEW  top view: all fibre directions (sel = 0) or the material axes 1, 2 of layer sel.
% Module: gui (private)  |  used by: lamLayupViews
cla(ax); hold(ax,'on'); n = numel(L.t);
rectangle(ax,'Position',[-.5 -.5 1 1],'EdgeColor','k','LineWidth',1.5);
if sel == 0
    for q = 1:n
        c = 0.6*angColor(L.th(q));
        quiver(ax,0,0,0.45*cosd(L.th(q)),0.45*sind(L.th(q)),0,'Color',c,'LineWidth',2,'MaxHeadSize',.4);
        text(ax,0.5*cosd(L.th(q)),0.5*sind(L.th(q)),sprintf('L%d',q),'Color',c,'FontSize',8,'HorizontalAlignment','center');
    end
    title(ax,'All fibre directions (top view)');
else
    th = L.th(sel); XY = fibreLines(th,0.06);
    if ~isempty(XY), plot(ax,XY(:,1),XY(:,2),'Color',0.6*angColor(th),'LineWidth',1); end
    quiver(ax,0,0,.45*cosd(th),.45*sind(th),0,'r','LineWidth',2.5,'MaxHeadSize',.5);
    quiver(ax,0,0,-.3*sind(th),.3*cosd(th),0,'b','LineWidth',2.5,'MaxHeadSize',.5);
    text(ax,.47*cosd(th),.47*sind(th),'1 (fibre)','Color','r','FontWeight','bold'); text(ax,-.32*sind(th),.32*cosd(th),'2','Color','b','FontWeight','bold');
    title(ax,sprintf('Layer %d: %g%s   (%s, t = %g mm)',sel,th,char(176),M.name{L.mat(sel)},L.t(sel)));
end
quiver(ax,-.75,-.75,.3,0,0,'k','LineWidth',1.5,'MaxHeadSize',.6); quiver(ax,-.75,-.75,0,.3,0,'k','LineWidth',1.5,'MaxHeadSize',.6);
text(ax,-.42,-.75,'x','FontWeight','bold'); text(ax,-.75,-.42,'y','FontWeight','bold');
axis(ax,'equal'); ax.XLim = [-.85 .85]; ax.YLim = [-.85 .85]; ax.XTick = []; ax.YTick = []; box(ax,'on');
hold(ax,'off');
end
