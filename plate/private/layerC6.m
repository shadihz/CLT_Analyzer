function C = layerC6(R,L,k)
% Module: plate (private)  |  used by: shear3D
% 3-D stiffness [x y z yz xz xy] in MPa of layer k turned by its angle (roadmap X92). The library has no E3, nu13, nu23: E3 = E2
% (a sandwich core, Ez > 0: E3 = Ez), nu13 = nu23 = nu12 (Pagano's convention; the 3-D bending deflection moves <= 0.42 % at
% side / h = 4 for nu23 0.25 -> 0.45 or E3 = E2 / 2, plan X92).
Me = R.Me; i = L.mat(k); E1 = Me.E1(i); E2 = Me.E2(i); n = Me.nu12(i); E3 = E2; if Me.Ez(i) > 0, E3 = Me.Ez(i); end
Sm = zeros(6); Sm(1:3,1:3) = [1/E1 -n/E1 -n/E1; -n/E1 1/E2 -n/E2; -n/E1 -n/E2 1/E3]; Sm(4,4) = 1/Me.G23(i); Sm(5,5) = 1/Me.G13(i); Sm(6,6) = 1/Me.G12(i);
m = cosd(R.th(k)); s = sind(R.th(k));
T = [m^2 s^2 0 0 0 -2*m*s; s^2 m^2 0 0 0 2*m*s; 0 0 1 0 0 0; 0 0 0 m s 0; 0 0 0 -s m 0; m*s -m*s 0 0 0 m^2 - s^2];
C = 1e3*T/Sm*T';
end
