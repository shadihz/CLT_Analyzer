function cb = guarded(fig,fn)
% GUARDED  callback that runs fn() through guardRun: any error ends on the status line of fig (plan W2b: the central guard).
%   cb = guarded(fig,fn)   fn takes no arguments; the callback's own arguments (source, event) are ignored.
% Module: gui (private)  |  used by: every callback of the workflow GUI
cb = @(varargin) guardRun(fig,fn,{});
end
