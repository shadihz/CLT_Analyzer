function s = rztNavier(R,L,a,b,q0,m,n)
% RZTNAVIER  closed-form refined zigzag (RZT) solution of a simply supported plate under the sine load q0 sin(m pi x/a) sin(n pi y/b) (roadmap D5).
%   s = rztNavier(R,L,a,b,q0)          one half wave in each direction (m = n = 1)
%   s = rztNavier(R,L,a,b,q0,m,n)
%   Valid for plies with Qbar16 = Qbar26 = 0 (cross-ply laminates, sandwiches with orthotropic or isotropic layers) and hard simple
%   supports on all four edges. R from cltAnalyze, L from makeLaminate, a, b [mm], q0 [MPa].
%   s.d     amplitudes [u v w theta_x theta_y psi_x psi_y]
%   s.w     deflection at the centre of the half wave [mm]
%   s.sig   @(z,k) [sigma_x sigma_y] at the centre of the half wave, depth z in ply k [MPa]
%   s.tau   @(z,k) [tau_xz tau_yz] amplitudes in ply k (constant through the ply; peak at the edges x = 0 and y = 0) [MPa]
% Kinematics: u_k = u + z theta_x + phi_x,k(z) psi_x, v_k likewise; gamma_xz,k = w,x + theta_x + beta_x,k psi_x (rztZigzag).
% A direction without zigzag drops its amplitude psi; a plate of one material is then first-order shear theory with shear factor 1.
% Module: plate (public)  |  used by: <validation>
if nargin < 6, m = 1; n = 1; end
Z = rztZigzag(R,L); p = m*pi/a; r = n*pi/b; K = zeros(7); g = [-1 1]/sqrt(3);
for k = 1:numel(L.t)
    z1 = R.z(k); z2 = R.z(k+1); Q = R.Qb(:,:,k);
    for gp = g                                            % 2-point Gauss rule: the integrand is quadratic in z
        z = (z1 + z2)/2 + gp*(z2 - z1)/2; fx = Z.phi(k,1) + Z.beta(k,1)*(z - z1); fy = Z.phi(k,2) + Z.beta(k,2)*(z - z1);
        Bn = [-p 0 0 -p*z 0 -p*fx 0; 0 -r 0 0 -r*z 0 -r*fy];          % [eps_x; eps_y], factor sin sin
        Bs = [r p 0 r*z p*z r*fx p*fy];                               % gamma_xy, factor cos cos
        K = K + (z2 - z1)/2*(Bn'*Q(1:2,1:2)*Bn + Bs'*Q(3,3)*Bs);
    end
    Bx = [0 0 p 1 0 Z.beta(k,1) 0]; By = [0 0 r 0 1 0 Z.beta(k,2)];   % gamma_xz (cos sin), gamma_yz (sin cos)
    K = K + (z2 - z1)*(Z.q55(k)*(Bx'*Bx) + Z.q44(k)*(By'*By));
end
on = [true(1,5) any(Z.phi(:,1) ~= 0) any(Z.phi(:,2) ~= 0)]; f = [0;0;q0;0;0;0;0];
d = zeros(7,1); d(on) = K(on,on)\f(on);
s.d = d; s.w = d(3);
ep = @(z,k) [-p*(d(1) + z*d(4) + (Z.phi(k,1) + Z.beta(k,1)*(z - R.z(k)))*d(6)); -r*(d(2) + z*d(5) + (Z.phi(k,2) + Z.beta(k,2)*(z - R.z(k)))*d(7))];
s.sig = @(z,k) transpose(R.Qb(1:2,1:2,k)*ep(z,k));
s.tau = @(z,k) [Z.q55(k)*(p*d(3) + d(4) + Z.beta(k,1)*d(6)), Z.q44(k)*(r*d(3) + d(5) + Z.beta(k,2)*d(7))];
end
