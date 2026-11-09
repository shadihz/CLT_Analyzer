function [g,t,N] = shearFitData(data,free)
% Module: core (private)  |  used by: fitShearLaw
% shear strain g and stress t (sorted by strain, positive points only) from [gamma tau] or a [+-45]s test [sx ex ey]
% (ASTM D3518: tau12 = sx/2, gamma12 = ex - ey); at least 2 points (4 with G free)
if size(data,2) == 3, data = [data(:,2) - data(:,3), data(:,1)/2]; end
if size(data,2) ~= 2 || any(~isfinite(data(:))), error('fitShearLaw:data','Data: two columns (gamma, tau) or three (sx, ex, ey).'); end
data = data(data(:,1) > 0 & data(:,2) > 0,:); [~,o] = sort(data(:,1)); data = data(o,:); g = data(:,1); t = data(:,2); N = numel(g);
if N < 2 || (free && N < 4), error('fitShearLaw:data','Too few points with positive strain and stress (2 with G given, 4 with G free).'); end
end
