function ro = shearTwoPoint(t,d,a,b)
% Module: core (private)  |  used by: fitShearLaw, shearFitLS
% Ramberg-Osgood law [K n] exactly through points a and b (stress t, nonlinear strain d)
n = log(d(a)/d(b))/log(t(a)/t(b));
ro = [t(a)/d(a)^(1/n), n];
end
