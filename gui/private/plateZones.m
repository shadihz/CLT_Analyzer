function Z = plateZones(m,P)
% PLATEZONES  laminate zones of the plate (roadmap X33 stage B, ply drops): the enabled rows of m.plate.zones {on, x1, y1, x2, y2,
% block angles, repeats} as P.zones (rect, ABD, As) plus the laminate L of each (the block repeated, bottom to top, in the material
% and ply thickness of the first layer). Grid meshes only (the exact hole, four-sided and free-outline meshes refuse zones).
% Module: gui (private)  |  used by: modelPlateInput
Z = struct('rect',{},'ABD',{},'As',{},'L',{},'I',{}); z = m.plate.zones; p = m.plate;
if isempty(z) || ~any(cell2mat(z(:,1))), return; end
if any([p.map(1), p.quad(1), p.tri(1)]), error('Laminate zones work on the rectangular grid mesh only (not with the exact hole, four-sided or free-outline mesh).'); end
for k = find(cell2mat(z(:,1)))', Z(end+1) = plateZoneRow(m,P,z(k,:),k); end %#ok<AGROW>
end
