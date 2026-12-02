function plPrevCons(ax,p,sel)
% PLPREVCONS  supports of the preview: point markers (plPrevMarker) or lines (Tag plvSupport), the selected rows highlighted, labels
% C<row> just outside the plate (old GUI ppConstraints). On the free outline a support line is drawn only where the outline has an
% edge (review finding V5: edge rows act on the bounding-box lines, but only where the outline lies on them).
% Module: gui (private)  |  used by: plPrevOverlay
dc = p.constraints; A = p.a; B = p.b;
for r = 1:size(dc,1)
    if ~dc{r,1}, continue; end
    xy = cell2mat(dc(r,4:7)); col = consColor(dc{r,2}); s = ismember(r,sel);
    if hypot(xy(3)-xy(1),xy(4)-xy(2)) < 1e-9*max(A,B)
        if s, plot(ax,xy(1),xy(2),'o','MarkerSize',20,'Color',[1 .8 0],'LineWidth',2); end
        plot(ax,xy(1),xy(2),plPrevMarker(cell2mat(dc(r,8:12))),'MarkerSize',10,'MarkerFaceColor',col,'MarkerEdgeColor','k');
    else
        [lx,ly] = plPrevOnOutline(p,xy);
        if s, plot(ax,lx,ly,'-','Color',[1 .85 0],'LineWidth',10); end
        plot(ax,lx,ly,'-','Color',col,'LineWidth',3.5,'Tag','plvSupport');
    end
    mid = [mean(xy([1 3])) mean(xy([2 4]))]; dv = mid - [A B]/2; if norm(dv) > 0, dv = dv/norm(dv); end
    lp = mid + 0.05*max(A,B)*dv;
    text(ax,lp(1),lp(2),sprintf('C%d',r),'FontSize',9,'FontWeight','bold','Color',0.7*col,'BackgroundColor','w','EdgeColor',col,'Margin',1,'HorizontalAlignment','center');
end
end
