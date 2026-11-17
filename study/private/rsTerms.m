function [A,names] = rsTerms(X,model)
% Module: study (private)  |  used by: rsFit
% model matrix and term names: intercept, linear terms, products of distinct factors (pairs; all orders for 'full'), then squares
[n,k] = size(X); L = char('A' + (0:k-1));
switch model
    case 'linear', top = 1;
    case {'interaction','quadratic'}, top = 2;
    case 'full', top = k;
    otherwise, error('rsFit:model','Unknown model ''%s'' (linear, interaction, quadratic, full).',model);
end
A = [ones(n,1) X]; names = [{'Intercept'} num2cell(L)];
for o = 2:min(top,k)
    c = nchoosek(1:k,o);
    for j = 1:size(c,1), A(:,end+1) = prod(X(:,c(j,:)),2); names{end+1} = L(c(j,:)); end %#ok<AGROW>
end
if strcmp(model,'quadratic'), A = [A X.^2]; names = [names strcat(num2cell(L),'^2')]; end
end
