function lamFreeEdge(fig)
% LAMFREEEDGE  Results > Laminate > Free edge: quasi-3-D strip under the applied Nx and the environment (freeEdge), the edge
% delamination onset with the interface chosen from those stresses (freeEdgeDelam, roadmap X55); stored in m.res.fe.
% The interface list starts at the chosen interface.
% Module: gui (private)  |  used by: resultsShow, resultsView
m = getappdata(fig,'model'); r = m.res; n = numel(r.L.t); dd = findall(fig,'Tag','v3FeIf'); tx = findall(fig,'Tag','v3FeTxt');
if n < 2, tx.Value = {'One ply: no interfaces, no free-edge stresses.'}; return; end
o = struct('b',m.fe.b*r.R.h);
F = freeEdge(r.M,r.L,r.R.loads(1),r.H,o); Ft = []; if r.H.on, Ft = freeEdge(r.M,r.L,0,r.H,o); end
O = freeEdgeDelam(r.M,r.L,F,Ft);
dd.ItemsData = []; dd.Items = arrayfun(@(k) sprintf('%d: plies %d/%d, z = %.3g mm',k,k,k + 1,r.R.z(k + 1)),1:n - 1,'UniformOutput',false);
dd.ItemsData = 1:n - 1; dd.Value = ternary(isempty(O.ifc),round(n/2),O.ifc(1));
m.res.fe = struct('F',F,'Ft',Ft,'O',O); setappdata(fig,'model',m); tx.UserData = O;
lamFreeEdgeDraw(fig);
end
