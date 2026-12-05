function studyDrawDoe(ax,P)
% STUDYDRAWDOE  design of experiments: 2-level factorial = effects and interactions as bars; the other designs = the fitted result over
% the two strongest factors (others at the centre) with the runs (old GUI stDoe plot).
% Module: gui (private)  |  used by: studyDraw
Sf = P.fit; k = numel(P.fac);
if isnan(Sf.R2)
    text(ax,0.5,0.5,sprintf('%s does not change with these factors',P.oName),'Units','normalized','HorizontalAlignment','center');
elseif strcmp(P.tp,'full2')
    [~,a] = sort(abs(Sf.effects),'descend'); barh(ax,Sf.effects(a)); ax.YTick = 1:numel(a); ax.YTickLabel = Sf.terms(1 + a); ax.YDir = 'reverse';
    xlabel(ax,sprintf('effect on %s (mean at high - mean at low)',P.oName)); title(ax,'Effects and interactions (A, B, ... = rows of the table)');
else
    [~,a] = sort(abs(Sf.b(2:k + 1)),'descend'); [g1,g2] = meshgrid(linspace(-1,1,41)); X = zeros(numel(g1),k);
    X(:,a(1)) = g1(:); X(:,a(2)) = g2(:); Z = reshape(Sf.predict(X),size(g1));
    xv = @(j,g) P.fac(j).lo*(1 - g)/2 + P.fac(j).hi*(1 + g)/2;
    contourf(ax,xv(a(1),g1),xv(a(2),g2),Z,10,'ShowText','on'); hold(ax,'on');
    plot(ax,P.Rd.x(:,a(1)),P.Rd.x(:,a(2)),'ko','MarkerFaceColor','w'); hold(ax,'off');
    xlabel(ax,P.Rd.names{a(1)}); ylabel(ax,P.Rd.names{a(2)}); title(ax,sprintf('Fitted %s over the two strongest factors (others at the centre)',P.oName));
end
end
