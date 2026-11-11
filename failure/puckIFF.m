function [fE,mode,th] = puckIFF(s2,t21,Yt,Yc,S,p)
% PUCKIFF  inter-fibre failure effort of a ply under plane stress by Puck's action-plane criterion (roadmap X1).
%   [fE,mode,th] = puckIFF(s2,t21,Yt,Yc,S,p)   Puck and Schuermann 1998, Table 1 (without the weakening by the fibre stress):
%   s2, t21 transverse and shear stress (arrays), Yt, Yc, S strengths (positive; scalars or arrays of the same size),
%   p = [p+ p-] inclination parameters of the (s2, t21) fracture curve at s2 = 0 (Puck, Kopp, Knops 2002 Table 1: glass / epoxy
%   0.30, 0.25; carbon / epoxy 0.35, 0.30), one pair or one row per stress point (then s2, t21 are columns). fE = 1 at fracture; it is proportional to the stress, so 1 / fE is the reserve factor.
%   mode 1 = A (s2 >= 0, cracks open), 2 = B (s2 < 0, fracture plane normal to the ply), 3 = C (s2 < 0, inclined fracture plane);
%   th = fracture angle [deg] at the fracture stress (0 in modes A and B).
% Module: failure (public)  |  used by: pkState, validation
pp = p(:,1); pm = p(:,2);                                                                    % one pair, or one row per stress point
RA = S./(2*pm).*(sqrt(1 + 2*pm.*Yc./S) - 1); pTT = pm.*RA./S; tc = S.*sqrt(1 + 2*pTT); t = abs(t21);
fE = sqrt((t./S).^2 + (1 - pp.*Yt./S).^2.*(s2./Yt).^2) + pp.*s2./S;                       % mode A
fB = (sqrt(t.^2 + (pm.*s2).^2) + pm.*s2)./S;
fC = ((t./(2*(1 + pTT).*S)).^2 + (s2./Yc).^2).*Yc./max(-s2,realmin);
mode = 1 + (s2 < 0) + (s2 < 0 & t.*RA < -s2.*tc);                                            % B is valid for |s2 / t21| <= RA / t21c
fE(mode == 2) = fB(mode == 2); fE(mode == 3) = fC(mode == 3);
th = zeros(size(fE)); c = mode == 3; RA = RA + 0*fE;
th(c) = acosd(min(1,sqrt(RA(c).*fE(c)./-s2(c))));
end
