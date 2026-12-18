function Ib = zoneI(P,g)
% Module: plate (private)  |  used by: plateMass
% mass per area of every grid element (E x 3): the plate's P.I, or the I of the laminate zone that holds the element (roadmap X105;
% a zone without I takes the plate's)
Ib = repmat(reshape(P.I,1,3),g.E,1); if ~hasZones(P) || ~isfield(P.zones,'I'), return; end
[~,~,zid] = zoneABD(P,g);
for k = find(~arrayfun(@(z) isempty(z.I),P.zones)), Ib(zid == k,:) = repmat(reshape(P.zones(k).I,1,3),nnz(zid == k),1); end
end
