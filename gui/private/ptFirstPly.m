function o = ptFirstPly(c,Res,Rec,sm,is)
% PTFIRSTPLY  first-ply failure load: from the load history (nonlinear response) or the strength ratio (old GUI ptFirstPly).
% Module: gui (private)  |  used by: modelPlateText
o = {};
if (isfield(Res,'nl') || isfield(Res,'secant')) && ~isempty(c.ff)        % nonlinear: a scaled strength ratio would be wrong
    if isfinite(c.ff.lambda)
        o{end+1} = sprintf('  first-ply failure at load factor %.3f (%.0f %% of the applied load), from the load history because the response is nonlinear%s', ...
            c.ff.lambda,100*c.ff.lambda,ternary(c.ff.exact,'',' (extrapolated below the first load step: use more load steps)'));
    else
        o{end+1} = sprintf('  no first-ply failure up to the applied load (largest failure index %.3f at the full load)',c.ff.FIfull);
    end
elseif isfinite(sm)
    o{end+1} = sprintf('  min strength ratio SR = %.3f (all loads scaled together, valid for the linear analysis) at (x=%.1f, y=%.1f)',sm,Rec.xc(is),Rec.yc(is));
end
end
