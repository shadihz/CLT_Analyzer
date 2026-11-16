function s = libSummary(r)
% Module: materials (public)  |  used by: <GUI>
% one-line description of a library row (cell array row of 26 entries)
s = sprintf(['E1=%g E2=%g G12=%g GPa (G13=%g, G23=%g), nu12=%g | Xt/Xc=%g/%g, Yt/Yc=%g/%g, S=%g MPa | ' ...
    'a1/a2=%g/%g 1e-6/K, b1/b2=%g/%g | Tg0=%g C, rho=%g kg/m3, Zt=%g, ILSS=%g MPa, GIc=%g, GIIc=%g J/m2.  %s'], ...
    r{3},r{4},r{5},r{22},r{23},r{6},r{7},r{8},r{9},r{10},r{11},r{12},r{13},r{14},r{15},r{16},r{17},r{18},r{19},r{20},r{21},r{24});
if r{25} > 0, s = sprintf('CORE: Ez = %g GPa, cell size %g mm.  %s',r{25},r{26},s); end
if startsWith(r{24},'typical, unsourced'), s = ['[typical, unsourced] ' s]; end   % roadmap X68
end
