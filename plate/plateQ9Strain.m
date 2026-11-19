function [e6,gs] = plateQ9Strain(m,e,ue,xi,et,vk)
% PLATEQ9STRAIN  generalised strains [eps0; kappa] (6 x 1) of element e of a 9-node mesh (roadmap B5); ue = its 45 DOF.
%   e6 = plateQ9Strain(m,e,ue)               at the element centre
%   e6 = plateQ9Strain(m,e,ue,xi,et,vk)      at the natural point (xi,et); vk true adds the von Karman membrane term
%                                            1/2 [w,x^2; w,y^2; 2 w,x w,y] (large deflection, roadmap X77)
%   gs: transverse shear strains [gamma_xz; gamma_yz] of the MITC9 interpolation at the same point (roadmap X77 stage B)
% Module: plate (public)  |  used by: plateQuadStrain, q9PointFail, validation
if nargin < 4, xi = 0; et = 0; end
[B,Bs] = plateQ9B(m.X(m.elems(e,:),:),xi,et); ue = ue(:); e6 = B*ue; gs = Bs*ue;
if nargin > 5 && vk, tx = B(1,1:5:45)*ue(3:5:45); ty = B(2,2:5:45)*ue(3:5:45); e6(1:3) = e6(1:3) + 0.5*[tx^2; ty^2; 2*tx*ty]; end
end
