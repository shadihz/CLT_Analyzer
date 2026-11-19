function s = pageStress(e,A)
% Module: plate (private)  |  used by: plateNLAssemble, plateNLAssembleQ
% resultants s = e A' row by row (e: Eq x 6 strains); A is one 6 x 6 matrix (the unchanged expression) or Eq pages, one per element (X43)
if size(A,3) == 1, s = e*A'; return; end
s = permute(pagemtimes(A,permute(e,[2 3 1])),[3 1 2]);
end
