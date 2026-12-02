function plvDraw(fig)
% PLVDRAW  the 2-D map and the 3-D view of Results > Plate: field maps (nothing while the page does not exist).
% Module: gui (private)  |  used by: plateResultsView, plvAnim
if isempty(findall(fig,'Tag','v3PlFieldMap')), return; end
plvMap(fig); plv3D(fig);
end
