function mq = plateMeshNodes(p)
% PLATEMESHNODES  the mesh of the free outline (triangles) or of the four-sided plate as Solve builds it: mq.X nodes, mq.f faces;
% [] on the grid. Errors when the outline cannot be meshed yet.
% Module: gui (private)  |  used by: plPrevMesh, plateClickSnap
mq = [];
if p.tri(1)
    g = plateGeometry(p); mt = plateTriOutlineMesh(g.outline,g.cut,g.tri); mq = struct('X',mt.X,'f',mt.elems);
elseif p.quad(1)
    ms = plateSkewMesh(plateCorners(p),linspace(0,1,round(p.nx) + 1),linspace(0,1,round(p.ny) + 1)); mq = struct('X',ms.X,'f',ms.quads);
end
end
