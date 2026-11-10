function row = t3Cov(J,r,s,k)
% Module: plate (private)  |  used by: plateT3B
% covariant shear row (1 x 15) at (r,s): k = 1: gamma_r = w,r + x_r bx + y_r by; k = 2: gamma_s
dN = [-1 1 0; -1 0 1]; N = [1 - r - s, r, s]; row = zeros(1,15);
row(3:5:15) = dN(k,:); row(4:5:15) = J(k,1)*N; row(5:5:15) = J(k,2)*N;
end
