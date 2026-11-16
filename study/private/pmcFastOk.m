function ok = pmcFastOk(P,M,H,F,R0,strOrLoad,o)
% Module: study (private)  |  used by: plateMonteCarlo
% true when the fast path is exact: only strengths and the load scale random, linear static (no large deflection, no nonlinear
% shear), no hygrothermal load, one material row per material (no in-situ rows), criterion not the mechanism-based one
lin = ~(isfield(P,'nlin') && P.nlin.on) && ~isfield(P,'sec');
ok = strcmp(o.path,'auto') && all(strOrLoad) && lin && ~any(P.NM) && ~H.on && numel(R0.Me.Xt) == numel(M.name) && F.crit ~= 6;
end
