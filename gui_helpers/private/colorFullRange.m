function lim = colorFullRange(vmin,vmax)
% Module: gui_helpers (private)  |  used by: plateColorLimits
% full data range; a flat field gets a small band around its value
lim = [vmin vmax];
if lim(2) <= lim(1)
    d = max(abs(vmin)*0.05,1e-12); lim = vmin + [-d d];
end
end
