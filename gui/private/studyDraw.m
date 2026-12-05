function studyDraw(ax,r)
% STUDYDRAW  the plot of study result r on axes ax: sweep line, sensitivity tornado, basis-value fits, pooled data by environment,
% design-of-experiments effects or fitted surface (old GUI st* plots); an empty r leaves a hint.
% Module: gui (private)  |  used by: studyResults
cla(ax,'reset'); P = [];
if ~isempty(r), P = r.plot; end
if isempty(r)
    title(ax,'Run a study (Analysis > Studies) to see its plot and table');
elseif strcmp(r.kind,'Parameter sweep')
    plot(ax,P.x,P.y,'o-','LineWidth',1.4); xlabel(ax,P.xl); ylabel(ax,P.yl); title(ax,[P.yl ' vs ' P.xl]);
elseif strcmp(r.kind,'Sensitivity (one at a time)')
    barh(ax,P.v); ax.YTick = 1:numel(P.v); ax.YTickLabel = P.lab; ax.YDir = 'reverse';
    xlabel(ax,'d ln(result) / d ln(input)'); title(ax,sprintf('Sensitivity of %s (each input +-%g %%)',P.oName,P.delta));
elseif strcmp(r.kind,'Basis values from test data')
    studyDrawBasis(ax,P.B,P.x);
elseif strcmp(r.kind,'Basis values (batches, environments)')
    scatter(ax,P.iE + 0.15*(P.b - mean(P.b)),P.x,24,P.b,'filled'); ax.XTick = 1:numel(P.envs); ax.XTickLabel = P.envs; ylabel(ax,'value');
    title(ax,sprintf('Structured data, %d environments: %d pooled (pooled CV %.2f %%)',numel(P.envs),P.nPool,P.cv));
else
    studyDrawDoe(ax,P);
end
grid(ax,'on'); box(ax,'on'); ax.Tag = 'v3SdAx';                       % plot / barh reset the axes, tag included
end
