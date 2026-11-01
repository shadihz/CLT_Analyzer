function [V,d] = smallEig(A,B,k)
% Module: plate (private)  |  used by: plateSolve
% k smallest eigenpairs (ascending) of A v = d B v ; A, B symmetric positive definite
n = size(A,1); k = min(k,n);
if n > 1500
    try
        opts.tol = 1e-8; opts.maxit = 800;
        [V,D] = eigs(A,B,k,0,opts); d = real(diag(D)); [d,ix] = sort(d); V = V(:,ix); return
    catch
    end
end
[V,D] = eig(full(A),full(B)); d = real(diag(D)); [d,ix] = sort(d);
V = V(:,ix(1:k)); d = d(1:k);
end
