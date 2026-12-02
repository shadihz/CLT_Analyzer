function Tz = gradientTemps(H,M,L)
% GRADIENTTEMPS  interface temperatures (bottom to top) of a through-thickness gradient H.dTz: steady conduction through the plies
% in series, ply resistance t / k3 (H.k3 one per material row of M; empty = equal conductivities). k3 and t are used as columns
% (a row k3 gave an n x n matrix before plan W2b S2, row AU7).
% Module: core (private)  |  used by: cltAnalyze
rr = L.t(:);
if isfield(H,'k3') && ~isempty(H.k3)
    if numel(H.k3) ~= numel(M.E1), error('cltAnalyze:k3','Give one conductivity k3 per material (%d), not %d.',numel(M.E1),numel(H.k3)); end
    k3 = H.k3(:); rr = rr./k3(L.mat(:));
end
Tz = H.T + H.dTz*[0; cumsum(rr)]/sum(rr);
end
