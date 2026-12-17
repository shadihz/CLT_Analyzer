function z = plateActZone(p,act,sel)
% PLATEACTZONE  buttons of the laminate zones table (roadmap X33): add a zone (the right third of the plate, a DD block repeated
% twice) or delete the selected rows.
% Module: gui (private)  |  used by: plateAction
z = p.zones;
if strcmp(act,'addZone'), z(end+1,:) = {true,2*p.a/3,0,p.a,p.b,'20 -20 66 -66',2}; else, z(sel,:) = []; end
end
