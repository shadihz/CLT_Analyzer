function plvHeight(fig,ax,m,pr,s)
% PLVHEIGHT  height map: z = the shown field (a displacement scaled by the animation frame); a field that picks a ply per element is
% drawn as separate flat faces at their element values (never averaged across plies, H1) (old GUI heightMapZ + drawDeformed).
% Module: gui (private)  |  used by: plv3D
Res = pr.Res; f = ternary(s.field == 22,1,s.field); a = plvAnimState(fig); [Z,elem,note] = plvValues(pr,f,s,true);
lim = plvLimits(f,Z,pr,m.res.L,s.cs); act = plateClipMask(Res,plvCut(m,s)); nd = Res.nodes(act,:);
if f <= 5, Z = a.f*Z; if ~isempty(a.res), c = {'w','u','v','bx','by'}; Z = reshape(a.res.(c{f}),[],1); end, end
if elem
    ze = Z(act); k = size(nd,2); F = reshape(1:numel(nd),[],k); X = Res.X(:); Y = Res.Y(:);
    patch(ax,'Faces',F,'Vertices',[X(nd(:)) Y(nd(:)) repmat(ze,k,1)],'FaceVertexCData',ze,'FaceColor','flat','EdgeColor',[.5 .5 .5],'EdgeAlpha',0.3);
else
    patch(ax,'Faces',nd,'Vertices',[Res.X(:) Res.Y(:) Z(:)],'FaceVertexCData',Z(:),'FaceColor','interp','EdgeColor',[.5 .5 .5],'EdgeAlpha',0.3);
end
colormap(ax,plvColormap(f,256)); clim(ax,lim); zlim(ax,lim); colorbar(ax);
info = plateFieldInfo(f); xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); zlabel(ax,sprintf('%s [%s]',info.name,info.unit),'Interpreter','none');
title(ax,[plvTitle(f,s) note],'Interpreter','none');
end
