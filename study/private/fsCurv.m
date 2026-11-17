function [kap,nE] = fsCurv(g,u,dg,h)
% Module: study (private)  |  used by: formSorm
% main curvatures of the limit state at the design point u: central finite-difference Hessian, projected on the tangent plane
% (orthogonal to the gradient), divided by |grad g|; positive when the failure domain curves away from the origin
n = numel(u); Hs = zeros(n); g0 = g(u); nE = 1; E = h*eye(n);
for i = 1:n
    Hs(i,i) = (g(u + E(i,:)) - 2*g0 + g(u - E(i,:)))/h^2; nE = nE + 2;
    for j = i+1:n
        Hs(i,j) = (g(u + E(i,:) + E(j,:)) - g(u + E(i,:) - E(j,:)) - g(u - E(i,:) + E(j,:)) + g(u - E(i,:) - E(j,:)))/(4*h^2);
        Hs(j,i) = Hs(i,j); nE = nE + 4;
    end
end
T = null(dg); A = T'*Hs*T/norm(dg); kap = sort(eig((A + A')/2))';
end
