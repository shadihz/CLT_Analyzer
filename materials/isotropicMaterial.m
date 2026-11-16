function M = isotropicMaterial(name,E,nu,rho)
% ISOTROPICMATERIAL  isotropic material in the calculation-module format (for benchmarks and metals).
%   M = isotropicMaterial('iso',70,0.3,2700)   E in GPa, rho in kg/m3. Strengths are placeholders.
% Module: materials (public)
if nargin < 4, rho = 0; end
M.name = {name}; M.E1 = E; M.E2 = E; M.G12 = E/(2*(1+nu)); M.nu12 = nu;
M.Xt = 1e3; M.Xc = 1e3; M.Yt = 1e3; M.Yc = 1e3; M.S = 600;
M.a1 = 0; M.a2 = 0; M.b1 = 0; M.b2 = 0; M.Tg0 = 0; M.rho = rho;
M.Zt = 100; M.ILSS = 100; M.GIc = 1; M.GIIc = 1; M.G13 = M.G12; M.G23 = M.G12; M.Ez = 0; M.cell = 0;
M.K12 = 0; M.n12 = 0; M.pp = 0; M.pm = 0; M.beta12 = 0; M.insitu = 0;                          % linear in-plane shear, no Puck parameters; same fields as materialSchema
end
