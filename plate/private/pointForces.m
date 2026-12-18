function F = pointForces(F,pts,g)
% Module: plate (private)  |  used by: plateLoads
% point loads [x y Fx Fy Fz Mbx Mby] through the shape functions of the active element that holds the point
for r = 1:size(pts,1)
    [nd4,N] = gridPoint(g,pts(r,1),pts(r,2),'plateSolve:pointLoad',r,'Point load');
    for i = 1:4
        dofs = 5*(nd4(i)-1)+(1:5);
        F(dofs) = F(dofs) + N(i)*pts(r,3:7)';
    end
end
end
