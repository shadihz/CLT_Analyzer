function platePreview(fig)
% PLATEPREVIEW  the model preview of Analysis > Plate: mesh lines, then outline, cutouts, loads and supports (selected rows
% highlighted; plPrevOverlay).
% Module: gui (private)  |  used by: plateView
ax = findall(fig,'Tag','v3PlPreview'); p = getappdata(fig,'model').plate;
cla(ax); hold(ax,'on'); plPrevMesh(ax,p);
plPrevOverlay(ax,p,plateSel(fig,'v3PlCons'));
title(ax,sprintf('Model: constraints and loads  (uniform pressure %g MPa)',p.p));
end
