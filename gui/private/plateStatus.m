function [t,kind] = plateStatus(pr,nBad)
% PLATESTATUS  status line after a plate analysis and its colour kind for setStatus (old GUI plStatus texts of solvePlate,
% runTransient, afterEigen, runConvergence).
% Module: gui (private)  |  used by: plateSolveCb
kind = 'ok';
switch pr.kind
    case 'transient'
        tr = pr.Res.trans; t = sprintf('Transient response: peak w = %.4g mm at t = %.4g s (%d steps, %.2f s); stresses shown at the peak. Play shows the history.',tr.wpeak,tr.tpeak,numel(tr.t) - 1,pr.tt);
        return
    case {'modal','buckle'}, t = sprintf('%s analysis done in %.2f s.',pr.kind,pr.tt); return
    case 'convergence',      t = sprintf('Convergence study done in %.1f s.',pr.tt); return
end
Res = pr.Res; t = sprintf('Solved in %.2f s (%d DOF).',Res.tt,Res.nd);
if isfield(Res,'nl')
    t = sprintf('Solved (large deflection, %d load steps) in %.2f s (%d DOF); the linear solution would be %.0f %% too large.',Res.nl.steps,Res.tt,Res.nd,pr.lin.overActual);
elseif pr.lin.level > 0
    t = [t ' ' pr.lin.short]; kind = ternary(pr.lin.level == 1,'warn','error');
end
if nBad > 0, t = sprintf('%s  %d result type(s) NOT VALIDATED: see the end of the report.',t,nBad); end
end
