function r = q9Cov(xy,xp,ep,which)
% Module: plate (private)  |  used by: plateQ9B
% covariant transverse shear strain row (1 x 45) of the 9-node element at the natural point (xp,ep): which = 1: gamma_xi =
% w,xi + x_xi bx + y_xi by, which = 2: gamma_eta (as plateQuadCov for the 4-node element)
[N,Nxi,Net] = plateQ9Shape(xp,ep);
J = [Nxi*xy(:,1), Nxi*xy(:,2); Net*xy(:,1), Net*xy(:,2)]; r = zeros(1,45);
if which == 1, dN = Nxi; jr = J(1,:); else, dN = Net; jr = J(2,:); end
r(3:5:45) = dN; r(4:5:45) = jr(1)*N; r(5:5:45) = jr(2)*N;
end
