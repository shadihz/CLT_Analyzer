function [lam,dk] = edPath(R,L)
% Module: validation (private)  |  used by: v_ED, v_EF
% load factors and midspan deflections (towards the chord) of every stored step, starting at 0
lam = R.nl.lambda(:)'; x = R.X(:); if size(R.X,2) == 2 && size(R.X,1) == numel(R.w), x = R.X(:,1); end
im = abs(x - L/2) < 1e-9; dk = [0 cellfun(@(U) mean(U(find(im)*5 - 2)),R.nl.Uhist)];
end
