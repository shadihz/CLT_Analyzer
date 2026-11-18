function [ABD,As] = blIso(E,nu,h)
% isotropic plate stiffness [N/mm, N, N.mm] and transverse shear stiffness (5/6)
Qi = E/(1 - nu^2)*[1 nu 0; nu 1 0; 0 0 (1 - nu)/2]; ABD = [Qi*h zeros(3); zeros(3) Qi*h^3/12]; As = 5/6*E/(2*(1 + nu))*h*eye(2);
end
