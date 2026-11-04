function lines = modelSummary(model)
% MODELSUMMARY  short text description of a model (for logs, reports and the load message).
% Module: modelio (public)
in = model.inputs; m = model.meta;
ang = cell2mat(in.layers(:,2))'; n = numel(ang);
ver = 'version not recorded'; if isfield(m,'version'), ver = ['version ' m.version]; end   % files saved before F1 have no version
lines = {sprintf('Saved %s with CLT Laminate Analyzer %s, MATLAB %s, format %d',m.saved,ver,m.matlab,m.format); ...
    sprintf('Input hash (SHA-256): %s',m.hash); ...
    sprintf('Materials: %d | layers: %d | layup [%s]',size(in.materials,1),n,strjoin(arrayfun(@(x) sprintf('%g',x),ang,'UniformOutput',false),'/')); ...
    sprintf('Loads N,M = [%s]',strjoin(arrayfun(@(x) sprintf('%g',x),in.loads,'UniformOutput',false),' ')); ...
    sprintf('Environment: %s (T = %g C, Tsf = %g C, moisture = %g %%)',ternary(in.env.on,'ON','off'),in.env.T,in.env.Tsf,in.env.Mc); ...
    sprintf('Plate %g x %g mm, mesh %d x %d, %d constraint rows',in.plate.a,in.plate.b,in.plate.nx,in.plate.ny,size(in.constraints,1))};
if isfield(model,'results') && isfield(model.results,'lam') && ~isempty(model.results.lam)
    r = model.results.lam; lines{end+1} = sprintf('Key results: Ex = %.5g, Ey = %.5g, Gxy = %.5g MPa, nuxy = %.4g, h = %.4g mm, max failure index = %.4g',r.Ex,r.Ey,r.Gxy,r.nuxy,r.h,max(r.maxFI));
end
if isfield(model,'results') && isfield(model.results,'plate') && ~isempty(model.results.plate)
    r = model.results.plate; lines{end+1} = sprintf('Plate: max |w| = %.5g mm, max failure index = %.4g',r.wmax,r.FImax);
end
if ~isempty(model.notes), lines{end+1} = ['Note: ' model.notes]; end
end
