function lamStack(ax,R,L)
% LAMSTACK  stacking sequence (side view): one rectangle per layer coloured by its angle, mid-plane dashed.
% Module: gui (private)  |  used by: layupView, lamLayupViews
cla(ax); hold(ax,'on');
z = R.z; n = numel(L.t); fs = max(6,min(10,180/n));
for q = 1:n
    rectangle(ax,'Position',[0 z(q) 1 L.t(q)],'FaceColor',angColor(L.th(q)),'EdgeColor',[.2 .2 .2]);
    text(ax,0.5,z(q)+L.t(q)/2,sprintf('L%d: %g%s (m%d)',q,L.th(q),char(176),L.mat(q)),'HorizontalAlignment','center','FontSize',fs);
end
plot(ax,[0 1],[0 0],'k--'); text(ax,1.02,0,'mid-plane','FontSize',8);
ax.XLim = [0 1.3]; ax.YLim = [z(1)-0.05*R.h, z(end)+0.05*R.h]; ax.XTick = []; box(ax,'on');
ylabel(ax,'z [mm]'); title(ax,'Stacking sequence (side view)');
hold(ax,'off');
end
