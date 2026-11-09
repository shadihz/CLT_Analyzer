function [out,x,y] = probePoints(p1,p2,n)
% Module: plate (private)  |  used by: plateProbe, plateProbeQ
% n equally spaced points on the line p1 -> p2 (one point p1 when n = 1): out.s distance along the line, out.x, out.y, out.v = NaN,
% out.elem = 0; x, y as row vectors
if n > 1, t = linspace(0,1,n); else, t = 0; end
x = p1(1) + t*(p2(1) - p1(1)); y = p1(2) + t*(p2(2) - p1(2));
out.s = t(:)*hypot(p2(1) - p1(1),p2(2) - p1(2)); out.x = x(:); out.y = y(:);
out.v = NaN(numel(x),1); out.elem = zeros(numel(x),1);
end
