function C = abdFlags(C,A,B,D,tolA,tolB,tolD)
% Module: core (private)  |  used by: classifyLaminate
% B = 0 and orthotropy of A, B, D (16 and 26 terms vanish) within the tolerances
C.Bzero     = all(abs(B(:)) < tolB);
C.A_orth    = abs(A(1,3)) < tolA && abs(A(2,3)) < tolA;
C.B_orth    = abs(B(1,3)) < tolB && abs(B(2,3)) < tolB;
C.D_orth    = abs(D(1,3)) < tolD && abs(D(2,3)) < tolD;
end
