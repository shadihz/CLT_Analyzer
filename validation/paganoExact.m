function sol = paganoExact(lay,S,ba,m,n)
% PAGANOEXACT  3-D elasticity solution of a pinned rectangular laminate under sinusoidal pressure (Pagano, J. Compos. Mater. 4, 1970), by transfer matrices through the thickness.
%   sol = paganoExact(lay,S,ba,m,n)  optional half-wave numbers m, n (default 1, for a Fourier series of other loads); lay = struct array, bottom layer first: t (thickness / h), C (3 x 3 normal stiffness), G44 (yz), G55 (xz), G66 (xy); S = a/h; ba = b/a.
%   h = a load amplitude = 1, so stresses and deflections are normalised as in Pagano's eq. 39 once divided by S^2 (in-plane), S (transverse shear), h S^4/100 (w, with E_T = 1).
%   sol.w(z) deflection amplitude; sol.sig(k,z) = [sx sy txy txz tyz] amplitudes in layer k at z (z from -1/2 to 1/2). Pressure on the top face (z = +1/2).
% Module: validation (public)
if nargin < 4, m = 1; n = 1; end
p = m*pi/S; q = n*pi/(ba*S); nl = numel(lay); T = eye(6); A = cell(1,nl); y = zeros(6,nl+1); zs = [-1/2 -1/2 + cumsum([lay.t])];
for k = 1:nl
    C = lay(k).C; dW = [p*C(1,3) q*C(2,3) 0 0 0 1]/C(3,3);                       % W' from sigma_z
    sx = [-p*C(1,1) -q*C(1,2) 0 0 0 0] + C(1,3)*dW; sy = [-p*C(1,2) -q*C(2,2) 0 0 0 0] + C(2,3)*dW; txy = lay(k).G66*[q p 0 0 0 0];
    A{k} = [0 0 -p 1/lay(k).G55 0 0; 0 0 -q 0 1/lay(k).G44 0; dW; -p*sx + q*txy; p*txy - q*sy; 0 0 0 p q 0];
    T = expm(A{k}*lay(k).t)*T;
end
y(1:3,1) = T(4:6,1:3)\[0;0;-1];                                                   % free bottom face, unit pressure on the top face
for k = 1:nl, y(:,k+1) = expm(A{k}*lay(k).t)*y(:,k); end
sol.w = @(z) abs(state(z,y,A,zs,nl,3)); sol.sig = @(k,z) stress(k,z,y,A,zs,lay,p,q);
end

function v = state(z,y,A,zs,n,i)
k = min(find(z <= zs(2:end) + 1e-12,1),n); s = expm(A{k}*(z - zs(k)))*y(:,k); v = s(i);
end

function s = stress(k,z,y,A,zs,lay,p,q)
Y = expm(A{k}*(z - zs(k)))*y(:,k); C = lay(k).C; dW = (p*C(1,3)*Y(1) + q*C(2,3)*Y(2) + Y(6))/C(3,3);
s = [-p*C(1,1)*Y(1) - q*C(1,2)*Y(2) + C(1,3)*dW, -p*C(1,2)*Y(1) - q*C(2,2)*Y(2) + C(2,3)*dW, lay(k).G66*(q*Y(1) + p*Y(2)), Y(4), Y(5)];
end
