function plPrevMesh(ax,p)
% PLPREVMESH  mesh lines of the preview: triangle mesh of the free outline, mesh of the four-sided plate, or the grid lines
% (old GUI ppPreview); a mesh that cannot be built yet is simply not drawn.
% Module: gui (private)  |  used by: platePreview
try
    mq = plateMeshNodes(p);
    if ~isempty(mq)
        patch(ax,'Faces',mq.f,'Vertices',mq.X,'FaceColor','none','EdgeColor',[.8 .8 .8]);
    else
        xs = gradedLines(p.a,round(p.nx),p.gr,p.gx); ys = gradedLines(p.b,round(p.ny),p.gr,p.gy);
        for x = xs, plot(ax,[x x],[0 p.b],'-','Color',[.88 .88 .88]); end
        for y = ys, plot(ax,[0 p.a],[y y],'-','Color',[.88 .88 .88]); end
    end
catch
end
end
