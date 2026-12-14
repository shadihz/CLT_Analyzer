function K = scaledK(K0,f)
% Module: plate (private)  |  used by: shear3D
% K0 scaled by f(1) in x, f(2) in y and the geometric mean on the coupling term (as shearStiffness 'equilibrium')
K = K0.*[f(1) sqrt(f(1)*f(2)); sqrt(f(1)*f(2)) f(2)];
end
