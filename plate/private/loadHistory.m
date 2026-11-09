function f = loadHistory(o,td)
% Module: plate (private)  |  used by: plateNewmark
% load factor f(t) of the history o.hist: none, step, pulse, ramp, halfsine, sine, triangle (duration or period td), table (o.table = [t f])
H = struct('none',@(t) 0*t, 'step',@(t) ones(size(t)), 'pulse',@(t) double(t <= td), 'ramp',@(t) min(t/td,1), ...
    'halfsine',@(t) sin(pi*t/td).*(t <= td), 'sine',@(t) sin(2*pi*t/td), 'triangle',@(t) max(1 - t/td,0), ...
    'table',@(t) interp1(o.table(:,1),o.table(:,2),t,'linear',0));
if ~isfield(H,o.hist), error('plateSolve:transient','Unknown load history ''%s''.',o.hist); end
f = H.(o.hist);
end
