function out = ternary(cond,a,b)
% Module: utils (public)  |  used by: <GUI>, buildReport
if cond, out = a; else, out = b; end
end
