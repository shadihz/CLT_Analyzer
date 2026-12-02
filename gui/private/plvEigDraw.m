function plvEigDraw(ax,Eg,k,sc,flat)
% PLVEIGDRAW  shape of eigen mode k times sc: filled contours (flat) or a surface on the grid, a patch on a general mesh (old GUI
% eigDraw).
% Module: gui (private)  |  used by: plvMap, plvMode
if ~isempty(Eg.F)
    W = sc*Eg.W(:,k); V = [Eg.X(:) Eg.Y(:) W]; ea = 0.3; if flat, V = V(:,1:2); ea = 0; end
    patch(ax,'Faces',Eg.F,'Vertices',V,'FaceVertexCData',W,'FaceColor','interp','EdgeColor',[.5 .5 .5],'EdgeAlpha',ea);
elseif flat
    contourf(ax,Eg.X,Eg.Y,Eg.W(:,:,k),20,'LineStyle','none');
else
    W = sc*Eg.W(:,:,k); surf(ax,Eg.X,Eg.Y,W,W,'EdgeColor',[.5 .5 .5],'EdgeAlpha',0.3);
end
end
