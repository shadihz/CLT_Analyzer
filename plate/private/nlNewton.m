function [Ut,ok,it,U] = nlNewton(c,Ut,lam)
% Module: plate (private)  |  used by: nlLoadPath, nlArcPath
% Newton-Raphson iterations of the large-deflection solve at the fixed load factor lam from the start Ut (free DOF); c from
% plateNLSolve (res, conv, opt.maxit). ok = converged; it = iterations + 1 at the exit; U = full vector of the last evaluated iterate
ok = false;
for it = 1:c.opt.maxit
    [R,K,U] = c.res(Ut,lam);
    if c.conv(R,lam), ok = true; return; end
    dU = K\R;
    if any(~isfinite(dU)), return; end
    Ut = Ut + dU;
end
end
