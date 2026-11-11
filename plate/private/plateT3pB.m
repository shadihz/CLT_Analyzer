function [B,Bs,A,N] = plateT3pB(xy,r,s)
% Module: plate (private)  |  used by: t3pElement
% strain-displacement matrices of the MITC3+ plate element (Lee, Lee and Bathe 2014) at the natural point (r,s), xy = 3 x 2 corners:
% 17 DOF = 15 corner DOF [u v w bx by] + the bubble rotations (16 bx, 17 by). B (6 x 17) [eps0; kappa]: membrane constant, curvature
% with the bubble-enriched rotations (Eq. 7). Bs (2 x 17): assumed transverse shear of Eq. 17, tied at the internal points of Table 1,
% (A) (1/6,2/3), (B) (2/3,1/6), (C) (1/6,1/6), (D) (1/3+d,1/3-2d), (E) (1/3-2d,1/3+d), (F) (1/3+d,1/3+d), d = 1/10000 (their choice).
% A element area, N corner shape functions at (r,s)
J = [xy(2,:) - xy(1,:); xy(3,:) - xy(1,:)]; A = det(J)/2; Ji = inv(J);
dh = [-1 1 0; -1 0 1]; d4 = 27*[s*(1 - 2*r - s); r*(1 - r - 2*s)]; N = [1 - r - s, r, s];
dm = Ji*dh; df = Ji*[dh - d4/3, d4];   %#ok<MINV> Ji also maps the shear rows below
ib = [4:5:15 16]; iy = [5:5:15 17]; B = zeros(6,17);
B(1,1:5:15) = dm(1,:); B(2,2:5:15) = dm(2,:); B(3,1:5:15) = dm(2,:); B(3,2:5:15) = dm(1,:);
B(4,ib) = df(1,:); B(5,iy) = df(2,:); B(6,ib) = df(2,:); B(6,iy) = df(1,:);
d = 1e-4; c = @(r,s,k) t3pCov(J,r,s,k);
ch = c(1/3 + d,1/3 + d,1) - c(1/3 + d,1/3 - 2*d,1) - c(1/3 + d,1/3 + d,2) + c(1/3 - 2*d,1/3 + d,2);   % Eq. 16
kc = (c(1/6,1/6,1) + c(1/6,1/6,2))/3;
er = 2/3*(c(2/3,1/6,1) - c(2/3,1/6,2)/2) + kc + ch*(3*s - 1)/3;
es = 2/3*(c(1/6,2/3,2) - c(1/6,2/3,1)/2) + kc + ch*(1 - 3*r)/3;
Bs = Ji*[er; es];   %#ok<MINV>
end
