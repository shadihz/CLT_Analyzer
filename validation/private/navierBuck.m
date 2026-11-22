function [N,mn] = navierBuck(ABD,As,a,b,mmax)
% Module: validation (private)  |  used by: v_DX (roadmap X85)
% Navier FSDT buckling load of the simply supported (hard: w = phi_t = 0, M_n = 0) specially orthotropic a x b plate under uniaxial
% compression Nx (D16 = D26 = 0, B = 0): w = W sin(al x) sin(be y), phi_x = X cos sin, phi_y = Y sin cos; per (m, n) the 3 x 3
% stiffness S, N = (S11 - S1r S_rr^-1 Sr1)/al^2 (Schur complement of the rotation DOFs); smallest over m, n = 1..mmax.
D = ABD(4:6,4:6); A55 = As(1,1); A44 = As(2,2); N = Inf; mn = [0 0];
for m = 1:mmax
    for n = 1:mmax
        al = m*pi/a; be = n*pi/b;
        S = [A55*al^2 + A44*be^2, A55*al, A44*be;
             A55*al, D(1,1)*al^2 + D(3,3)*be^2 + A55, (D(1,2) + D(3,3))*al*be;
             A44*be, (D(1,2) + D(3,3))*al*be, D(3,3)*al^2 + D(2,2)*be^2 + A44];
        Nm = (S(1,1) - S(1,2:3)*(S(2:3,2:3)\S(2:3,1)))/al^2;
        if Nm < N, N = Nm; mn = [m n]; end
    end
end
end
