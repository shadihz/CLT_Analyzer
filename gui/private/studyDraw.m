function studyDraw(ax,r)
% STUDYDRAW  the plot of study result r on axes ax: sweep line, sensitivity tornado, basis-value fits, pooled data by environment,
% probability-of-failure curve (Monte Carlo), importance bars (FORM / SORM), design-of-experiments effects or fitted surface (old
% GUI st* plots); an empty r leaves a hint.
% Module: gui (private)  |  used by: studyResults
cla(ax,'reset'); k = ''; if ~isempty(r), k = r.kind; P = r.plot; end
switch k
    case '', title(ax,'Run a study (Analysis > Studies) to see its plot and table');
    case 'Parameter sweep', plot(ax,P.x,P.y,'o-','LineWidth',1.4); xlabel(ax,P.xl); ylabel(ax,P.yl); title(ax,[P.yl ' vs ' P.xl]);
    case 'Sensitivity (one at a time)'
        studyBars(ax,P.v,P.lab); xlabel(ax,'d ln(result) / d ln(input)'); title(ax,sprintf('Sensitivity of %s (each input +-%g %%)',P.oName,P.delta));
    case {'Reliability (FORM / SORM)','Reliability (plate)'}
        studyBars(ax,P.a2,P.names); xlabel(ax,'importance factor alpha^2'); title(ax,P.title);
    case {'Monte Carlo','Monte Carlo (plate)'}, studyDrawMc(ax,P);
    case 'Basis values from test data', studyDrawBasis(ax,P.B,P.x);
    case 'Basis values (batches, environments)'
        scatter(ax,P.iE + 0.15*(P.b - mean(P.b)),P.x,24,P.b,'filled'); ax.XTick = 1:numel(P.envs); ax.XTickLabel = P.envs; ylabel(ax,'value');
        title(ax,sprintf('Structured data, %d environments: %d pooled (pooled CV %.2f %%)',numel(P.envs),P.nPool,P.cv));
    otherwise, studyDrawDoe(ax,P);
end
grid(ax,'on'); box(ax,'on'); ax.Tag = 'v3SdAx';                       % plot / barh reset the axes, tag included
end
