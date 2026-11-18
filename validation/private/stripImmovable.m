function [w,N] = stripImmovable(q,L,D,A11)
% exact centre deflection w and axial force N [N/mm] of a strip (cylindrical bending) with immovable simply supported ends under
% the pressure q: D w'''' - N w'' = q with the compatibility condition N/A11 = (1/2L) int w'^2 dx (Timoshenko type solution)
sc = @(k,x) (exp(k*(x - L)) - exp(-k*x))./(1 + exp(-k*L));          % sinh(k (x - L/2)) / cosh(k L/2) without overflow (X50: thin strips)
wp = @(x,N) q/(2*N)*(L - 2*x) + q/(N*sqrt(N/D))*sc(sqrt(N/D),x);
g = @(s) exp(s)/A11 - integral(@(x) wp(x,exp(s)).^2,0,L)/(2*L);
N = exp(fzero(g,[log(1e-6) log(1e7)])); k = sqrt(N/D);
w = q*L^2/(8*N) + q/(N*k^2)*(2*exp(-k*L/2)/(1 + exp(-k*L)) - 1);
end
