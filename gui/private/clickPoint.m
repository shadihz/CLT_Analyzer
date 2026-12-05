function xy = clickPoint(ax,evt)
% CLICKPOINT  the clicked point [x y] on axes ax; a struct event with IntersectionPoint is a scripted click (the GUI tests).
% Module: gui (private)  |  used by: plateClickCb, plvClick
cp = ax.CurrentPoint; if isstruct(evt) && isfield(evt,'IntersectionPoint'), cp = evt.IntersectionPoint; end
xy = cp(1,1:2);
end
