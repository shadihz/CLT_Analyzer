function plPrevCuts(ax,p)
% PLPREVCUTS  cutouts of the preview (removed regions): rectangles, V-notches, circles; a notch that does not fit shows its message
% (old GUI ppCutouts).
% Module: gui (private)  |  used by: platePreview
T = plateTypes(); dcu = p.cutouts;
for r = 1:size(dcu,1)
    if ~dcu{r,1}, continue; end
    v = cell2mat(dcu(r,3:6));
    if strcmp(dcu{r,2},T.cutShapes{1})
        xr = [min(v(1),v(3)) max(v(1),v(3)) max(v(1),v(3)) min(v(1),v(3))]; yr = [min(v(2),v(4)) min(v(2),v(4)) max(v(2),v(4)) max(v(2),v(4))];
    elseif startsWith(dcu{r,2},'V-notch')
        try
            gn = plateNotchOutline(p.a,p.b,v(1),v(2),v(3),v(4),notchEdge(dcu{r,2})); xr = gn.poly(:,1)'; yr = gn.poly(:,2)';
        catch ME, text(ax,p.a/2,p.b/2,ME.message,'Color',[0.75 0 0],'HorizontalAlignment','center','FontWeight','bold'); continue
        end
    else
        tc = linspace(0,2*pi,73); xr = v(1) + v(3)*cos(tc); yr = v(2) + v(3)*sin(tc);
    end
    patch(ax,xr,yr,[0.85 0.85 0.85],'EdgeColor',[0.4 0.4 0.4],'LineWidth',1.2);
end
end
