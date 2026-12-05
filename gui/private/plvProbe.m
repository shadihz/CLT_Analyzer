function plvProbe(fig,xy)
% PLVPROBE  the shown field at the clicked point xy on the status line (the old GUI's probe text: interpolated nodal, smoothed or
% element value; the H1 rule applies) and a + marker on the 2-D map (old GUI probeAt). Nothing before a static solve or on a mode.
% Module: gui (private)  |  used by: plvClick
m = getappdata(fig,'model'); pr = m.res.plate; s = plvState(fig); f = s.field;
if isempty(pr) || isempty(pr.Res) || isempty(pr.Rec) || f == 22, return; end
[o,elem] = plvSample(pr,s,xy); info = plateFieldInfo(f);
how = ternary(~elem && f > 5,'smoothed value: patch recovery of the element values, interpolated','interpolated nodal value');
if elem, how = sprintf('value of element %d (centroid value)',o.elem); end
t = sprintf('Probe at (%.4g, %.4g): %s = %.5g %s  [%s]',xy,info.name,o.v,info.unit,how);
if isnan(o.v), t = sprintf('Probe at (%.4g, %.4g): no value (cutout, outside, or not defined there).',xy); end
setStatus(fig,t,'info');
ax = findall(fig,'Tag','v3PlFieldMap'); delete(findall(ax,'Tag','plvProbe'));
hold(ax,'on'); plot(ax,xy(1),xy(2),'k+','MarkerSize',12,'LineWidth',1.5,'Tag','plvProbe','HitTest','off'); hold(ax,'off');
end
