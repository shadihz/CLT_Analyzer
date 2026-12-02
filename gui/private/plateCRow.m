function row = plateCRow(p,type,region,xy,ori)
% PLATECROW  one constraint table row {on, type, region, x1 y1 x2 y2, u v w bx by} with the DOF flags of the type on an edge of
% orientation ori ('v', 'h', 'p'; '' = from xy and the plate; old GUI makeCRow + typeFlags).
% Module: gui (private)  |  used by: platePreset, plateAction
if isempty(ori), ori = plateOrient(p,xy); end
fl = typeFlags(type,ori);
row = {true,type,region,xy(1),xy(2),xy(3),xy(4),logical(fl(1)),logical(fl(2)),logical(fl(3)),logical(fl(4)),logical(fl(5))};
end
