function [ABD,As,h] = blCross(N,a,mat,h)
% antisymmetric cross-ply (0/90/...) of N equal layers, material 1 of Ochoa and Reddy (3.7-1): E1/E2 = 25, G12 = G13 = 0.5 E2,
% G23 = 0.2 E2, nu12 = 0.25, E2 = 1, k = 5/6; a/h = 10. Optional mat = [E1 G12 G13 G23] (material 2: [40 0.6 0.6 0.5]) and thickness h
if nargin < 3, mat = [25 0.5 0.5 0.2]; end
if nargin < 4, h = a/10; end
t = h/N; z = -h/2 + (0:N)*t; E1 = mat(1); E2 = 1; n12 = 0.25; G12 = mat(2); G13 = mat(3); G23 = mat(4); n21 = n12*E2/E1; den = 1 - n12*n21;
Q0 = [E1/den n12*E2/den 0; n12*E2/den E2/den 0; 0 0 G12]; A = zeros(3); B = A; Dm = A; Asx = zeros(2);
for k = 1:N
    if mod(k,2), Qk = Q0; Gk = diag([G13 G23]); else, Qk = Q0([2 1 3],[2 1 3]); Gk = diag([G23 G13]); end   % 0 or 90 deg ply; shear [xz yz]
    A = A + Qk*(z(k+1) - z(k)); B = B + Qk*(z(k+1)^2 - z(k)^2)/2; Dm = Dm + Qk*(z(k+1)^3 - z(k)^3)/3; Asx = Asx + 5/6*Gk*(z(k+1) - z(k));
end
ABD = [A B; B Dm]; As = Asx;
end
