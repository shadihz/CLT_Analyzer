function Tmax = lamRetention(ax,H,M,L,Ms)
% LAMRETENTION  matrix-property retention against T for the moisture levels Ms (Chamis, most critical material of the layup);
% Tmax = upper end of the temperature sweeps (Tg - 10 C, 150 C without a degradable material).
% Module: gui (private)  |  used by: lamEnvironment
cla(ax); hold(ax,'on'); cols = lines(numel(Ms));
used = unique(L.mat); okm = used(M.Tg0(used) > H.Tref); Tmax = 150;
if isempty(okm)
    text(ax,0.5,0.5,'No material in the layup has Tg0 > 23 C - degradation model not applicable','Units','normalized','HorizontalAlignment','center');
    ax.XTick = []; ax.YTick = []; title(ax,'Matrix-dominated property retention'); hold(ax,'off'); return
end
ax.XTickMode = 'auto'; ax.YTickMode = 'auto';
[Tgc,ic] = min(M.Tg0(okm)); Tmax = Tgc - 10; Tv = linspace(-50,Tgc+20,120);
for q = 1:numel(Ms)
    f = arrayfun(@(T) retention(T,Ms(q),Tgc,H.Tref),Tv);
    plot(ax,Tv,f,'Color',cols(q,:),'LineWidth',1.8,'DisplayName',sprintf('M = %g %%',Ms(q)));
end
if H.on, xl = xline(ax,H.T,'k:','current T'); xl.HandleVisibility = 'off'; end
grid(ax,'on'); box(ax,'on'); styleLegend(ax,4);
xlabel(ax,sprintf('Temperature [C]   (%s, Tg0 = %g C)',M.name{okm(ic)},Tgc),'Interpreter','none');
ylabel(ax,'Retention of E2, G12, G13, G23, Yt, Yc, S [-]'); title(ax,'Hot/wet retention (Chamis)'); ylim(ax,[0 1.05]);
hold(ax,'off');
end
