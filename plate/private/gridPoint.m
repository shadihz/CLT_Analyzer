function [n,N] = gridPoint(g,x,y,id,r,what)
% Module: plate (private)  |  used by: pointForces, plateMass
% the four nodes n and shape function values N (1 x 4) of the active grid element that holds the point (x, y); a point outside the
% plate or in a cutout is refused (error id, row r; what: 'Point load' or 'Point mass')
tol = g.tol;
if x < -tol || x > g.a + tol || y < -tol || y > g.b + tol
    error(id,'%s %d at (%g, %g) is outside the plate: there is no material there. Move it.',what,r,x,y);
end
[iex,iey,xiL,etL,onMat] = plateLocateActive(g.mesh,g.active,g.nx,g.a,g.b,x,y,tol);
if ~onMat, error(id,'%s %d at (%g, %g) is in a cutout: there is no material there. Move it.',what,r,x,y); end
N = shp(xiL,etL,1,1); n = g.nodes(iex + (iey - 1)*g.nx,:);
end
