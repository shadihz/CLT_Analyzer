function t = equiLines(t0,rho,n)
% Module: plate (private)  |  used by: plateMeshAdvice, plateMeshAdapt
% n+1 node lines that give every new element the same share of the integral of the density rho (piecewise constant on the
% intervals of t0): element sizes are inversely proportional to rho, so max/min size <= max(rho)/min(rho)
C = [0 cumsum(rho(:)'.*diff(t0(:)'))];
t = interp1(C/C(end),t0(:)',linspace(0,1,n+1)); t([1 end]) = t0([1 end]);
end
