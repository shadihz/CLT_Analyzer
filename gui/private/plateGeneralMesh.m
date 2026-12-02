function [P,mi] = plateGeneralMesh(P,p,mi)
% PLATEGENERALMESH  scenario rules (X62) or the error-target mesh (roadmap X7 / X53) on the general meshes (old GUI
% generalMeshSetup).
% Module: gui (private)  |  used by: modelPlateInput
if (P.triOn || P.quadOn) && strcmp(p.mesh,'scenario'), [P,mi.why] = plateScenarioQ(P,p.gr); end
if P.mapOn && strcmp(p.mesh,'error')
    [Pa,ad] = plateMeshAdaptQ(P,p.target/100); mi.adapt = struct('lines',{ad.lines});
    for f = {'triField','tri','st','map'}, if isfield(Pa,f{1}), P.(f{1}) = Pa.(f{1}); end, end
end
end
