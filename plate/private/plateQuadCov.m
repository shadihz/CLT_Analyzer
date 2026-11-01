function r = plateQuadCov(xy,xp,ep,which)
% Module: plate (private)  |  used by: plateQuadB
% covariant transverse shear strain row (1 x 20) at the natural point (xp,ep): which = 1: gamma_xi = w,xi + x_xi bx + y_xi by,
% which = 2: gamma_eta = w,eta + x_eta bx + y_eta by (MITC4 tying values; shear = w,x + bx, w,y + by as in the structured element).
[N,Nxi,Net] = plateQuadShape(xp,ep);
J = [Nxi*xy(:,1), Nxi*xy(:,2); Net*xy(:,1), Net*xy(:,2)]; r = zeros(1,20);
for i = 1:4
    c = 5*(i-1);
    if which == 1
        r(c+3) = Nxi(i); r(c+4) = J(1,1)*N(i); r(c+5) = J(1,2)*N(i);
    else
        r(c+3) = Net(i); r(c+4) = J(2,1)*N(i); r(c+5) = J(2,2)*N(i);
    end
end
end
