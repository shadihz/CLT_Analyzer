function lim = colorFixedScale(kind,vmax,nmax)
% Module: gui_helpers (private)  |  used by: plateColorLimits
% colour limits of the fields with a natural, fixed scale; [] for the other kinds
if isempty(nmax), nmax = max(1,vmax); end
switch kind
    case 'index', lim = [0 max(1,vmax)];
    case 'sr',    lim = [0 10];
    case 'count', lim = [0 max(nmax,1)];
    case 'mode',  lim = [-1 1];
    case 'unit01', lim = [0 1];
    otherwise,    lim = [];
end
end
