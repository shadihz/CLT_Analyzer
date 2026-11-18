function [kx,ky,kxy] = blNavierKappa(a,q,D,mmax)
% curvatures of the thin simply supported square plate under uniform load q (Kirchhoff, Navier series, odd terms up to mmax):
% kx = -w,xx, ky = -w,yy, kxy = -2 w,xy as functions of x, y (column vectors)
[mm,nn] = ndgrid(1:2:mmax,1:2:mmax); mm = mm(:)'; nn = nn(:)'; al = mm*pi/a; be = nn*pi/a; w = 16*q./(pi^2*mm.*nn.*D.*(al.^2 + be.^2).^2);
kx = @(x,y) (sin(x*al).*sin(y*be))*(w.*al.^2)'; ky = @(x,y) (sin(x*al).*sin(y*be))*(w.*be.^2)'; kxy = @(x,y) -2*(cos(x*al).*cos(y*be))*(w.*al.*be)';
end
