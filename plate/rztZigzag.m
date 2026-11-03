function Z = rztZigzag(R,L)
% RZTZIGZAG  zigzag functions of the refined zigzag theory (RZT; Tessler, Di Sciuva and Gherlone 2009) (roadmap D5).
%   Z = rztZigzag(R,L)   R from cltAnalyze, L from makeLaminate
%   Z.q55, Z.q44, Z.q45  (n x 1) transverse shear moduli of the plies in the plate axes [MPa] (G13, G23 rotated); the zigzag
%                 functions use q55 and q44 only (Tessler, Di Sciuva, Gherlone 2010), the shear energy the full matrix (rztStiffness)
%   Z.G           (1 x 2) [Gx Gy] = h / sum(t_k / q_k), the harmonic mean of the ply moduli
%   Z.beta        (n x 2) zigzag slope in each ply, beta_k = G / q_k - 1 (a soft core has beta > 0, stiff faces beta < 0)
%   Z.phi         (n+1 x 2) zigzag function at the ply interfaces, bottom to top: 0 at both faces, linear in each ply
% A direction in which every ply has the same shear modulus has no zigzag (beta = 0, phi = 0).
% Module: plate (public)  |  used by: rztNavier
nl = numel(L.t); t = diff(R.z(:)); Z.q55 = zeros(nl,1); Z.q44 = Z.q55; Z.q45 = Z.q55;
for k = 1:nl
    i = L.mat(k); G13 = R.Me.G13(i)*1e3; G23 = R.Me.G23(i)*1e3; c = cosd(R.th(k)); s = sind(R.th(k));
    Z.q55(k) = G13*c^2 + G23*s^2; Z.q44(k) = G23*c^2 + G13*s^2; Z.q45(k) = (G13 - G23)*c*s;
end
q = [Z.q55 Z.q44]; Z.G = sum(t)./sum(t./q,1);
Z.beta = Z.G./q - 1; Z.beta(abs(Z.beta) < 1e-12) = 0;
Z.phi = [zeros(1,2); cumsum(Z.beta.*t,1)]; Z.phi(end,:) = 0;   % sum(beta t) = 0 by construction: remove the rounding at the top face
end
