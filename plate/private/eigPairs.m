function [V,d] = eigPairs(A,B,k,which)
% Module: plate (private)  |  used by: plateSolve, plateNewmark
% k eigenpairs of A v = d B v (A, B symmetric, B positive definite): which = 'largest' (descending) or 'smallest' (ascending);
% iterative (eigs) above 1500 unknowns, dense eig otherwise or when eigs fails
n = size(A,1); k = min(k,n); big = strcmp(which,'largest'); dirn = 'ascend'; if big, dirn = 'descend'; end
if n > 1500
    try
        opts.tol = 1e-8; opts.maxit = 800; sig = 0; if big, sig = 'largestreal'; end
        [V,D] = eigs(A,B,k,sig,opts); d = real(diag(D)); [d,ix] = sort(d,dirn); V = V(:,ix); return
    catch
    end
end
[V,D] = eig(full(A),full(B)); d = real(diag(D)); [d,ix] = sort(d,dirn);
V = V(:,ix(1:k)); d = d(1:k);
end
