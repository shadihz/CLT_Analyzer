function w = blNavier(ABD,As,a,q,mmax)
% Navier series of the antisymmetric cross-ply square plate with SS1 supports under uniform load (FSDT, Reddy): centre deflection
w = 0;
for m = 1:2:mmax
    for n = 1:2:mmax
        al = m*pi/a; be = n*pi/a; qmn = 16*q/(pi^2*m*n);
        c = blNavierS(ABD,As,al,be)\[0; 0; qmn; 0; 0]; w = w + c(3)*sin(m*pi/2)*sin(n*pi/2);
    end
end
end
