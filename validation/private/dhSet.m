function [env,bt,x] = dhSet(sz,mu,cv)
% synthetic environments (group DH): sz values per environment at means mu and coefficients of variation cv, normal scores of evenly
% spaced probabilities, three batches dealt in turn (the batches look alike, so they pass the ADK test)
env = {}; bt = []; x = []; cv = cv.*ones(size(sz));
for j = 1:numel(sz)
    z = sqrt(2)*erfinv(2*((1:sz(j))' - 0.5)/sz(j) - 1); env = [env; repmat({sprintf('E%d',j)},sz(j),1)]; %#ok<AGROW>
    bt = [bt; mod((0:sz(j) - 1)',min(3,sz(j))) + 1]; x = [x; mu(j)*(1 + cv(j)*z)]; %#ok<AGROW>
end
end
