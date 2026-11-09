function d = shearFitCheck(g,t,G,free)
% Module: core (private)  |  used by: fitShearLaw
% nonlinear part d = gamma - tau/G = (tau/K)^n; refused: stress not rising, and with G given points above the linear line or no
% point off it
if any(diff(t) <= 0), error('fitShearLaw:data','The shear stress must rise with the strain.'); end
d = g - t/G;
if ~free && any(d < -1e-9*g), error('fitShearLaw:data','Points above the linear line tau = G gamma: no Ramberg-Osgood law (check G and the strain unit).'); end
if ~free && all(d <= 1e-6*g), error('fitShearLaw:linear','All points lie on the linear line tau = G gamma: K and n cannot be found.'); end
end
