function [B,Bs,dJ,N] = plateQ9B(xy,xi,et)
% Module: plate (private)  |  used by: q9Element, plateQ9Strain
% strain-displacement matrices of the 9-node plate element at (xi,et), xy = 9 x 2 node coordinates: B (6 x 45) [eps0; kappa] from the
% displacement interpolation (a flat plate has no membrane locking); Bs (2 x 45) transverse shear of the MITC9 element (Bucalem and
% Bathe 1993, Fig. 2): gamma_xi tied at xi = +-1/sqrt(3), eta = 0, +-sqrt(3/5) (linear in xi, quadratic in eta), gamma_eta tied
% symmetrically, then mapped with the inverse Jacobian as in the 4-node MITC element; N shape functions
[N,Nxi,Net] = plateQ9Shape(xi,et);
J = [Nxi*xy(:,1), Nxi*xy(:,2); Net*xy(:,1), Net*xy(:,2)]; dJ = det(J); Ji = inv(J);
Nx = Ji(1,1)*Nxi + Ji(1,2)*Net; Ny = Ji(2,1)*Nxi + Ji(2,2)*Net;
B = zeros(6,45); B(1,1:5:45) = Nx; B(2,2:5:45) = Ny; B(3,1:5:45) = Ny; B(3,2:5:45) = Nx;
B(4,4:5:45) = Nx; B(5,5:5:45) = Ny; B(6,4:5:45) = Ny; B(6,5:5:45) = Nx;
a = 1/sqrt(3); b = sqrt(3/5);
h1 = [(1 - xi/a)/2, (1 + xi/a)/2]; q1 = [et*(et - b)/(2*b^2), 1 - et^2/b^2, et*(et + b)/(2*b^2)];   % at -a, a | -b, 0, b
h2 = [(1 - et/a)/2, (1 + et/a)/2]; q2 = [xi*(xi - b)/(2*b^2), 1 - xi^2/b^2, xi*(xi + b)/(2*b^2)];
gxi = zeros(1,45); get = gxi; pa = [-a a]; pb = [-b 0 b];
for i = 1:2
    for j = 1:3
        gxi = gxi + h1(i)*q1(j)*q9Cov(xy,pa(i),pb(j),1);
        get = get + h2(i)*q2(j)*q9Cov(xy,pb(j),pa(i),2);
    end
end
Bs = Ji*[gxi; get];   %#ok<MINV> Ji = inv(J) also maps the bending gradients above
end
