function lim = anchoredLimits(v,minTop)
% ANCHOREDLIMITS  axis limits for NON-NEGATIVE quantities: anchored at 0 with 8 % headroom, so tiny
%   variations are never stretched. minTop = smallest upper limit (e.g. 1.2 for failure indices).
% Module: gui_helpers (public)  |  used by: GUI
v = v(isfinite(v)); m = max([v(:); 0]);
if m <= 0, m = 1; end
lim = [0 max(1.08*m,minTop)];
end
