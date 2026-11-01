function [Nt,xr,yr] = plateRimStress(Res,Rec)
% PLATERIMSTRESS  tangential membrane resultant along the hole or notch edge of a mapped mesh (roadmap A3).
%   [Nt,xr,yr] = plateRimStress(Res,Rec)  Res = plateSolveHole result, Rec = plateRecover result. One value per element side on the rim [N/mm]:
%   Nx, Ny, Nxy extrapolated linearly from the centroids of the first two element layers to the rim, then rotated to the local rim tangent.
%   Divide by the thickness for a mean stress, by a nominal resultant for Kt. Use this instead of the centroid peak: centroids lie inside the material.
% Module: plate (public)  |  used by: validation
m = Res.mesh; nr = m.nr; nS = m.E/nr; e1 = transpose(0:nS-1)*nr + 1; e2 = e1 + 1;   % first two layers, side i between nodes i and i+1 of the rim
ids = transpose(0:nS)*(nr + 1) + 1;
if isfield(m,'hole'), ids(nS + 1) = 1; end                                      % the O-grid closes on itself
xr = (m.X(ids(1:end-1),1) + m.X(ids(2:end),1))/2; yr = (m.X(ids(1:end-1),2) + m.X(ids(2:end),2))/2;
tx = m.X(ids(2:end),1) - m.X(ids(1:end-1),1); ty = m.X(ids(2:end),2) - m.X(ids(1:end-1),2); L = hypot(tx,ty); tx = tx./L; ty = ty./L;
d1 = abs((m.xc(e1) - xr).*ty - (m.yc(e1) - yr).*tx); d2 = abs((m.xc(e2) - xr).*ty - (m.yc(e2) - yr).*tx);
ex = @(f) f(e1) - (f(e2) - f(e1)).*d1./(d2 - d1);
Nt = ex(Rec.Nx).*tx.^2 + ex(Rec.Ny).*ty.^2 + 2*ex(Rec.Nxy).*tx.*ty;
end
