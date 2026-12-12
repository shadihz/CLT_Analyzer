function w = cylBend3D(C6,t,S)
% Module: plate (public)  |  used by: shear3D, validation (DX, DZ, EE)
% 3-D elasticity of a simply supported laminated strip in cylindrical bending (infinite in y, pinned at x = 0 and S, thickness 1)
% under the pressure sin(pi x/S) on the top face, layers with monoclinic symmetry about z (angle plies; Pagano 1970, J. Compos.
% Mater. 4, 330-343, same transfer-matrix method as paganoExact): C6{k} = 6 x 6 stiffness of layer k in the order [x y z yz xz xy],
% t(k) = thickness / h, bottom first. u = U cos, v = V cos, w = W sin, tau_xz = X cos, tau_yz = Y cos, sigma_z = Z sin (p = pi/S);
% state [U V W X Y Z]' with y' = A y in each layer. w = |W| at mid-thickness (roadmap X85, group DX).
p = pi/S; nl = numel(t); T = eye(6); A = cell(1,nl);
for k = 1:nl
    C = C6{k}; F = inv(C([4 5],[4 5]));                               % [gyz; gxz] = F [tyz; txz]
    dW = [p*C(3,1) p*C(3,6) 0 0 0 1]/C(3,3);                          % W' from sigma_z (ey = 0, gxy = -p V sin)
    Sx = [-p*C(1,1) -p*C(1,6) 0 0 0 0] + C(1,3)*dW; Sxy = [-p*C(6,1) -p*C(6,6) 0 0 0 0] + C(6,3)*dW;
    A{k} = [0 0 -p F(2,2) F(2,1) 0; 0 0 0 F(1,2) F(1,1) 0; dW; -p*Sx; -p*Sxy; 0 0 0 p 0 0];
    T = expm(A{k}*t(k))*T;
end
y0 = [T(4:6,1:3)\[0; 0; -1]; 0; 0; 0];                                % free bottom face, unit pressure on the top face
zs = [0 cumsum(t)]; k = find(zs(2:end) >= 0.5 - 1e-12,1); y = y0;
for j = 1:k-1, y = expm(A{j}*t(j))*y; end
y = expm(A{k}*(0.5 - zs(k)))*y; w = abs(y(3));
end
