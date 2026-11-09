function g = plateGeom(P)
% Module: plate (private)  |  used by: plateSolve
% mesh-level data of a plateSolve input: sizes, grids, element DOF map, sparse triplet indices, active elements and orphan nodes
g.a = P.a; g.b = P.b; g.nx = P.nx; g.ny = P.ny;
g.mesh = plateMesh(P); g.xs = g.mesh.xs; g.ys = g.mesh.ys; g.nodes = g.mesh.nodes; g.nu_ = size(g.mesh.sizes,1);
g.nn = (g.nx+1)*(g.ny+1); g.nd = 5*g.nn; g.E = g.nx*g.ny; g.tol = 1e-7*max(g.a,g.b);
[g.X,g.Y] = ndgrid(g.xs,g.ys);
g.edof = zeros(g.E,20);
for i = 1:4, g.edof(:,5*(i-1)+(1:5)) = 5*(g.nodes(:,i)-1) + (1:5); end
g.active = plateActive(P,g.mesh,g.a,g.b);
g.aE = double(g.active(:))';                              % 1 x E : element on/off
g.used = false(g.nn,1); g.used(unique(g.nodes(g.active,:))) = true; g.orph = ~g.used;     % nodes that only belong to removed elements
g.orphM = reshape(g.orph,g.nx+1,g.ny+1);
g.iK = reshape(kron(g.edof,ones(20,1))',400*g.E,1);
g.jK = reshape(kron(g.edof,ones(1,20))',400*g.E,1);
end
