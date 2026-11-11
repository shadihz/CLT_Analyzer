function row = t3pCov(J,r,s,k)
% Module: plate (private)  |  used by: plateT3pB
% covariant shear row (1 x 17) of the MITC3+ element at (r,s): k = 1: gamma_r = w,r + x_r bx + y_r by; k = 2: gamma_s. w linear; the
% rotations use f_i = h_i - f4/3 and the bubble f4 = 27 r s (1 - r - s) (Lee, Lee and Bathe 2014, Eq. 7); DOF 16, 17 = bubble bx, by
dN = [-1 1 0; -1 0 1]; f4 = 27*r*s*(1 - r - s); F = [[1 - r - s, r, s] - f4/3, f4]; row = zeros(1,17);
row(3:5:15) = dN(k,:); row([4:5:15 16]) = J(k,1)*F; row([5:5:15 17]) = J(k,2)*F;
end
