function plvSolid(fig,ax,m,pr,s)
% PLVSOLID  real thickness: one layer per ply (plateSolid), walls on the free edges and on the cut, coloured by ply (core grey),
% fibre angle or field (plvSolidField). The drawn stack is centred on the mid-plane (review finding V3: with a thinner-drawn
% sandwich core the old drawing kept the bottom at the true depth) (old GUI drawSolid, solidThickness, solidPlyColour).
% Module: gui (private)  |  used by: plv3D
r = m.res; Res = pr.Res; n = numel(r.L.t); a = plvAnimState(fig); isCore = r.R.Me.Ez(r.L.mat(:)) > 0;
[td,cf,ex] = plvSolidT(r.L.t(:),isCore,plvNum0(s.exag),max(Res.a,Res.b));
sc =plateDeformScale(Res,plvNum0(s.scale3)); Rd = Res; if ~isempty(a.res), Rd = a.res; end
Sd = plateSolid(Rd,r.R,struct('scale',sc*a.f,'cut',plvCut(m,s),'zDraw',ex*([0; cumsum(td)] - sum(td)/2)));
if ~any(~Sd.wall), text(ax,0.5,0.5,'Nothing is left after the cut: move the cut position.','Units','normalized','HorizontalAlignment','center'); return; end
ttl = sprintf('thickness x %.3g, displ. x %.3g',ex,sc); if cf < 1, ttl = sprintf('%s, core drawn x %.2g',ttl,cf); end
if s.solidCol == 1
    patch(ax,'Faces',Sd.F,'Vertices',Sd.V,'FaceVertexCData',Sd.ply,'FaceColor','flat','EdgeColor',[.3 .3 .3],'EdgeAlpha',0.2);
    cm = lines(7); if n > 7, cm = turbo(n); else, cm = cm(1:n,:); end; cm(isCore,:) = 0.75;
    colormap(ax,cm); clim(ax,[0.5 n + 0.5]); cb = colorbar(ax); cb.Ticks = 1:n; cb.Label.String = 'ply (1 = bottom)'; ttl = ['Plies | ' ttl];
elseif s.solidCol == 2
    Ca = cell2mat(arrayfun(@(k) angColor(r.L.th(k)),Sd.ply,'UniformOutput',false)); Ca(isCore(Sd.ply),:) = 0.75;
    patch(ax,'Faces',Sd.F,'Vertices',Sd.V,'FaceVertexCData',Ca,'FaceColor','flat','EdgeColor',[.3 .3 .3],'EdgeAlpha',0.2);
    ttl = ['Fibre angle (colour as the ply stack, core grey) | ' ttl];
else
    ttl = plvSolidField(ax,m,pr,s,Sd,ttl);
end
daspect(ax,[1 1 1]); xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); zlabel(ax,'z [mm] (thickness exaggerated)');
title(ax,strsplit(ttl,' | '),'Interpreter','none');
end
