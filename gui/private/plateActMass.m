function z = plateActMass(p,act,sel)
% PLATEACTMASS  buttons of the masses table (roadmap X105): add a point mass (1 kg at the centre), a mass patch (10 kg/m2 over the
% plate) or delete the selected rows.
% Module: gui (private)  |  used by: plateAction
z = p.masses;
switch act
    case 'addMass', z(end+1,:) = {true,'Point mass',p.a/2,p.b/2,p.a/2,p.b/2,1,'kg'};
    case 'addMassPatch', z(end+1,:) = {true,'Mass patch',0,0,p.a,p.b,10,'kg/m2'};
    otherwise, z(sel,:) = [];
end
end
