function lamResidual(ax,R,H,n)
% LAMRESIDUAL  residual hygrothermal stress per ply (mean of bottom and top), or a hint when the environment is off.
% Module: gui (private)  |  used by: lamHyg3
if H.on
    sm = zeros(n,3);
    for k = 1:n, sm(k,:) = mean(R.sigMh(2*k-1:2*k,:),1); end
    ax.XTickMode = 'auto'; ax.YTickMode = 'auto';
    barSafe(ax,sm); ax.XTick = 1:n; legend(ax,{'sigma_1','sigma_2','tau_12'}); styleLegend(ax,3);
    xlabel(ax,'Layer'); ylabel(ax,'Stress [MPa]'); grid(ax,'on');
else
    text(ax,0.5,0.5,'Switch on thermal / moisture strains (loads & environment)','Units','normalized','HorizontalAlignment','center');
    ax.XTick = []; ax.YTick = [];
end
title(ax,'Residual hygrothermal stress per ply'); box(ax,'on'); hold(ax,'off');
end
