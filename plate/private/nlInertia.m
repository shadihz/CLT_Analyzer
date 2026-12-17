function n = nlInertia(c,U,lam)
% Module: plate (private)  |  used by: nlBranch, nlBracket, nlSwitch
% number of negative eigenvalues of the tangent K of the large-deflection solve at the state (U, lam) (roadmap X102): Sylvester's law
% of inertia on the sparse LDL' factorisation (MA57; D holds 1 x 1 and 2 x 2 pivots). A change between two steps brackets a critical
% point; the sign of det K is the parity of n, whose value would under- or overflow on large meshes
[~,K] = c.res(U,lam); [~,D,~] = ldl((K + K')/2);
a = full(diag(D)); b = full(diag(D,1)); i = find(b);                % 2 x 2 pivot blocks start at the rows i
d2 = a(i).*a(i + 1) - b(i).^2; one = true(size(a)); one([i; i + 1]) = false;
n = nnz(a(one) < 0) + nnz(d2 < 0) + 2*nnz(d2 > 0 & a(i) < 0);
end
