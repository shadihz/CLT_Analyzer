function lg = styleLegend(ax,ncol)
% STYLELEGEND  compact legend BELOW the axes: never covers the data or the title.
%   Call after all plot commands. ncol = number of columns (default 3).
% Module: gui_helpers (public)  |  used by: GUI
if nargin < 2, ncol = 3; end
lg = legend(ax,'Location','southoutside','Orientation','horizontal','FontSize',8,'Box','off', ...
    'Interpreter','none');
try, lg.NumColumns = max(1,min(ncol,numel(lg.String))); catch, end %#ok<NOCOMMA>
end
