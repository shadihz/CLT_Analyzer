function studyBars(ax,v,lab)
% STUDYBARS  horizontal bars v with the labels lab, first bar on top (sensitivity tornado, FORM / SORM importance factors).
% Module: gui (private)  |  used by: studyDraw
barh(ax,v); ax.YTick = 1:numel(v); ax.YTickLabel = lab; ax.YDir = 'reverse';
end
