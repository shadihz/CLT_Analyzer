function R = branchSR(P,p,sm,sh,sg)
% Module: failure (private)  |  used by: failCalc
% load factor at which s'*P*s + p'*s = 1 on the ray s = lambda*sm + sh, counted only where the signs of s(1:2) match sg (+1 tension, -1 compression, 0 any)
% (criteria whose strengths depend on the stress sign: residual stress can make the sign flip as the load grows)
c = sh'*P*sh + p'*sh - 1; R = inf;
if c >= 0 && sg(1)*sh(1) >= -1e-9 && sg(2)*sh(2) >= -1e-9, R = 0; return; end
a = sm'*P*sm; b = 2*sm'*P*sh + p'*sm; disc = b^2 - 4*a*c;
if abs(a) < 1e-30, r = -c/b; elseif disc < 0, return; else, r = [(-b + sqrt(disc))/(2*a), (-b - sqrt(disc))/(2*a)]; end
for k = 1:numel(r)
    if r(k) > 0 && r(k) < R && isfinite(r(k)) && sg(1)*(r(k)*sm(1) + sh(1)) >= -1e-9 && sg(2)*(r(k)*sm(2) + sh(2)) >= -1e-9, R = r(k); end
end
end
