function [ro,info] = fitShearLaw(data,G,opt)
% FITSHEARLAW  Ramberg-Osgood in-plane shear law gamma = tau/G + (tau/K)^n from test data (roadmap E8).
%   [ro,info] = fitShearLaw(data,G,opt)   data: N x 2 [gamma tau] (engineering shear strain [-], stress [MPa]) or N x 3 [sx ex ey]
%   of a [+-45]s tension test (ASTM D3518: tau12 = sx/2, gamma12 = ex - ey); G initial shear modulus [MPa].
%   Two points: the law through both, exact (as Ramberg and Osgood 1943 from two secant yield strengths). More points: least
%   squares on the stress (as the stored Soden 1998 fits), G fixed, or opt.G = 'free' (G fitted too).
%   ro = [K n] (K [MPa], n > 1); info: G, rms, maxErr [MPa], N, method.
%   Refused: fewer than two points, stress not rising with the strain, points above the linear line (fitShearLaw:data); no point off
%   the linear line (fitShearLaw:linear).
% Module: core (public)  |  used by: <GUI>, validation
% Steps (core/private): shearFitData, shearFitCheck, shearTwoPoint or shearFitLS.
if nargin < 3, opt = struct(); end
free = isfield(opt,'G') && strcmpi(opt.G,'free');
[g,t,N] = shearFitData(data,free);
d = shearFitCheck(g,t,G,free);
if N == 2, ro = shearTwoPoint(t,d,1,2); method = 'two points, exact';
else, [ro,G] = shearFitLS(g,t,G,d,free); method = 'least squares on the stress'; end
if ~(ro(2) > 1) || ~(ro(1) > 0) || ~isfinite(ro(1)), error('fitShearLaw:data','No Ramberg-Osgood law with n > 1 fits these points.'); end
e = shearLaw(g,G,ro) - t;
info = struct('G',G,'rms',sqrt(mean(e.^2)),'maxErr',max(abs(e)),'N',N,'method',method);
end
