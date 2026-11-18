function [qx,qy] = blNavierQ(a,q,D,mmax)
% shear forces Qx = Mx,x + Mxy,y, Qy = Mxy,x + My,y of the simply supported square plate under uniform load q (Navier series, odd
% terms up to mmax); for an isotropic plate with hard simple supports they are also the exact shear forces of the thick-plate (FSDT) theory
[mm,nn] = ndgrid(1:2:mmax,1:2:mmax); mm = mm(:)'; nn = nn(:)'; al = mm*pi/a; be = nn*pi/a; k2 = al.^2 + be.^2; w = 16*q./(pi^2*mm.*nn.*D.*k2.^2);
qx = @(x,y) D*(cos(x*al).*sin(y*be))*(w.*al.*k2)'; qy = @(x,y) D*(sin(x*al).*cos(y*be))*(w.*be.*k2)';
end
