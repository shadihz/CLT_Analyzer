function g = plateGeometry(p)
% PLATEGEOMETRY  plate size, mesh, grading, cutouts, exact hole mesh, four-sided plate, free outline of the plate inputs p
% (old GUI readGeometry).
% Module: gui (private)  |  used by: modelPlateInput
g.a = p.a; g.b = p.b; g.nx = round(p.nx); g.ny = round(p.ny); g.xs = []; g.ys = [];          % empty = uniform mesh
if ~strcmp(p.gx,'uniform'), g.xs = gradedLines(p.a,g.nx,p.gr,p.gx); end
if ~strcmp(p.gy,'uniform'), g.ys = gradedLines(p.b,g.ny,p.gr,p.gy); end
g.cut = plateCuts(p);
g.mapOn = logical(p.map(1)); g.map = [round(p.map(2)) round(p.map(3)) round(p.map(4)) p.map(5)];   % mapped hole mesh (roadmap B3)
g.quadOn = logical(p.quad(1));                          % four-sided outline: mapOn too, so the quadrilateral-result paths are used
if g.quadOn, g.mapOn = true; g.corners = plateCorners(p); g.map = [g.nx g.ny]; end
g.triOn = logical(p.tri(1));                            % free outline on a triangle mesh (roadmap X51)
if g.triOn, g.mapOn = true; g.outline = plateOutline(p); g.tri = [p.tri(2) p.tri(3)]; end
end
