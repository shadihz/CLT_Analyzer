function lib = inSituColumns(lib,m)
% Module: materials (private)  |  used by: materialLibrary
% columns 31 (shear nonlinearity beta [1e-8/MPa^3] of gamma = tau/G12 + beta tau^3) and 32 (in-situ flag: a unidirectional ply whose
% GIc / GIIc are measured) of the library rows, from sources only (roadmap X56; benchmarks/puck.source.txt). Unidirectional rows
% without a beta source get 0 (linear shear) and say so in the notes.
%   beta: AS4/3501-6 cubic least-squares fit to Soden, Hinton, Kaddour 1998 (validation/benchmarks/soden1998_shear.csv, G12 6.6 GPa,
%   Camanho 2006's method); boron/epoxy Hahn and Tsai 1973 eq. 33 (Narmco 5505, S6666 = 1.53e-14 psi^-3).
%   toughness: AS4/3501-6 220 / 650 J/m^2 (Kaddour et al. 2013, WWFE-III Table 1; Reeder 1992's criterion fits give 77-91 / 541-709),
%   AS4/APC-2 776 / 1202 (Reeder 1992 Table 2, bilinear fit), IM7/8552 the row's own source (Camanho et al.).
lib(:,31:32) = {0};
set = {m.AS4, 1.40150227876901, 220, 650, '; beta: fit to Soden 1998; GIc/GIIc: WWFE-III (Kaddour 2013), Reeder 1992 fits lower (77-91 / 541-709)';
       m.AS4W,1.40150227876901, NaN, NaN, '; beta: fit to Soden 1998 (as the Daniel & Ishai row)';
       m.B,   4.66803906813554, NaN, NaN, '; beta: Hahn and Tsai 1973 (Narmco 5505)';
       m.IM7, 0,                NaN, NaN, '; GIc/GIIc from the same source';
       m.PEEK,0,                776, 1202,'; GIc/GIIc: Reeder 1992 Table 2 (bilinear fit)'};
for k = 1:size(set,1)
    r = strcmp(lib(:,2),set{k,1}); lib{r,31} = set{k,2}; lib{r,24} = [lib{r,24} set{k,5}];
    if ~isnan(set{k,3}), lib(r,20:21) = set(k,3:4); end
end
lib(ismember(lib(:,2),{m.AS4,m.AS4W,m.IM7,m.PEEK}),32) = {1};
ud = ismember(lib(:,1),{'Carbon/epoxy UD','Carbon high-temp / thermoplastic','Glass','Aramid','Boron','Natural fibre'}) & ~contains(lib(:,2),{'fabric','roving','CSM'});
for r = find(ud & cell2mat(lib(:,31)) == 0)', lib{r,24} = [lib{r,24} '; beta unsourced (linear shear)']; end
end
