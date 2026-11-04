function [ro,info] = fitShearLaw(data,G,opt)
% FITSHEARLAW  Ramberg-Osgood in-plane shear law gamma = tau/G + (tau/K)^n from test data (roadmap E8).
%   [ro,info] = fitShearLaw(data,G,opt)   data: N x 2 [gamma tau] (engineering shear strain [-], stress [MPa]) or N x 3 [sx ex ey]
%   of a [+-45]s tension test (ASTM D3518: tau12 = sx/2, gamma12 = ex - ey); G initial shear modulus [MPa].
%   Two points: the law through both, exact (as Ramberg and Osgood 1943 from two secant yield strengths). More points: least
%   squares on the stress (as the stored Soden 1998 fits), G fixed, or opt.G = 'free' (G fitted too).
%   ro = [K n] (K [MPa], n > 1); info: G, rms, maxErr [MPa], N, method.
%   Refused: fewer than two points, stress not rising with the strain, points above the linear line (fitShearLaw:data); no point off
%   the linear line (fitShearLaw:linear).
% Module: core (public)  |  used by: <GUI>, importMaterialPDF, validation
if nargin < 3, opt = struct(); end
free = isfield(opt,'G') && strcmpi(opt.G,'free');
if size(data,2) == 3, data = [data(:,2) - data(:,3), data(:,1)/2]; end
if size(data,2) ~= 2 || any(~isfinite(data(:))), error('fitShearLaw:data','Data: two columns (gamma, tau) or three (sx, ex, ey).'); end
data = data(data(:,1) > 0 & data(:,2) > 0,:); [~,o] = sort(data(:,1)); data = data(o,:); g = data(:,1); t = data(:,2); N = numel(g);
if N < 2 || (free && N < 4), error('fitShearLaw:data','Too few points with positive strain and stress (2 with G given, 4 with G free).'); end
if any(diff(t) <= 0), error('fitShearLaw:data','The shear stress must rise with the strain.'); end
d = g - t/G;                                                          % nonlinear part (tau/K)^n
if ~free && any(d < -1e-9*g), error('fitShearLaw:data','Points above the linear line tau = G gamma: no Ramberg-Osgood law (check G and the strain unit).'); end
if ~free && all(d <= 1e-6*g), error('fitShearLaw:linear','All points lie on the linear line tau = G gamma: K and n cannot be found.'); end
two = @(a,b) [t(a)/d(a)^(1/(log(d(a)/d(b))/log(t(a)/t(b)))), log(d(a)/d(b))/log(t(a)/t(b))];   % law through points a and b
k = find(d > 1e-6*g);
if N == 2
    ro = two(1,2); method = 'two points, exact';
else
    if numel(k) >= 2, r0 = two(k(max(1,round(numel(k)/3))),k(end)); else, r0 = [t(k(end))/d(k(end))^(1/3) 3]; end
    if ~(r0(2) > 1.05) || ~isfinite(r0(1)), r0 = [max(t)*2, 3]; end
    p = [log(r0(1)) log(r0(2) - 1)]; if free, p(3) = log(G); end
    if free, sse = @(q) sum((shearLaw(g,exp(q(3)),[exp(q(1)) 1 + exp(q(2))]) - t).^2);
    else,    sse = @(q) sum((shearLaw(g,G,[exp(q(1)) 1 + exp(q(2))]) - t).^2); end
    op = optimset('TolX',1e-13,'TolFun',1e-20*sum(t.^2),'MaxIter',4e4,'MaxFunEvals',8e4,'Display','off');
    for rep = 1:3, p = fminsearch(sse,p,op); end                      % restarts polish the simplex
    ro = [exp(p(1)) 1 + exp(p(2))]; if free, G = exp(p(3)); end
    method = 'least squares on the stress';
end
if ~(ro(2) > 1) || ~(ro(1) > 0) || ~isfinite(ro(1)), error('fitShearLaw:data','No Ramberg-Osgood law with n > 1 fits these points.'); end
e = shearLaw(g,G,ro) - t;
info = struct('G',G,'rms',sqrt(mean(e.^2)),'maxErr',max(abs(e)),'N',N,'method',method);
end
