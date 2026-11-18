function S = blNavierS(ABD,As,al,be)
% 5 x 5 stiffness of the Navier term (al, be) of the antisymmetric cross-ply plate with SS1 supports, unknowns [U V W X Y] (FSDT, Reddy)
A = ABD(1:3,1:3); B = ABD(1:3,4:6); D = ABD(4:6,4:6);
S = [A(1,1)*al^2 + A(3,3)*be^2, (A(1,2) + A(3,3))*al*be, 0, B(1,1)*al^2 + B(3,3)*be^2, (B(1,2) + B(3,3))*al*be;
     0, A(3,3)*al^2 + A(2,2)*be^2, 0, (B(1,2) + B(3,3))*al*be, B(3,3)*al^2 + B(2,2)*be^2;
     0, 0, As(1,1)*al^2 + As(2,2)*be^2, As(1,1)*al, As(2,2)*be;
     0, 0, 0, D(1,1)*al^2 + D(3,3)*be^2 + As(1,1), (D(1,2) + D(3,3))*al*be;
     0, 0, 0, 0, D(3,3)*al^2 + D(2,2)*be^2 + As(2,2)];
S = triu(S) + triu(S,1)';
end
