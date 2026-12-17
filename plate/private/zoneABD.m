function [ABDe,Ase,zid] = zoneABD(P,g)
% Module: plate (private)  |  used by: plateStiffness, plateBuckling, zoneResult
% per-element ABD (E x 36) and As (E x 4) of the laminate zones P.zones (roadmap X33 stage B, ply drops): an element whose centroid
% lies in a zone's rectangle rect = [x1 y1 x2 y2] takes that zone's ABD and As (a later zone wins); the others the plate's P.ABD, P.As.
% zid: zone of each element (0 = the plate's laminate)
E = g.mesh.E; ABDe = repmat(P.ABD(:)',E,1); Ase = repmat(P.As(:)',E,1); zid = zeros(E,1);
for k = 1:numel(P.zones)
    r = P.zones(k).rect; in = g.mesh.xcE >= r(1) & g.mesh.xcE <= r(3) & g.mesh.ycE >= r(2) & g.mesh.ycE <= r(4);
    ABDe(in,:) = repmat(P.zones(k).ABD(:)',nnz(in),1); Ase(in,:) = repmat(P.zones(k).As(:)',nnz(in),1); zid(in) = k;
end
end
