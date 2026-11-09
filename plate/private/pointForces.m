function F = pointForces(F,pts,g)
% Module: plate (private)  |  used by: plateLoads
% point loads [x y Fx Fy Fz Mbx Mby] through the shape functions of the active element that holds the point
tol = g.tol; a = g.a; b = g.b;
for r = 1:size(pts,1)
    x = pts(r,1); y = pts(r,2);
    if x < -tol || x > a+tol || y < -tol || y > b+tol
        error('plateSolve:pointLoad','Point load %d at (%g, %g) is outside the plate: there is no material there. Move it.',r,x,y);
    end
    [iex,iey,xiL,etL,onMat] = plateLocateActive(g.mesh,g.active,g.nx,a,b,x,y,tol);
    if ~onMat, error('plateSolve:pointLoad','Point load %d at (%g, %g) is in a cutout: there is no material there. Move it.',r,x,y); end
    N = shp(xiL,etL,1,1);
    nd4 = g.nodes(iex+(iey-1)*g.nx,:);
    for i = 1:4
        dofs = 5*(nd4(i)-1)+(1:5);
        F(dofs) = F(dofs) + N(i)*pts(r,3:7)';
    end
end
end
