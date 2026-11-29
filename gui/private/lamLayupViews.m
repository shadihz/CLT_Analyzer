function lamLayupViews(fig)
% LAMLAYUPVIEWS  Results > Laminate > Layup & fibre directions: exploded 3-D view, side view and top view (highlighted layer).
% Module: gui (private)  |  used by: resultsView, resultsPages (highlight choice)
m = getappdata(fig,'model'); r = m.res; if isempty(r.R), return; end
sel = get(findall(fig,'Tag','v3LaySel'),'Value');
lamLayup3D(findall(fig,'Tag','v3Lay3D'),r.L,sel);
lamStack(findall(fig,'Tag','v3LayStack'),r.R,r.L);
lamTopView(findall(fig,'Tag','v3LayTop'),r.L,r.M,sel);
end
