function [rows,stats,info] = importMaterialCSV(file)
% IMPORTMATERIALCSV  materials with mean, SD, n and source from a CSV file (roadmap F4).
%   [rows,stats,info] = importMaterialCSV(file)
%   Long layout (one row per property): columns material (or name), property, value (or mean), and optional environment, sd,
%   cov [%], n, unit, source. Wide layout (one row per material): name, property columns (headers like 'E1' or 'E1 [GPa]'),
%   optional <property>_sd, <property>_cov, <property>_n, environment, source. Delimiter ',' ';' or tab; with ';' decimal commas
%   are accepted. Property names: those of materialSchema (E1 E2 G12 nu12 Xt Xc Yt Yc S a1 a2 b1 b2 Tg0 rho Zt ILSS GIc GIIc G13 G23
%   Ez cell K12 n12) and common aliases (alpha1, F1tu, F2cu, F12su, E1t, v12, density, SBS ...).
%   Units: GPa, MPa, psi, ksi, Msi; 1e-6/K, 1e-6/F;
%   C, F; kg/m3, g/cm3, lb/in3; J/m2, kJ/m2, in-lb/in2; mm, in; no unit = the table unit. An environment gives 'name (env)'.
%   rows: one material table row each (name + the schema's values in table units); stats: table material, property, mean, sd, n,
%   source (table units); info.warnings, info.estimated (G13 = G12, G23 = E2/2.8, as the library), info.notGiven (set to 0).
%   Refused: missing required properties (schema: E1 E2 G12 nu12 Xt Xc Yt Yc S), non-positive moduli or strengths, negative SD,
%   nu12 >= sqrt(E1/E2).
% Module: materials (public)  |  used by: <GUI>, materialLibrary, validation
sch = materialSchema();
[L,spl,num] = csvLines(file); H = lower(spl(L{1}));
info = struct('warnings',{{}},'estimated',{{}},'notGiven',{{}});
if any(ismember(H,{'property'})) && any(ismember(H,{'value','mean'})), [D,info.warnings] = csvLong(L,H,spl,num); else, D = csvWide(L,H,spl,num); end
names = unique({D.name},'stable'); rows = cell(numel(names),numel(sch) + 1); st = cell(0,6);
for m = 1:numel(names)
    [v,s,w,e,g] = csvMaterial(D(strcmp({D.name},names{m})),names{m},sch);
    rows(m,:) = [names(m) num2cell(v)]; st = [st; s]; %#ok<AGROW>
    info.warnings = [info.warnings w]; info.estimated = [info.estimated e]; info.notGiven = [info.notGiven g];
end
info.estimated = unique(info.estimated,'stable'); info.notGiven = unique(info.notGiven,'stable');
stats = table(st(:,1),st(:,2),cell2mat(st(:,3)),cell2mat(st(:,4)),cell2mat(st(:,5)),st(:,6),'VariableNames',{'material','property','mean','sd','n','source'});
end
