function barSafe(ax,Y)
% Module: gui_helpers (public)  |  used by: <GUI>
% grouped bar chart that also works for a single group
n = size(Y,1);
if n == 1
    bar(ax,[1 2],[Y; nan(1,size(Y,2))]); xlim(ax,[0.4 1.6]);
else
    bar(ax,1:n,Y); xlim(ax,[0.4 n+0.6]);
end
end
