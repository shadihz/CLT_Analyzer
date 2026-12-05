function studyDrawBasis(ax,B,x)
% STUDYDRAWBASIS  test data x as an empirical distribution with the fitted normal, lognormal and Weibull curves and the B-basis
% value (basisValues result B; old GUI stBasis plot).
% Module: gui (private)  |  used by: studyDraw
xs = sort(x(:)); n = numel(xs);
plot(ax,xs,((1:n)' - 0.5)/n,'ko','DisplayName','test data'); hold(ax,'on');
rg = xs(end) - xs(1); xx = linspace(xs(1) - 0.2*rg - eps,xs(end) + 0.2*rg + eps,300); xp = xx(xx > 0);
plot(ax,xx,0.5*erfc(-(xx - B.mean)/B.sd/sqrt(2)),'-','LineWidth',1.4,'DisplayName',sprintf('normal (OSL %.3g)',B.normal.osl));
if isfinite(B.lognormal.mu), plot(ax,xp,0.5*erfc(-(log(xp) - B.lognormal.mu)/B.lognormal.sigma/sqrt(2)),'--','LineWidth',1.4,'DisplayName',sprintf('lognormal (OSL %.3g)',B.lognormal.osl)); end
if isfinite(B.weibull.scale), plot(ax,xp,1 - exp(-(xp/B.weibull.scale).^B.weibull.shape),'-.','LineWidth',1.4,'DisplayName',sprintf('Weibull (OSL %.3g)',B.weibull.osl)); end
if isfinite(B.B), xline(ax,B.B,'r:',sprintf('B-basis (%s)',B.chosen),'HandleVisibility','off'); end
hold(ax,'off'); legend(ax,'Location','southeast'); xlabel(ax,'test value'); ylabel(ax,'cumulative probability');
title(ax,sprintf('Basis values, CMH-17 single sample (n = %d): %s, B = %.4g, A = %.4g',n,B.chosen,B.B,B.A));
end
