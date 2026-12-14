function o = ptLarge(c,Res)
% PTLARGE  large-deflection block: steps, iterations, deflection against the linear solution, load-deflection points, imperfection
% (old GUI ptResponse, large-deflection branch).
% Module: gui (private)  |  used by: ptResponse
wn = max(abs(Res.w(:))); o = {''};
o{end+1} = sprintf('*** LARGE-DEFLECTION ANALYSIS (%s): %d load steps, at most %d Newton iterations per step. max |w| = %.4g mm = %.2g x thickness; the LINEAR solution would give %.4g mm (%.0f %% too large). ***', ...
    ternary(isfield(Res.mesh,'green'),'Green-Lagrange membrane strain','von Karman'),Res.nl.steps,Res.nl.maxIter,wn,wn/c.R.h,abs(Res.nl.lambda(end))*max(abs(c.resLin.w(:))),c.lin.overActual);
[~,ln] = nlPathText(Res.nl); o = [o ln];   % arc-length path (X91): maximum, full load reached or not
ks = unique(round(linspace(2,numel(Res.nl.lambda),min(10,numel(Res.nl.lambda)-1))));
o{end+1} = ['    load factor : max |w| [mm]   ' strjoin(arrayfun(@(k) sprintf('%.2f: %.3g',Res.nl.lambda(k),Res.nl.wmax(k)),ks,'UniformOutput',false),'   ')];
if isfield(Res,'w0'), o{end+1} = sprintf('    initial imperfection (X79): the lowest linear buckling mode, max w0 = %.3g mm; w above is the deflection added to w0, max |w + w0| = %.4g mm.',max(abs(Res.w0(:))),max(abs(Res.w(:) + Res.w0(:)))); end
end
