function plvMapField(ax,m,pr,s)
% PLVMAPFIELD  the result field of the 2-D map: filled contours of a grid displacement, otherwise patches with element values or
% smoothed nodal values (plvValues), colour limits, title (old GUI ppResult, ppTitle).
% Module: gui (private)  |  used by: plvMap
f = ternary(s.field == 22,1,s.field); Res = pr.Res; gen = isfield(Res,'quad') && Res.quad;
[v,elem,note] = plvValues(pr,f,s,gen); lim = plvLimits(f,v,pr,m.res.L,s.cs);
if f <= 5 && ~gen, contourf(ax,Res.X,Res.Y,reshape(v,size(Res.X)),linspace(lim(1),lim(2),21),'LineStyle','none');
else, patch(ax,'Faces',Res.nodes,'Vertices',[Res.X(:) Res.Y(:)],'FaceVertexCData',v,'FaceColor',ternary(elem,'flat','interp'),'EdgeColor','none');
end
colormap(ax,plvColormap(f,256)); clim(ax,lim); colorbar(ax);
title(ax,[plvTitle(f,s) note],'Interpreter','none');
end
