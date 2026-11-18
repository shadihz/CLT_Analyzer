function lam = galerkinBuckling(Dv,a,b,N,mn)
% Module: study (public)  |  used by: layupOptimise (loBuckle), validation
% buckling factor of the simply supported a x b plate under in-plane loads N = [Nx Ny Nxy] (tension positive) by the Galerkin method:
% w = sum A_mn sin(m pi x/a) sin(n pi y/b), m, n = 1..mn (Whitney 1985; Jing et al. 2015 Eq. 13 with the normal loads on the diagonal);
% Dv = [D11 D12+2D66 D22] (D16 = D26 = 0). lam = smallest positive eigenvalue of K a = lam (-G) a; Inf if the loads cannot buckle the plate.
[m,n] = ndgrid(1:mn,1:mn); m = m(:); n = n(:);
K = pi^4*(Dv(1)*(m/a).^4 + 2*Dv(2)*(m/a).^2.*(n/b).^2 + Dv(3)*(n/b).^4);            % bending energy per mode (common factor ab/4 left out)
G = diag(pi^2*(N(1)*(m/a).^2 + N(2)*(n/b).^2));                                     % normal loads, same factor
if N(3) ~= 0                                                                        % shear couples modes with m + p and n + q odd
    [i,j] = ndgrid(1:numel(m)); p = m(j); q = n(j); mi = m(i); ni = n(i);
    cpl = mod(mi + p,2) == 1 & mod(ni + q,2) == 1;
    S = zeros(numel(m),numel(m)); S(cpl) = 32*mi(cpl).*ni(cpl).*p(cpl).*q(cpl)./((p(cpl).^2 - mi(cpl).^2).*(ni(cpl).^2 - q(cpl).^2))/(a*b);
    G = G + N(3)*S;                                                                  % 2 Nxy int(w,x w,y) over the plate, divided by ab/4
end
Ki = 1./sqrt(K); mu = eig(-(Ki.*G.*Ki'));                                           % mu = 1/lam of the symmetric scaled problem
mu = max(real(mu)); lam = Inf; if mu > 0, lam = 1/mu; end
end
