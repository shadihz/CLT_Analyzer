function d = ptSegDist(p,xy)
% Module: plate (public)  |  used by: <GUI>
% distance from point p to segment xy = [x1 y1 x2 y2]
a = xy(1:2); b = xy(3:4); ab = b - a; L2 = ab*ab';
if L2 < eps, d = norm(p - a); return; end
t = min(max(((p - a)*ab')/L2,0),1);
d = norm(p - (a + t*ab));
end
