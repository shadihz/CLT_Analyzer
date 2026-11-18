function lim = plateColorLimits(v,kind,mode,ref,nmax)
% Module: gui_helpers (public)  |  used by: <GUI>
% mode 1 = consistent, 2 = full data range, 3 = symmetric about zero
% ref  = reference magnitude of the field group (values below 1e-6*ref count as numerical noise)
% nmax = largest integer for 'count' fields
v = v(isfinite(v));
if isempty(v), lim = [0 1]; return; end
vmin = min(v); vmax = max(v); scale = max(abs([vmin vmax]));
if nargin < 4, ref = []; end
if nargin < 5, nmax = []; end
lim = [];
if mode ~= 2, lim = colorFixedScale(kind,vmax,nmax); end   % fields with a natural, fixed scale
if ~isempty(lim), return; end
if mode == 3, m = max(scale,realmin); lim = [-m m]; return; end
if mode == 2, lim = colorFullRange(vmin,vmax); return; end
lim = colorConsistent(vmin,vmax,scale,ref);
end
