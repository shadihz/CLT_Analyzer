function [rows,stats,info] = importMaterialCSV(file)
% IMPORTMATERIALCSV  materials with mean, SD, n and source from a CSV file (roadmap F4).
%   [rows,stats,info] = importMaterialCSV(file)
%   Long layout (one row per property): columns material (or name), property, value (or mean), and optional environment, sd,
%   cov [%], n, unit, source. Wide layout (one row per material): name, property columns (headers like 'E1' or 'E1 [GPa]'),
%   optional <property>_sd, <property>_cov, <property>_n, environment, source. Delimiter ',' ';' or tab; with ';' decimal commas
%   are accepted. Property names: the material table's (E1 E2 G12 nu12 Xt Xc Yt Yc S a1 a2 b1 b2 Tg0 rho Zt ILSS GIc GIIc G13 G23 Ez
%   cell K12 n12, the Ramberg-Osgood shear law, roadmap E8) and common aliases (alpha1, F1tu, F2cu, F12su, E1t, v12, density, SBS ...).
%   Units: GPa, MPa, psi, ksi, Msi; 1e-6/K, 1e-6/F;
%   C, F; kg/m3, g/cm3, lb/in3; J/m2, kJ/m2, in-lb/in2; mm, in; no unit = the table unit. An environment gives 'name (env)'.
%   rows: one material table row each (name + 25 values in table units); stats: table material, property, mean, sd, n, source
%   (table units); info.warnings, info.estimated (G13 = G12, G23 = E2/2.8, as the library), info.notGiven (set to 0).
%   Refused: missing E1 E2 G12 nu12 Xt Xc Yt Yc S, non-positive moduli or strengths, negative SD, nu12 >= sqrt(E1/E2).
% Module: materials (public)  |  used by: <GUI>, materialLibrary, validation
P = {'E1','E2','G12','nu12','Xt','Xc','Yt','Yc','S','a1','a2','b1','b2','Tg0','rho','Zt','ILSS','GIc','GIIc','G13','G23','Ez','cell','K12','n12'};
cls = {'mod','mod','mod','none','str','str','str','str','str','cte','cte','none','none','temp','dens','str','str','ener','ener','mod','mod','mod','len','str','none'};
alias = struct('e1t','E1','e1','E1','e2t','E2','e2','E2','g12s','G12','g12','G12','nu12t','nu12','v12','nu12','nu12','nu12','f1tu','Xt','xt','Xt', ...
    'f1cu','Xc','xc','Xc','f2tu','Yt','yt','Yt','f2cu','Yc','yc','Yc','f12su','S','s12','S','s','S','alpha1','a1','a1','a1','cte1','a1', ...
    'alpha2','a2','a2','a2','cte2','a2','beta1','b1','b1','b1','beta2','b2','b2','b2','tg0','Tg0','tg','Tg0','rho','rho','density','rho', ...
    'f3tu','Zt','zt','Zt','ilss','ILSS','sbs','ILSS','gic','GIc','g1c','GIc','giic','GIIc','g2c','GIIc','g13','G13','g23','G23','ez','Ez','cell','cell','k12','K12','n12','n12','rok','K12','ron','n12');
txt = fileread(file); L = regexp(txt,'\r?\n','split'); L = L(~cellfun(@(s) isempty(strtrim(s)),L));
if numel(L) < 2, error('importMaterialCSV:format','The file %s has no data rows.',file); end
cnt = [nnz(L{1} == ',') nnz(L{1} == ';') nnz(L{1} == sprintf('\t'))]; dls = {',',';',sprintf('\t')}; [~,id] = max(cnt); dl = dls{id};
dre = regexprep(dl,'\t','\\t');
spl = @(s) cellfun(@(c) strtrim(strrep(regexprep(c,'^"(.*)"$','$1'),'""','"')),regexp(s,['("(?:[^"]|"")*"|[^' dre ']*)'],'match','emptymatch'),'UniformOutput',false);
if dl == ';', num = @(s) str2double(strrep(s,',','.')); else, num = @(s) str2double(s); end   % ';' files may use decimal commas
H = lower(spl(L{1})); col = @(nm) find(ismember(H,nm),1);
D = struct('name',{},'prop',{},'val',{},'sd',{},'n',{},'unit',{},'src',{}); info = struct('warnings',{{}},'estimated',{{}},'notGiven',{{}});
iP = col({'property'}); iV = col({'value','mean'});
if ~isempty(iP) && ~isempty(iV)                                     % long layout
    iM = col({'material','name'}); iE = col({'environment','env','condition'}); iS = col({'sd','stdev','std'}); iC = col({'cov','cv','cv(%)','cov(%)'});
    iN = col({'n','no. specimens','specimens'}); iU = col({'unit','units'}); iR = col({'source','reference'});
    if isempty(iM), error('importMaterialCSV:format','Long layout: a column ''material'' (or ''name'') is needed.'); end
    for r = 2:numel(L)
        f = spl(L{r}); g = @(i) getf(f,i);
        nm = g(iM); if ~isempty(iE) && ~isempty(g(iE)), nm = sprintf('%s (%s)',nm,g(iE)); end
        p = canonProp(g(iP)); if isempty(p), info.warnings{end+1} = sprintf('unknown property ''%s'' ignored',g(iP)); continue; end
        D(end+1) = struct('name',nm,'prop',p,'val',num(g(iV)),'sd',numOr(g(iS)),'n',numOr(g(iN)),'unit',g(iU),'src',g(iR)); %#ok<AGROW>
        if ~isempty(iC) && ~isempty(g(iC)), D(end).sd = num(g(iC))/100*D(end).val; end
    end
