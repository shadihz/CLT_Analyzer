function w = cylBendFSDT(D,K,S)
% FSDT counterpart of cylBend3D: symmetric laminate strip (bending stiffness D 3 x 3 incl. D16, transverse shear stiffness K 2 x 2),
% pinned at x = 0 and S, pressure sin(pi x/S); w = W sin, phi_x = Px cos, phi_y = Py cos (kappa_y = 0):
% Mx,x - Qx = 0, Mxy,x - Qy = 0, Qx,x + q = 0  ->  3 x 3 system for [Px Py W]; w = |W| (roadmap X85, group DX)
p = pi/S;
M = [-p^2*D(1,1) - K(1,1), -p^2*D(1,3) - K(1,2), -p*K(1,1);
     -p^2*D(1,3) - K(1,2), -p^2*D(3,3) - K(2,2), -p*K(1,2);
      p*K(1,1),             p*K(1,2),             p^2*K(1,1)];
x = M\[0; 0; 1]; w = abs(x(3));
end
