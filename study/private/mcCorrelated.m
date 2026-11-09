function X = mcCorrelated(st,N,dist,par,rv,Lc)
% Module: study (private)  |  used by: monteCarlo
% correlated samples (Gaussian copula with Cholesky factor Lc); a sample with a non-positive normal material property or thickness
% is drawn again as a whole
nr = numel(rv);
pos = strcmp(dist','normal') & ~ismember({rv.kind},{'load','angle'});   % must stay positive
Z = randn(st,N,nr)*Lc; X = mcScores(Z,dist,par); bad = any(X(:,pos) <= 0,2);
while any(bad), Z(bad,:) = randn(st,nnz(bad),nr)*Lc; X(bad,:) = mcScores(Z(bad,:),dist,par); bad = any(X(:,pos) <= 0,2); end
end
