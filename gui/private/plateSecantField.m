function v = plateSecantField(Res,k,E)
% PLATESECANTFIELD  shear secant ratio G12s/G12 of layer k (k = 0: smallest over the layers); 1 for a linear result, NaN in removed
% elements (old GUI elemSecant, option 7).
% Module: gui (private)  |  used by: plateElemField
v = ones(E,1); if ~isfield(Res,'secant'), return; end
r = Res.secant.ratio; if k == 0, v = min(r,[],2); else, v = r(:,k); end
v(~Res.active(:)) = NaN;
end