else                                                                % wide layout
    iM = col({'name','material'}); iE = col({'environment','env','condition'}); iR = col({'source','reference'});
    if isempty(iM), error('importMaterialCSV:format','The header needs ''property'' and ''value'' (long layout) or a ''name'' column (wide layout).'); end
    for r = 2:numel(L)
        f = spl(L{r}); g = @(i) getf(f,i); nm = g(iM); if ~isempty(iE) && ~isempty(g(iE)), nm = sprintf('%s (%s)',nm,g(iE)); end
        for c = 1:numel(H)
            un = regexp(H{c},'\[(.*)\]','tokens','once'); base = strtrim(regexprep(H{c},'\[.*\]',''));
            if any(endsWith(base,{'_sd','_cov','_n'})) || isempty(canonProp(base)) || isempty(g(c)), continue; end
            u = ''; if ~isempty(un), u = un{1}; end
            v = num(g(c)); sdv = numOr(g(col({[base '_sd']}))); cvv = numOr(g(col({[base '_cov']}))); if ~isnan(cvv), sdv = cvv/100*v; end
            D(end+1) = struct('name',nm,'prop',canonProp(base),'val',v,'sd',sdv,'n',numOr(g(col({[base '_n']}))),'unit',u,'src',g(iR)); %#ok<AGROW>
        end
    end
end
names = unique({D.name},'stable'); rows = cell(numel(names),26); sm = {}; sp = {}; sv = []; ss = []; sn = []; sr = {};
for m = 1:numel(names)
    Dm = D(strcmp({D.name},names{m})); v = NaN(1,25); srcM = ''; k1 = find(~cellfun(@isempty,{Dm.src}),1); if ~isempty(k1), srcM = Dm(k1).src; end
    for q = 1:numel(Dm)
        j = find(strcmp(P,Dm(q).prop)); [fa,off] = unitFactor(cls{j},Dm(q).unit);
        if ~isfinite(Dm(q).val), error('importMaterialCSV:value','%s: %s is not a number.',names{m},Dm(q).prop); end
        if ~isnan(v(j)), info.warnings{end+1} = sprintf('%s: %s given twice, the last value is used',names{m},P{j}); end
        v(j) = Dm(q).val*fa + off; sdv = Dm(q).sd*fa;
        if sdv < 0, error('importMaterialCSV:value','%s: the SD of %s is negative.',names{m},P{j}); end
        if sdv/abs(v(j)) > 0.2, info.warnings{end+1} = sprintf('%s: CoV of %s is %.0f %% (above 20 %%)',names{m},P{j},100*sdv/abs(v(j))); end
        src = Dm(q).src; if isempty(src), src = srcM; end
        sm{end+1,1} = names{m}; sp{end+1,1} = P{j}; sv(end+1,1) = v(j); ss(end+1,1) = sdv; sn(end+1,1) = Dm(q).n; sr{end+1,1} = src; %#ok<AGROW>
    end
    req = 1:9; miss = P(req(isnan(v(req))));
    if ~isempty(miss), error('importMaterialCSV:missing','%s: missing %s (needed: E1 E2 G12 nu12 Xt Xc Yt Yc S).',names{m},strjoin(miss,', ')); end
    if any(v([1:3 5:9]) <= 0), error('importMaterialCSV:value','%s: moduli and strengths must be positive.',names{m}); end
    if ~(v(4) >= 0 && v(4) < sqrt(v(1)/v(2))), error('importMaterialCSV:value','%s: nu12 = %g is outside 0 ... sqrt(E1/E2) = %.3g.',names{m},v(4),sqrt(v(1)/v(2))); end
    if isnan(v(20)), v(20) = v(3); info.estimated{end+1} = 'G13'; end                      % library convention: G13 = G12
    if isnan(v(21)), v(21) = v(2)/2.8; info.estimated{end+1} = 'G23'; end                 % G23 = E2 / 2.8 (nu23 = 0.4)
    z = isnan(v); z(24:25) = false; info.notGiven = [info.notGiven P(z)]; v(isnan(v)) = 0;   % no shear law given = linear, not reported
    if xor(v(24) > 0,v(25) > 1), error('importMaterialCSV:value','%s: the shear law needs K12 > 0 and n12 > 1 together (or neither).',names{m}); end
    rows(m,:) = [names(m) num2cell(v)];
end
info.estimated = unique(info.estimated,'stable'); info.notGiven = unique(info.notGiven,'stable');
stats = table(sm,sp,sv,ss,sn,sr,'VariableNames',{'material','property','mean','sd','n','source'});

    function c = canonProp(p)
        k = regexprep(lower(strtrim(p)),'[^a-z0-9]','');
        if isfield(alias,k), c = alias.(k); else, c = ''; end
    end
    function v = numOr(s), if isempty(s), v = NaN; else, v = num(s); end, end
    function s = getf(f,i), if isempty(i) || i > numel(f), s = ''; else, s = f{i}; end, end
end
