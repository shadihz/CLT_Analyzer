function [sel,L] = poolSelect(E,sel)
% Module: study (private)  |  used by: basisPooled
% environments to pool: start from those whose batches agree; while Levene's test of the normalised data fails (5 %), remove the
% environment whose CV is farthest from the median CV (CMH-17 steps 23-28); L.first / L.final: envs, F, Fmod (modified-CV data), Fcrit
L = struct('first',[],'final',[]);
while numel(sel) >= 2
    [z,zm,g] = poolNorm(E(sel)); [F,Fc] = leveneF(z,g); s = struct('envs',sel,'F',F,'Fmod',leveneF(zm,g),'Fcrit',Fc);
    if isempty(L.first), L.first = s; end
    L.final = s;
    if F <= Fc, return; end
    cv = [E(sel).cv]; [~,i] = max(abs(cv - median(cv))); sel(i) = [];
end
sel = [];                                                                  % fewer than two environments with equal variances
end
