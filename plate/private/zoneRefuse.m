function zoneRefuse(P,amode,other)
% Module: plate (private)  |  used by: solveMode
% laminate zones (roadmap X33) only in the linear static and buckling analyses of the grid, without hygrothermal resultants;
% other: RZT, large deflection or nonlinear shear requested
hyg = isfield(P,'NM') && any(P.NM(:));
if hasZones(P) && any([other, ~any(strcmp(amode,{'static','buckle'})), hyg])
    error('plateSolve:zones','Laminate zones (X33) work with the linear static and buckling analyses of the rectangular grid, without hygrothermal loads, nonlinear shear or RZT.');
end
end
