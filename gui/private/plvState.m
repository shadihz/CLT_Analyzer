function s = plvState(fig)
% PLVSTATE  the settings of Results > Plate: field maps (appdata plView; view settings, not model inputs): shown field, ply, surface,
% colour scale, mode, 3-D view, displacement scale, bands, min/max markers, layer colouring, depth z, thickness factor, cut and
% its position (NaN = middle of the plate), view preset, path, query point, animation frames and speed.
% Module: gui (private)  |  used by: plv* drawing functions, plateResultsView
if isappdata(fig,'plView'), s = getappdata(fig,'plView'); return; end
s = struct('field',1,'ply',0,'surf',1,'cs',1,'eig',1,'view3',1,'scale3',0,'bands',true,'mark',true,'solidCol',1,'solidZ',[], ...
    'exag',0,'cut',1,'cutAt',NaN,'preset',1,'keep',[],'path',[0 50 100 50],'q',[150 100],'frames',24,'fps',12);
end
