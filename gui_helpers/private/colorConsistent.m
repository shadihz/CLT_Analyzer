function lim = colorConsistent(vmin,vmax,scale,ref)
% Module: gui_helpers (private)  |  used by: plateColorLimits
% consistent mode: values below 1e-6*ref count as numerical noise; at least 10 % of the magnitude stays visible
if isempty(ref) || ref < scale, ref = scale; end
floorv = 1e-6*ref;
if scale <= floorv                                      % negligible field: keep colours neutral
    lim = [-1 1]*max(floorv,1e-300); return
end
minspan = 0.1*scale;                                    % minimum visible variation: 10 % of magnitude
if vmax - vmin < minspan
    mid = 0.5*(vmin + vmax); lim = mid + [-0.5 0.5]*minspan;
else
    lim = [vmin vmax];
end
end
