function F = patchLoad(F,g,box,dof,q)
% Module: plate (private)  |  used by: plateLoads, pressureLoads
% force per area q on DOF dof (1 u, 2 v, 3 w) over the rectangle box = [x1 y1 x2 y2]: 2 x 2 Gauss points of each active element inside it
gq = 1/sqrt(3); mesh = g.mesh; nodes = g.nodes; aE = g.aE; nd = g.nd;
for xi = [-gq gq]
    for et = [-gq gq]
        N = shp(xi,et,1,1);
        xc = mesh.xcE + mesh.hxE*xi; yc = mesh.ycE + mesh.hyE*et;
        inside = xc >= box(1) & xc <= box(3) & yc >= box(2) & yc <= box(4);
        for i = 1:4
            F = F + accumarray(5*(nodes(:,i)-1)+dof,q*N(i)*mesh.hxE.*mesh.hyE.*(inside.*aE'),[nd 1]);
        end
    end
end
end
