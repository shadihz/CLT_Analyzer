function ok = pmcFastOk(P,M,H,F,R0,strOrLoad,o)
% Module: study (private)  |  used by: plateMonteCarlo
% true when the fast path is exact: only strengths and the load scale random, linear static (no large deflection, no nonlinear
% shear), no self-weight, no hygrothermal load, one material row per material (no in-situ rows), criterion not the mechanism-based one
lin = ~(isfield(P,'nlin') && P.nlin.on) && ~isfield(P,'sec') && ~isfield(P,'grav');   % self-weight (X105) does not scale with the load
ok = strcmp(o.path,'auto') && all(strOrLoad) && lin && ~any(P.NM) && ~H.on && numel(R0.Me.Xt) == numel(M.name) && F.crit ~= 6;
end
