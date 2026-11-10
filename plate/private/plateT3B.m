function [B,Bs,A,N] = plateT3B(xy,r,s)
% Module: plate (private)  |  used by: t3Element, plateT3Strain
% strain-displacement matrices of the 3-node MITC3 plate element at the natural point (r,s), xy = 3 x 2 corner coordinates: B (6 x 15)
% [eps0; kappa], constant; Bs (2 x 15) transverse shear tied as in Lee and Bathe 2004 (Eq. 25): e_rt = e_rt(1) + c s,
% e_st = e_st(2) - c r, c = e_st(2) - e_rt(1) - e_st(3) + e_rt(3), tying points (1) = (1/2,0), (2) = (0,1/2), (3) = (1/2,1/2);
% mapped with the inverse Jacobian. A element area, N shape functions at (r,s)
J = [xy(2,:) - xy(1,:); xy(3,:) - xy(1,:)]; A = det(J)/2; Ji = inv(J);
d = Ji*[-1 1 0; -1 0 1]; Nx = d(1,:); Ny = d(2,:); N = [1 - r - s, r, s];
B = zeros(6,15); B(1,1:5:15) = Nx; B(2,2:5:15) = Ny; B(3,1:5:15) = Ny; B(3,2:5:15) = Nx;
B(4,4:5:15) = Nx; B(5,5:5:15) = Ny; B(6,4:5:15) = Ny; B(6,5:5:15) = Nx;
e1 = t3Cov(J,.5,0,1); e2 = t3Cov(J,0,.5,2); c = e2 - e1 - t3Cov(J,.5,.5,2) + t3Cov(J,.5,.5,1);
Bs = Ji*[e1 + c*s; e2 - c*r];   %#ok<MINV> Ji also maps the gradients above
end
