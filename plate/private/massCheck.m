function massCheck(m,id,r,what)
% Module: plate (private)  |  used by: elemInertia, pointMasses
% a point mass or mass patch (roadmap X105) must carry a mass above zero; id: error prefix (plateSolve or plateQuadAssemble)
if ~(isfinite(m) && m > 0), error([id ':mass'],'The %s in row %d has the mass %g: give a mass above zero (or delete the row).',what,r,m); end
end
