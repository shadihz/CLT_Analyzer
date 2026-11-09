function sg = plateSingularities(P,Res)
% PLATESINGULARITIES  locations where local results depend on the mesh (roadmap A6, accuracy policy item 2).
%   sg = plateSingularities(P,Res)   P = plateSolve input, Res = its result  ->  struct array with the fields
%        type   'cutout corner' | 'circular hole' | 'V-notch root' | 'point load' | 'point support'
%        x, y   location [mm];  r  radius of a circular hole (0 otherwise);  dev  removed area of a hole relative to the exact
%        circle (NaN otherwise);  note  one-line explanation
% 'cutout corner': re-entrant corner of the plate region (3 of the 4 elements around a node are active): the stress there is
% singular, the peak value grows with mesh refinement. Staircase corners around a circular hole are not listed one by one: the
% hole is one entry. Point loads and point supports produce singular local deflections, moments and stresses.
% Module: plate (public)  |  used by: plateAccuracy
% Entries by kind (plate/private): sgHoles, sgNotches, sgCorners, sgPointLoads, sgPointSupports.
m = Res.mesh;
act = true(m.E,1); if isfield(Res,'active'), act = logical(Res.active(:)); end
[sgH,holes] = sgHoles(P,m,act); [sgN,notches] = sgNotches(P);
sg = [sgEmpty() sgH sgN sgCorners(m,act,Res.X(:),Res.Y(:),holes,notches) sgPointLoads(P) sgPointSupports(P)];
end
