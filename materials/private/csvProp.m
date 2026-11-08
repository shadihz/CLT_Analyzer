function c = csvProp(p)
% Module: materials (private)  |  used by: csvLong, csvWide
% material property of a CSV property / column name ('' = unknown): the schema names (any case, punctuation ignored) and aliases
persistent map
if isempty(map)
    alias = {'e1t','E1';'e2t','E2';'g12s','G12';'nu12t','nu12';'v12','nu12';'f1tu','Xt';'f1cu','Xc';'f2tu','Yt';'f2cu','Yc';'f12su','S';
        's12','S';'alpha1','a1';'cte1','a1';'alpha2','a2';'cte2','a2';'beta1','b1';'beta2','b2';'tg','Tg0';'density','rho';'f3tu','Zt';
        'sbs','ILSS';'g1c','GIc';'g2c','GIIc';'rok','K12';'ron','n12'};
    P = {materialSchema().prop};
    map = containers.Map([regexprep(lower(P),'[^a-z0-9]','') alias(:,1)'],[P alias(:,2)']);
end
k = regexprep(lower(strtrim(p)),'[^a-z0-9]','');
if isKey(map,k), c = map(k); else, c = ''; end
end
