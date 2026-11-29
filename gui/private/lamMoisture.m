function lamMoisture(ax,H,v)
% LAMMOISTURE  moisture profile (v = 4) or uptake curve (v = 5) of the diffusion analysis.
% Module: gui (private)  |  used by: lamHyg3
P = []; if H.on && isfield(H,'Mprof'), P = H.Mprof; end
ttl = ternary(v == 4,'Moisture profile through the thickness','Moisture uptake of the laminate');
if isempty(P)
    text(ax,0.5,0.5,'Set moisture to diffusion (loads & environment)','Units','normalized','HorizontalAlignment','center');
    ax.XTick = []; ax.YTick = []; title(ax,ttl); box(ax,'on'); hold(ax,'off'); return
end
ax.XTickMode = 'auto'; ax.YTickMode = 'auto'; ax.XLimMode = 'auto'; ax.YLimMode = 'auto'; legend(ax,'off');
if v == 4                                              % one line per ply: the moisture jumps where the plies' Mm differ
    for k = unique(P.ply)', in = P.ply == k; plot(ax,P.M(in,end),P.z(in),'-','LineWidth',1.6,'Color',[0 0.45 0.74]); end
    xlabel(ax,'Moisture [% mass]'); ylabel(ax,'z [mm]  (bottom to top)'); title(ax,sprintf('%s after %.1f days',ttl,P.t(end)/86400));
else
    plot(ax,P.tAll/86400,P.MbarAll,'-','LineWidth',1.6,'Color',[0 0.45 0.74]);
    yline(ax,P.Msat,'k--','saturated','LabelHorizontalAlignment','left'); xline(ax,P.t(end)/86400,'k:','exposure');
    xlim(ax,[0 1.08*P.t(end)/86400]); ylim(ax,[0 1.12*max([P.Msat P.MbarAll])]);
    xlabel(ax,'Time [days]'); ylabel(ax,'Laminate moisture [% mass]'); title(ax,ttl);
end
grid(ax,'on'); box(ax,'on'); hold(ax,'off');
end
