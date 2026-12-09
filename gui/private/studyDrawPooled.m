function studyDrawPooled(ax,P)
% STUDYDRAWPOOLED  structured test data by environment, coloured by batch, and how many environments were pooled (old GUI stPooled plot).
% Module: gui (private)  |  used by: studyDraw
scatter(ax,P.iE + 0.15*(P.b - mean(P.b)),P.x,24,P.b,'filled'); ax.XTick = 1:numel(P.envs); ax.XTickLabel = P.envs; ylabel(ax,'value');
title(ax,sprintf('Structured data, %d environments: %d pooled (pooled CV %.2f %%)',numel(P.envs),P.nPool,P.cv));
end
