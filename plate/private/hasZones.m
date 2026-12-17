function z = hasZones(P)
% Module: plate (private)  |  used by: solveMode, plateStiffness, plateBuckling, plateSolve
% the plate input has laminate zones (roadmap X33 stage B)
z = isfield(P,'zones') && ~isempty(P.zones);
end
