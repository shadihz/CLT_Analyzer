function e = richardsonEstimate(f,r)
% RICHARDSONESTIMATE  discretisation-error estimate from three mesh levels with a constant refinement ratio (roadmap A4).
%   e = richardsonEstimate(f,r)   f = [coarse medium fine] values of one quantity, r = ratio of element sizes (2 for halving)
%   e.status  'converged' | 'monotone' | 'oscillating' | 'diverging'
%   e.p       observed order of convergence;  e.fext  extrapolated (mesh-independent) value
%   e.err     estimated relative error of the FINE value, |f(3) - fext| / |fext|   (NaN when no estimate is possible)
%   e.ok      true when an estimate exists;  e.msg  remark (e.g. order outside the plausible range)
%   e.bound   for 'oscillating' sequences: relative spread of the three values (an upper bound of the visible mesh effect)
% With d1 = f2 - f1 and d2 = f3 - f2 the observed order is p = log(d1/d2)/log(r) and fext = f3 + d2^2/(d1 - d2).
% No estimate is given when the sequence is not monotone or not shrinking (not in the asymptotic range, singularity, staircase
% geometry): then the quantity cannot be called converged.
% Module: plate (public)  |  used by: plateConvergence, validation
f = f(:)'; d1 = f(2) - f(1); d2 = f(3) - f(2); sc = max(abs(f));
e = struct('status','','p',NaN,'fext',NaN,'err',NaN,'ok',false,'msg','','bound',NaN);
if sc == 0 || (abs(d1) <= 1e-12*sc && abs(d2) <= 1e-12*sc)
    e.status = 'converged'; e.fext = f(3); e.err = 0; e.ok = true; return
end
if d1*d2 <= 0
    e.status = 'oscillating'; e.msg = 'values go up and down between the meshes'; e.bound = (max(f) - min(f))/abs(f(3)); return
end
if abs(d2) >= abs(d1)
    e.status = 'diverging'; e.msg = 'the change between meshes does not shrink'; return
end
e.status = 'monotone'; e.p = log(d1/d2)/log(r);
e.fext = f(3) + d2^2/(d1 - d2); e.err = abs(f(3) - e.fext)/abs(e.fext); e.ok = true;
if e.p < 0.5 || e.p > 4, e.msg = sprintf('observed order %.2f is outside 0.5 to 4: estimate uncertain',e.p); end
end
