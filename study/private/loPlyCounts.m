function Nl = loPlyCounts(opt)
% Module: study (private)  |  used by: layupOptimise
% total ply counts to search: the range opt.plies in steps of 4 (minplies), else the one count; multiples of 4 (symmetric laminate
% of 2-ply stacks)
if strcmp(opt.objective,'minplies')
    if any(mod(opt.plies,4)), error('layupOptimise:input','Plies must be multiples of 4 (symmetric laminate of 2-ply stacks).'); end
    Nl = opt.plies(1):4:opt.plies(end);
else
    Nl = opt.plies(1); if mod(Nl,4) || Nl < 4, error('layupOptimise:input','The number of plies must be a multiple of 4 (symmetric laminate of 2-ply stacks).'); end
end
end
