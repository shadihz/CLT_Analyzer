function [s5,e5] = plyTShear(s12,e12,gs,Me,mr,c,s)
% Module: plate (private)  |  used by: recoverPlies
% ply stresses / strains in ply axes with the transverse shear of the first-order theory appended (roadmap X77, Reddy and Reddy 1992
% Eq. 15c): gs = [gamma_xz gamma_yz] (rows), gamma13 = c gamma_xz + s gamma_yz, gamma23 = c gamma_yz - s gamma_xz, tau = G gamma;
% columns [1 2 12 23 13]; Me material rows (G in GPa), mr the ply's row, c / s cosine and sine of the ply angle
s5 = s12; e5 = e12; if isempty(gs), return; end                    % plane stress: unchanged
g13 = c*gs(:,1) + s*gs(:,2); g23 = c*gs(:,2) - s*gs(:,1);
s5 = [s12, 1e3*Me.G23(mr(:)).*g23, 1e3*Me.G13(mr(:)).*g13]; e5 = [e12, g23, g13];
end
