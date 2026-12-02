function plPrevDist(ax,p)
% PLPREVDIST  distributed loads of the preview: edge line loads as thick lines, patches as shaded rectangles, with labels (old GUI
% ppDistLoads, ppEdgeLoad, ppPatchLoad).
% Module: gui (private)  |  used by: platePreview
dq = p.distLoads; A = p.a; B = p.b;
for r = 1:size(dq,1)
    if ~dq{r,1}, continue; end
    v = cell2mat(dq(r,4:10));
    if startsWith(dq{r,2},'Edge')
        ed = find(strcmp({'Left','Right','Bottom','Top'},dq{r,3}),1); Lt = ternary(ed <= 2,B,A); s = [0 Lt];
        if v(1) ~= 0 || v(3) ~= 0, s = sort([v(1) v(3)]); end
        E = {[0 0],s; [A A],s; s,[0 0]; s,[B B]}; xx = E{ed,1}; yy = E{ed,2};
        plot(ax,xx,yy,'-','Color',[0.85 0 0.55],'LineWidth',5);
        text(ax,mean(xx),mean(yy),sprintf(' q=(%g,%g,%g)',v(5),v(6),v(7)),'FontSize',8,'Color',[0.85 0 0.55]);
    else
        x1 = min(v(1),v(3)); x2 = max(v(1),v(3)); y1 = min(v(2),v(4)); y2 = max(v(2),v(4));
        patch(ax,[x1 x2 x2 x1],[y1 y1 y2 y2],[1 .7 .2],'FaceAlpha',0.25,'EdgeColor',[.9 .5 0],'LineStyle','--');
        lab = ternary(startsWith(dq{r,2},'Pressure'),sprintf('p=%g',v(7)),sprintf('q=(%g,%g)',v(5),v(6)));
        text(ax,(x1+x2)/2,(y1+y2)/2,lab,'HorizontalAlignment','center','FontSize',8,'Color',[.7 .35 0]);
    end
end
end
