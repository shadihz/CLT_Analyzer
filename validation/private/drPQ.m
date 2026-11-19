function PQ = drPQ(P,m)
% plateSolveQ input of a plateSolve input P on the general mesh m (group DR, roadmap X44): same loads, supports, law and solver options
PQ = struct('mesh',m,'ABD',P.ABD,'As',P.As,'cons',P.cons,'press',P.press,'pts',P.pts,'lines',P.lines,'stab',P.stab);
for f = {'sec','nlin','analysis','trans','I'}, if isfield(P,f{1}), PQ.(f{1}) = P.(f{1}); end, end
end
