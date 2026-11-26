function C = paganoC6(th)
% groups DX, DZ (roadmap X85 / X89): 3-D stiffness [x y z yz xz xy] of Pagano's ply (E_L 25, E_T 1, G_LT 0.5, G_TT 0.2, nu 0.25, in GPa x 1e3 = MPa) turned by th about z
Sm = zeros(6); Sm(1:3,1:3) = [1/25 -0.01 -0.01; -0.01 1 -0.25; -0.01 -0.25 1]; Sm(4,4) = 1/0.2; Sm(5,5) = 1/0.5; Sm(6,6) = 1/0.5;
m = cosd(th); n = sind(th);
T = [m^2 n^2 0 0 0 -2*m*n; n^2 m^2 0 0 0 2*m*n; 0 0 1 0 0 0; 0 0 0 m n 0; 0 0 0 -n m 0; m*n -m*n 0 0 0 m^2 - n^2];
C = 1e3*T*inv(Sm)*T';
end
