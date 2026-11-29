function layupView(fig)
% LAYUPVIEW  step 1 from the model: layup table, material cards, and (when the results are current) laminate properties,
% classification, stack preview and the summary box of the workflow column.
% Module: gui (private)  |  used by: refreshLaminate
m = getappdata(fig,'model'); tg = @(t) findall(fig,'Tag',t);
tL = tg('v3Layers'); tL.Data = m.layers; tL.ColumnFormat = {m.mats(:,1)','numeric','numeric'};
materialCards(tg('v3Cards'),m);
if getappdata(fig,'stale') || isempty(m.res.R), return; end
R = m.res.R; L = m.res.L;
v = {R.Ex/1e3,'%.4g GPa';R.Ey/1e3,'%.4g GPa';R.Gxy/1e3,'%.4g GPa';R.nuxy,'%.3f';R.h,'%.4g mm';R.Exf/1e3,'%.4g GPa'};
tags = {'v3Ex','v3Ey','v3Gxy','v3Nu','v3H','v3Exf'}; raw = [R.Ex R.Ey R.Gxy R.nuxy R.h R.Exf];
for k = 1:6, set(tg(tags{k}),'Text',sprintf(v{k,2},v{k,1}),'UserData',raw(k)); end
set(tg('v3Class'),'Text',R.cls.type);
lamStack(tg('v3Stack'),R,L);
set(tg('v3Summary'),'Text',sprintf('%d plies, h = %.3f mm\n%s\nEx %.4g GPa, Ey %.4g GPa\nGxy %.4g GPa, nu_xy %.3f',numel(L.t),R.h,R.cls.type,R.Ex/1e3,R.Ey/1e3,R.Gxy/1e3,R.nuxy));
end
