function plvPath(fig)
% PLVPATH  the shown field along the path (x1, y1)-(x2, y2) in a window of its own (Name 'Field along path', UserData = the probe
% result); the same values as the map (old GUI plotAlongPath).
% Module: gui (private)  |  used by: plvTools
m = getappdata(fig,'model'); pr = m.res.plate; s = plvState(fig); f = s.field;
if isempty(pr) || isempty(pr.Rec) || f == 22, error('Path plot: solve the plate first (a static result field; mode shapes are not supported).'); end
p1 = s.path(1:2); p2 = s.path(3:4); if norm(p2 - p1) == 0, error('Path plot: the two path points are identical.'); end
Res = pr.Res; gen = isfield(Res,'quad') && Res.quad; [v,elem,note] = plvValues(pr,f,s,gen); kind = ternary(f <= 5 || ~elem,'node','elem');
if gen, o = plateProbeQ(Res,v,kind,p1,p2,201); else, o = plateProbe(Res,v,kind,p1,p2,201); end
info = plateFieldInfo(f); fh = figure('Name','Field along path','NumberTitle','off','Position',figPos(820,460)); ax = axes(fh);
plot(ax,o.s,o.v,'b-','LineWidth',1.5); grid(ax,'on'); ylabel(ax,sprintf('%s [%s]',info.name,info.unit));
xlabel(ax,sprintf('distance along the path from (%.4g, %.4g) to (%.4g, %.4g) [mm]',p1,p2));
title(ax,[plvTitle(f,s) note ternary(strcmp(kind,'elem'),'  (element values: staircase)','')],'Interpreter','none');
if all(isnan(o.v)), text(ax,0.5,0.5,'path outside the plate or inside a cutout','Units','normalized','HorizontalAlignment','center'); end
fh.UserData = o;
end
