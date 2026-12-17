function G = ddGrid(M,N,F,step,h)
% DDGRID  worst-case strength ratio of every double-double [+-Phi/+-Psi] on a grid (LamSearch DD, Minak DD slide 28).
%   Phi, Psi = 0:step:90 with Phi <= Psi (the map is symmetric); load cases N (rows [Nx Ny Nxy], N/mm) on thickness h (mm).
%   G rows [Phi Psi Rmin case]: the smallest ratio over the load cases and the case that gives it. Validation helper of plan DD.
v = 0:step:90; [P,Q] = meshgrid(v); keep = P <= Q; P = P(keep); Q = Q(keep); G = [P Q zeros(numel(P),2)];
for k = 1:numel(P)
    [G(k,3),G(k,4)] = min(lamR(M,[P(k) -P(k) Q(k) -Q(k)],[1 1 1 1]/4,N,F,h));
end
end
