function o = plateZoneText(m,pr)
% PLATEZONETEXT  report of a static plate result with laminate zones (roadmap X33 stage B): deflection and, per zone, the laminate
% and the smallest first-ply load factor of its elements.
% Module: gui (private)  |  used by: modelPlateText
Res = pr.Res; z = pr.zone; Z = pr.P.zones; nm = {'maximum stress','maximum strain','Tsai-Hill','Tsai-Wu','Hashin'};
o = {sprintf('Plate with laminate zones (ply drops, roadmap X33): %d zone(s) over the plate''s laminate; mid-planes aligned (no offset at a drop).',numel(Z)), ...
    sprintf('Max |w| = %.5g mm',max(abs(Res.w(:)))), sprintf('First-ply load factor per zone (%s, element centroids):',nm{z.crit}), ...
    sprintf('  plate''s laminate (%d plies): %.4g',numel(m.res.L.t),min(z.ff(Res.zone.id == 0)))};
for k = 1:numel(Z)
    o{end+1} = sprintf('  zone %d [%g %g %g %g] (%d plies): %.4g',k,Z(k).rect,numel(Z(k).L.t),min(z.ff(Res.zone.id == k))); %#ok<AGROW>
end
o{end+1} = 'Ply stresses and the field maps of plies are not shown with laminate zones (the ply recovery takes one laminate).';
end
