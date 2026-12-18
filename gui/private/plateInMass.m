function l = plateInMass(l,p)
% PLATEINMASS  self-weight and masses of the plate inputs (roadmap X105) in solver units, only when used (older models keep their
% input): grav [mm/s2]; masses [x y m] [tonne]; mpatch [mu x1 y1 x2 y2 total] (kg/m2 -> tonne/mm2, or kg -> tonne with total = 1:
% spread by the solver over the material inside the rectangle).
% Module: gui (private)  |  used by: plateInLoads
if p.grav(1), l.grav = 1e3*p.grav(2:4); end
pm = zeros(0,3); mp = zeros(0,6); dm = p.masses;
for r = find(cell2mat(dm(:,1)))'
    v = cell2mat(dm(r,3:7)); kg = strcmp(dm{r,8},'kg');
    if startsWith(dm{r,2},'Point')
        if ~kg, error('Mass row %d: a point mass is given in kg.',r); end
        pm(end+1,:) = [v(1:2) 1e-3*v(5)]; %#ok<AGROW>
    else
        mp(end+1,:) = [v(5)*(kg*1e-3 + ~kg*1e-9) min(v(1),v(3)) min(v(2),v(4)) max(v(1),v(3)) max(v(2),v(4)) kg]; %#ok<AGROW>
    end
end
if ~isempty(pm), l.masses = pm; end
if ~isempty(mp), l.mpatch = mp; end
end
