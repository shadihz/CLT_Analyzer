function loDraw(ax,P)
% LODRAW  the best design as a ply stack (0 red, 45 green, -45 blue, 90 dark blue, other angles grey) with the critical ply of the
% chosen criterion outlined in red (old GUI drawLayup).
% Module: gui (private)  |  used by: loResults
c = containers.Map({0,45,-45,90},{[0.85 0.2 0.2],[0.2 0.65 0.2],[0.25 0.6 0.9],[0.3 0.3 0.85]}); hold(ax,'on');
for k = 1:numel(P.full)
    cc = [0.6 0.6 0.6]; if isKey(c,P.full(k)), cc = c(P.full(k)); end
    patch(ax,[0 1 1 0],[k-1 k-1 k k],cc,'EdgeColor','w'); text(ax,0.5,k - 0.5,sprintf('%g',P.full(k)),'HorizontalAlignment','center','Color','w','FontSize',8);
end
if isfinite(P.crit), patch(ax,[0 1 1 0],[P.crit-1 P.crit-1 P.crit P.crit],'r','FaceColor','none','EdgeColor',[1 0 0],'LineWidth',2.5); end
hold(ax,'off'); ax.XTick = []; ylabel(ax,'ply (bottom = 1)'); axis(ax,[0 1 0 numel(P.full)]); title(ax,P.title);
end
