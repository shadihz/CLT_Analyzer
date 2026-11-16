function [Me,mrow,info] = inSituEnv(Me,L,mrow,H)
% Module: core (private)  |  used by: cltAnalyze
% in-situ strengths (H.insitu, roadmap X56): every ply whose material has the in-situ flag (a unidirectional ply with measured GIc /
% GIIc) gets its own row appended to the environment-adjusted set Me with the Yt and S of inSituStrength (beta = Me.beta12), and the
% ply-surface rows mrow of that ply point to it; the material rows themselves (indexed by L.mat) do not change, so every failCalc
% caller sees the in-situ values. info.Yt, info.S per ply (the values used), info.why per ply (why a ply keeps its own values).
info = []; if ~(isfield(H,'insitu') && H.insitu), return; end
n = numel(L.t); nm = numel(Me.E1); ok = false(n,1); fl = @(f) isfield(Me,f);
if fl('insitu'), ok = Me.insitu(L.mat(:)) == 1; end
info.why = repmat({'in-situ'},n,1); info.why(~ok) = {'unidirectional values (no in-situ data: not a unidirectional ply with measured toughness GIc / GIIc)'};
Mx = Me; Mx.GIc(Mx.GIc <= 0) = 1; Mx.GIIc(Mx.GIIc <= 0) = 1;   % plies without data are computed but not used (inSituStrength needs GIc > 0)
be = zeros(nm,1); if fl('beta12'), be = Me.beta12(:); end
O = inSituStrength(Mx,L,be); info.Yt = Me.Yt(L.mat(:)); info.S = Me.S(L.mat(:)); info.Yt(ok) = O.Yt(ok); info.S(ok) = O.S(ok);
Me = appendRows(Me,L.mat(ok));                                          % one row per in-situ ply (copies of its material)
Me.Yt(nm + 1:end) = O.Yt(ok); Me.S(nm + 1:end) = O.S(ok);
k = find(ok); for j = 1:numel(k), mrow(2*k(j) - 1:2*k(j)) = nm + j; end
end
