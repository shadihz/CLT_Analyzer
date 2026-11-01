function R = quadSR(a,b,c)
% Module: failure (private)  |  used by: qf
if c >= 0, R = 0; return; end
if abs(a) < 1e-30
    if b > 0, R = -c/b; else, R = inf; end
    return
end
disc = b^2 - 4*a*c;
if disc < 0, R = inf; return; end
r = [(-b + sqrt(disc))/(2*a), (-b - sqrt(disc))/(2*a)];
r = r(r > 0);
if isempty(r), R = inf; else, R = min(r); end
end
