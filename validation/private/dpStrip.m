function [wc,N,it] = dpStrip(M,L,H,ro,a,p,n)
% independent reference for group DP (roadmap X43): narrow strip (Ny = Nxy = My = Mxy = 0), simply supported with immovable ends,
% pressure p, large deflection and nonlinear in-plane shear. 1-D beam-column on n points: M(x) = p x (a - x)/2 - N w, the
% curvature and the axial strain from cltSecant([N;0;0;M;0;0]) at every point (no plate code), w'' = -kappa with w(0) = w(a) = 0
% (finite differences with the secant bending compliance c = kappa / M of the last pass), N from u(a) - u(0) = 0:
% int eps0x dx = 1/2 int w'^2 dx. Passes until c and N change by less than 1e-10. ro = [NaN NaN] gives the linear material.
x = linspace(0,a,n)'; h = x(2); M0 = p*x.*(a - x)/2; R0 = cltAnalyze(M,L,zeros(6,1),0,H); f = inv(R0.ABD);
c = f(4,4)*ones(n,1); ac = f(1,1)*ones(n,1); e1 = ones(n-2,1); Dm = spdiags([e1 -2*e1 e1],-1:1,n-2,n-2)/h^2; N = 1; in = 2:n-1;
for it = 1:200
    wN = @(N) [0; (Dm - spdiags(c(in)*N,0,n-2,n-2))\(-c(in).*M0(in)); 0];     % w'' - c N w = -c M0
    g = @(s) exp(s)*trapz(x,ac) - 0.5*trapz(x,gradient(wN(exp(s)),x).^2);
    Nn = exp(fzero(g,[log(1e-6) log(1e7)])); w = wN(Nn); Mx = M0 - Nn*w;
    k = zeros(n,1); e = k;
    for j = 1:n, C = cltSecant(M,L,[Nn;0;0;Mx(j);0;0],H,ro); e(j) = C.eps0(1); k(j) = C.kapm(1); end
    cn = c; nz = abs(Mx) > 0; cn(nz) = k(nz)./Mx(nz); an = e/Nn;
    done = abs(Nn/N - 1) < 1e-10 && max(abs(cn - c)) < 1e-10*max(abs(c));
    c = cn; ac = an; N = Nn;
    if done, break; end
end
wc = interp1(x,w,a/2);
end
