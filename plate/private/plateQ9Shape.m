function [N,Nxi,Net] = plateQ9Shape(xi,et)
% Module: plate (private)  |  used by: plateQ9B, q9Cov, q9Element
% biquadratic Lagrange shape functions of the 9-node quadrilateral and their natural derivatives (1 x 9 each); node order: corners
% counter-clockwise from (-1,-1), mid-sides 5 (0,-1), 6 (1,0), 7 (0,1), 8 (-1,0), centre 9
L = @(t) [t*(t - 1)/2, 1 - t^2, t*(t + 1)/2]; dL = @(t) [t - 1/2, -2*t, t + 1/2];   % at -1, 0, 1
ix = [1 3 3 1 2 3 2 1 2]; ie = [1 1 3 3 1 2 3 2 2];
Lx = L(xi); Le = L(et); dx = dL(xi); de = dL(et);
N = Lx(ix).*Le(ie); Nxi = dx(ix).*Le(ie); Net = Lx(ix).*de(ie);
end
