function Rs = plateAtStep(Res,lam,by)
% PLATEATSTEP  a large-deflection result at load factor lam, linear between the solved load steps (roadmap C3).
%   Rs = plateAtStep(Res,lam)  Res from plateSolve / plateSolveQ with the large-deflection analysis; lam is kept within 0 and the last step.
%   On an arc-length path that turns back (roadmap X91) lam is looked up on the first rising part, up to the first load maximum.
%   Rs = plateAtStep(Res,k,'step')  the stored step k instead (0 = the undeformed state; any path, also past a load maximum).
%   Rs is Res with u, v, w, bx, by of that load; the other fields (stresses, failure) still belong to the full load.
% Module: plate (public)  |  used by: <GUI>, validation
if isfield(Res,'trans')                            % transient result (roadmap E7): lam is the time [s]; the saved states start at t = 0
    lamS = Res.trans.ts(:); Uk = [Res.trans.Uhist{:}];
elseif ~isfield(Res,'nl') || ~isfield(Res.nl,'Uhist') || isempty(Res.nl.Uhist)
    error('plateAtStep:noHistory','This result has no stored load steps: solve it again with the large-deflection analysis.');
else
    lamS = Res.nl.lambda(:); Uk = [zeros(numel(Res.nl.Uhist{1}),1), Res.nl.Uhist{:}];
end
if nargin > 2                                     % by = 'step'
    U = Uk(:,min(max(round(lam),0),size(Uk,2) - 1) + 1);
else
    n = find(diff(lamS) < 0,1); if ~isempty(n), lamS = lamS(1:n); end   % first rising part
    lam = min(max(lam,0),lamS(end));
    i = find(lamS <= lam,1,'last');
    if i == numel(lamS), U = Uk(:,i); else, t = (lam - lamS(i))/(lamS(i + 1) - lamS(i)); U = (1 - t)*Uk(:,i) + t*Uk(:,i + 1); end
end
Rs = Res; sz = size(Res.w); f = {'u','v','w','bx','by'};
for k = 1:5
    v = reshape(U(k:5:end),sz); v(isnan(Res.(f{k}))) = NaN; Rs.(f{k}) = v;   % nodes without material stay NaN
end
end
