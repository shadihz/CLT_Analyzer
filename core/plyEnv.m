function H = plyEnv(H,L)
% PLYENV  environment struct for a laminate whose materials were re-indexed one row per ply (Lp.mat = 1:n): per-material
% entries (the conductivities k3) follow the plies of L. Without it, cltAnalyze refused k3 with a gradient on that path
% (found in plan W2b S2, rows AU5, AU6).
% Module: core (public)  |  used by: cltSecant, progressiveFailure, puckDamage
if isfield(H,'k3') && ~isempty(H.k3), H.k3 = reshape(H.k3(L.mat(:)),[],1); end
end
