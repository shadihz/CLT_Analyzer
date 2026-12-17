function a = ddEquivalent(V1,V2,k)
% DDEQUIVALENT  double-double [0_k/+-Phi/+-Psi] with the in-plane lamination parameters V1 = mean cos 2theta, V2 = mean cos 4theta
%   of a balanced laminate (roadmap X33; Minak DD slides 11-12, 18). k zero plies per block of 4 + k (default 0). The +-Phi/+-Psi part
%   carries V1' = ((4 + k) V1 - k)/4, V2' = ((4 + k) V2 - k)/4; cos 2Phi, cos 2Psi = V1' +- sqrt((1 + V2')/2 - V1'^2).
%   a = [Phi Psi] in degrees, Phi <= Psi; [] when no such DD exists (outside 2 V1'^2 - 1 <= V2' <= (1 - 2|V1'|)^2).
% Module: study (public)  |  used by: <GUI>, validation
if nargin < 3, k = 0; end
v1 = ((4 + k)*V1 - k)/4; v2 = ((4 + k)*V2 - k)/4;
s = (1 + v2)/2 - v1^2; c = v1 + [1 -1]*sqrt(max(s,0));
if s < -1e-12 || any(abs(c) > 1 + 1e-12), a = []; return; end
a = acosd(min(max(c,-1),1))/2;
end
