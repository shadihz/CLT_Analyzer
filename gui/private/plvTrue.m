function plvTrue(fig,ax,m,pr,s)
% PLVTRUE  true deformed shape: nodes moved by scale x (u, v, w), colour = shown field (element colours for a field that picks a ply
% per element), undeformed outline dashed, min / max markers, section cut (old GUI drawTrueDeformed).
% Module: gui (private)  |  used by: plv3D
Res = pr.Res; f = ternary(s.field == 22,1,s.field); a = plvAnimState(fig); [Cn,elem,note] = plvValues(pr,f,s,true);
sc = plateDeformScale(Res,plvNum0(s.scale3))*a.f; Rd = Res; if ~isempty(a.res), Rd = a.res; end
V = [reshape(Rd.X + sc*Rd.u,[],1) reshape(Rd.Y + sc*Rd.v,[],1) reshape(sc*Rd.w,[],1)];
act = plateClipMask(Res,plvCut(m,s)); lim = plvLimits(f,Cn,pr,m.res.L,s.cs); C = Cn; if elem, C = Cn(act); end
h = patch(ax,'Faces',Res.nodes(act,:),'Vertices',V,'FaceVertexCData',C,'FaceColor',ternary(elem,'flat','interp'),'EdgeColor',[.5 .5 .5],'EdgeAlpha',0.25);
h.Annotation.LegendInformation.IconDisplayStyle = 'off'; hold(ax,'on');
Eb = plateBoundary(Res); xn = Res.X(:); yn = Res.Y(:); px = [xn(Eb(:,1)) xn(Eb(:,2)) NaN(size(Eb,1),1)]'; py = [yn(Eb(:,1)) yn(Eb(:,2)) NaN(size(Eb,1),1)]';
plot3(ax,px(:),py(:),zeros(numel(px),1),'k--','LineWidth',1,'DisplayName','undeformed outline');
if s.mark && ~elem, plvMarks(ax,Cn,V,Res.nodes(act,:)); end
hold(ax,'off'); colormap(ax,plvColormap(f,ternary(s.bands,12,256))); clim(ax,lim);
cb = colorbar(ax); info = plateFieldInfo(f); cb.Label.String = sprintf('%s [%s]',info.name,info.unit); cb.Label.Interpreter = 'none';
daspect(ax,[1 1 1]); xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); zlabel(ax,'z [mm]'); styleLegend(ax,3);
title(ax,sprintf('%s%s | deformed shape, displacements x %.4g',plvTitle(f,s),note,sc),'Interpreter','none');
end
