function lamEnvironment(fig)
% LAMENVIRONMENT  Results > Laminate > Environment effects: hot/wet retention, uniaxial strength vs T, the selectable bottom-left
% plot (lamHyg3) and the envelope dry against the current environment.
% Module: gui (private)  |  used by: resultsView
m = getappdata(fig,'model'); r = m.res; tg = @(t) findall(fig,'Tag',t);
H = r.H; M = r.M; L = r.L; F = r.F; Ms = unique([0 0.5 1 1.5 H.Mc]); cn = critNames();
Tmax = lamRetention(tg('v3Hyg1'),H,M,L,Ms);
lamStrengthT(tg('v3Hyg2'),H,M,L,F,Ms,Tmax,cn{F.crit});
lamHyg3(fig);
ax = tg('v3Hyg4'); cla(ax); hold(ax,'on');
Hr = H; Hr.on = false; Hr.degrade = false; [X0,Y0] = failEnvelope(M,L,Hr,F,F.crit);
plot(ax,X0,Y0,'k-','LineWidth',1.8,'DisplayName','Reference: dry, no thermal effects');
if H.on, [X1,Y1] = failEnvelope(M,L,H,F,F.crit); plot(ax,X1,Y1,'r-','LineWidth',1.8,'DisplayName','Current environment'); end
lamApplied(ax,r.R); styleLegend(ax,2);
xlabel(ax,'Nx [N/mm]'); ylabel(ax,'Ny [N/mm]'); title(ax,sprintf('Reference vs environment (%s)',cn{F.crit})); hold(ax,'off');
end
