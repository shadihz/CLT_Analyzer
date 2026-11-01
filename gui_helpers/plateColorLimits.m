function lim = plateColorLimits(v,kind,mode,ref,nmax)
% Module: gui_helpers (public)  |  used by: <GUI>
% mode 1 = consistent, 2 = full data range, 3 = symmetric about zero
% ref  = reference magnitude of the field group (values below 1e-6*ref count as numerical noise)
% nmax = largest integer for 'count' fields
v = v(isfinite(v));
if isempty(v), lim = [0 1]; return; end
vmin = min(v); vmax = max(v); scale = max(abs([vmin vmax]));
if nargin < 4 || isempty(ref) || ref < scale, ref = scale; end
if nargin < 5 || isempty(nmax), nmax = max(1,vmax); end
if mode ~= 2
    switch kind                                         % fields with a natural, fixed scale
        case 'index', lim = [0 max(1,vmax)]; return
        case 'sr',    lim = [0 10]; return
        case 'count', lim = [0 max(nmax,1)]; return
        case 'mode',  lim = [-1 1]; return
        case 'unit01', lim = [0 1]; return
    end
end
if mode == 3
    m = max(scale,realmin); lim = [-m m]; return
end
if mode == 2
    lim = [vmin vmax];
    if lim(2) <= lim(1)
        d = max(abs(vmin)*0.05,1e-12); lim = vmin + [-d d];
    end
    return
end
floorv = 1e-6*ref;                                      % consistent mode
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
