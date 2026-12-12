function w = navierBend(ABD,K,a,b)
% Module: validation (private)  |  used by: v_EE
% Navier FSDT of a simply supported rectangular plate (SS-2: u = 0 on x = 0, a; v = 0 on y = 0, b) under the pressure
% sin(pi x/a) sin(pi y/b); exact for cross-ply and antisymmetric angle-ply laminates (A16 = A26 = D16 = D26 = 0, K12 = 0; Reddy,
% Mechanics of laminated plates, SS-2). u = U s c, v = V c s, phi_x = X c s, phi_y = Y s c, w = W s s; w = |W| (roadmap X92)
p = pi/a; q = pi/b; M = zeros(5);
for j = 1:5
    x = zeros(5,1); x(j) = 1; U = x(1); V = x(2); X = x(3); Y = x(4); W = x(5);
    Nc = ABD*[p*U; q*V; 0; 0; 0; q*X + p*Y]; Ns = ABD*[0; 0; -(q*U + p*V); -p*X; -q*Y; 0];   % cos-cos and sin-sin resultants
    M(:,j) = [q*Ns(3) - p*Nc(1); p*Ns(3) - q*Nc(2); p*Ns(4) - q*Nc(6) - K(1,1)*(X + p*W); q*Ns(5) - p*Nc(6) - K(2,2)*(Y + q*W); p*K(1,1)*(X + p*W) + q*K(2,2)*(Y + q*W)];
end
x = M\[0; 0; 0; 0; 1]; w = abs(x(5));
end
