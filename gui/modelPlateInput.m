function [P,mi] = modelPlateInput(m)
% MODELPLATEINPUT  plate-solver input of a GUI model; reads only the model and its current laminate results m.res (plan W2b S4a:
% replaces the old GUI's buildPlateInput and its readers). mi.why = mesh-advisor reasons, mi.adapt = error-target refinement
% (its report lines), both [] / {} when not used. The error-target mesh is rebuilt on every call (deterministic; the old GUI
% kept it until the model changed).
% Module: gui (public)  |  used by: modelPlateSolve, validation
r = m.res; p = m.plate;
if isempty(r.R), error('Run the laminate analysis first.'); end
NM = plateHygroNM(p,r.R);
P = mergeStruct(plateGeometry(p),plateSupports(p));
P = mergeStruct(P,plateInLoads(p,NM));
P = mergeStruct(P,plateSolverOpts(p,r.R,r.L));
P.ABD = r.R.ABD; P.As = shearStiffness(r.R,r.L,plateShearK(p),plateSpan(P)); P.I = plateInertia(r.R,r.L,r.M);
if isfield(P,'grav') && any(r.M.rho(r.L.mat) <= 0), error('Self-weight needs the density (rho, kg/m3) of every material in the laminate: give it in the materials table.'); end   % X105
mi = struct('why',{{}},'adapt',[]);
if ~P.mapOn && ~strcmp(p.mesh,'manual'), [P,mi] = plateGridMesh(P,p,mi); end      % mesh advisor (roadmap B6)
ro = shearLaws(m,r.M);
if ~isempty(ro) && any(ro(:,1) > 0), P.sec = struct('R',r.R,'L',r.L,'ro',ro,'steps',10); end   % option 7 in the plate (roadmap E9)
P.zones = plateZones(m,P);                              % laminate zones (roadmap X33 stage B)
P.order = p.order;                                      % element order of the quadrilateral meshes (roadmap B5)
[P,mi] = plateGeneralMesh(P,p,mi);
end
