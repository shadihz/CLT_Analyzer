function Zs = rztStiffness(R,L)
% RZTSTIFFNESS  laminate stiffness of the refined zigzag theory (RZT) for the plate element (roadmap D5 stage 2).
%   Zs = rztStiffness(R,L)   R from cltAnalyze, L from makeLaminate
%   Zs.Z   zigzag functions (rztZigzag)
%   Zs.C   10 x 10: [N; M; Mz] = C [eps0; kappa; zeta], zeta = [psix,x; psiy,y; psix,y; psiy,x]; the in-plane strain of ply k at z
%          is eps0 + z kappa + Phi_k(z) zeta, Phi = [phix 0 0 0; 0 phiy 0 0; 0 0 phix phiy]; C(1:6,1:6) is the ABD matrix
%   Zs.S   4 x 4 transverse shear stiffness on [gx; gy; psix; psiy]: the shear strain of ply k is gx + beta_x,k psix (and y likewise)
%   Zs.on  1 x 2 logical: the direction has a zigzag (else its amplitude is held at zero)
% Module: plate (public)  |  used by: <GUI>, <validation>
Z = rztZigzag(R,L); C = zeros(10); S = zeros(4); g = [-1 1]/sqrt(3);
for k = 1:numel(L.t)
    z1 = R.z(k); z2 = R.z(k+1); Q = R.Qb(:,:,k);
    for gp = g                                        % 2-point Gauss rule: the integrand is quadratic in z
        z = (z1 + z2)/2 + gp*(z2 - z1)/2; fx = Z.phi(k,1) + Z.beta(k,1)*(z - z1); fy = Z.phi(k,2) + Z.beta(k,2)*(z - z1);
        Bz = [eye(3) z*eye(3) [fx 0 0 0; 0 fy 0 0; 0 0 fx fy]];
        C = C + (z2 - z1)/2*(Bz'*Q*Bz);
    end
    bx = [1 0 Z.beta(k,1) 0]; by = [0 1 0 Z.beta(k,2)];
    Bg = [bx; by]; S = S + (z2 - z1)*(Bg'*[Z.q55(k) Z.q45(k); Z.q45(k) Z.q44(k)]*Bg);   % full ply shear matrix incl. the q45 coupling of angle plies
end
Zs = struct('Z',Z,'C',(C + C')/2,'S',(S + S')/2,'on',any(Z.phi ~= 0,1));
end
