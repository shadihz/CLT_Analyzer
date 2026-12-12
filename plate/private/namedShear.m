function K = namedShear(R,L,kappa,ab)
% Module: plate (private)  |  used by: shearStiffness
% transverse shear stiffness of the named rules: 'abaqus' (abqShear, roadmap X85) or '3d' (shear3D, needs the plate sides ab, roadmap X92)
if strcmp(kappa,'abaqus'), K = abqShear(R,L); return; end
if nargin < 4 || numel(ab) ~= 2, error('shearStiffness:sides','The 3-D matched transverse shear needs the plate sides [a b].'); end
K = shear3D(R,L,ab);
end
