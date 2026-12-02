function s = plvReset(fig,ax,s)
% PLVRESET  the 3-D axes cleared for a redraw; "keep mine" first remembers the view on screen (a rotation by hand survives).
% Module: gui (private)  |  used by: plv3D
if s.preset == 5 && isempty(plvAnimState(fig).ax), s.keep = ax.View; setappdata(fig,'plView',s); end
cla(ax); colorbar(ax,'off'); legend(ax,'off');
ax.XLimMode = 'auto'; ax.YLimMode = 'auto'; ax.ZLimMode = 'auto'; daspect(ax,'auto');
ax.XTickMode = 'auto'; ax.YTickMode = 'auto'; ax.ZTickMode = 'auto';
end
