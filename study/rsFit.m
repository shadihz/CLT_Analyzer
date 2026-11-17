function S = rsFit(X,y,model)
% RSFIT  least-squares response surface in coded units (roadmap X29).
%   S = rsFit(X,y,model)  X: runs x k coded factor levels, y: responses; model 'linear', 'interaction' (+ all two-factor products),
%   'quadratic' (+ squares) or 'full' (all products of distinct factors, for two-level designs).
%   S: terms ('Intercept', 'A', 'AB', 'A^2', ...), b, X (model matrix), yhat, R2, R2adj, PRESS and R2pred (PRESS from the hat matrix;
%   NaN when a run has leverage 1), predict (handle of coded points, rows), effects (2 b of the non-constant terms when every level is
%   -1 or +1: the factorial effects of Yates; else []), and for 'quadratic' the stationary point xs (coded) and its kind ('maximum',
%   'minimum', 'saddle'). Refused when the design cannot estimate the model (rank below the number of terms).
% Module: study (public)  |  used by: doeStudy, <GUI>, validation
%   Steps (study/private): rsTerms, rsStationary.
y = y(:); n = numel(y);
if size(X,1) ~= n, error('rsFit:size','%d runs but %d responses.',size(X,1),n); end
[A,S.terms] = rsTerms(X,model); p = size(A,2);
if rank(A) < p, error('rsFit:rank','The design cannot estimate the %s model (%d terms, rank %d).',model,p,rank(A)); end
S.b = A\y; S.X = A; S.yhat = A*S.b; r = y - S.yhat; sst = sum((y - mean(y)).^2);
h = sum((A/(A'*A)).*A,2); h(h > 1 - 1e-10) = NaN;                 % leverage 1: that run cannot be predicted without itself
S.R2 = 1 - sum(r.^2)/sst; S.R2adj = 1 - (1 - S.R2)*(n - 1)/(n - p); if n == p, S.R2adj = NaN; end   % no residual degree of freedom
S.PRESS = sum((r./(1 - h)).^2); S.R2pred = 1 - S.PRESS/sst;
if sst <= n*(1e-12*max(abs(y)))^2, [S.R2,S.R2adj,S.R2pred] = deal(NaN); end   % the response does not vary: the R2 would fit round-off
S.predict = @(Xn) rsTerms(Xn,model)*S.b;
S.effects = []; if all(abs(X(:)) == 1), S.effects = 2*S.b(2:end); end
if strcmp(model,'quadratic'), [S.xs,S.kind] = rsStationary(S.b,size(X,2)); end
end
