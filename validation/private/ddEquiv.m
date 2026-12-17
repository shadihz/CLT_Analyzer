function a = ddEquiv(V1,V2)
% DDEQUIV  double-double [+-Phi/+-Psi] with the in-plane lamination parameters V1 = mean cos 2theta, V2 = mean cos 4theta (Minak DD
%   slide 11): cos 2Phi, cos 2Psi = V1 +- sqrt((1 + V2)/2 - V1^2). a = [Phi Psi] in degrees, Phi <= Psi; [] when no plain DD exists
%   (outside 2 V1^2 - 1 <= V2 <= (1 - 2|V1|)^2). Validation helper of plan DD (group EG).
s = (1 + V2)/2 - V1^2; c = V1 + [1 -1]*sqrt(max(s,0));
if s < -1e-12 || any(abs(c) > 1 + 1e-12), a = []; return; end
a = acosd(min(max(c,-1),1))/2;
end
